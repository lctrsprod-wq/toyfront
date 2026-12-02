class_name NpcSpikeDirector
extends MultiplayerSpawner
## T-012 spike: the server bakes the test range navmesh, spawns N NpcDummy, steps them
## every physics frame (timing the cost) and replicates them in one of two modes:
##   per_unit - a MultiplayerSynchronizer on each dummy at 12 Hz;
##   batched  - one unreliable RPC per tick with all dummies packed by NpcStateCodec.

const NPC_SCENE: PackedScene = preload("res://game/npc/spike/npc_dummy.tscn")
## Channel for high-frequency state (NETWORKING §6.3).
const STATE_CHANNEL: int = 2

@export var navigation_region: NavigationRegion3D
@export var dummy_data: NpcDummyData

var mode: StringName = NpcDummy.MODE_PER_UNIT
## Server: microseconds spent stepping all dummies in the last physics frame.
var last_step_usec: int = 0

var _npcs: Array[NpcDummy] = []
var _map: RID
var _send_timer: float = 0.0


func _ready() -> void:
	spawn_function = _build_npc
	Net.session_ended.connect(_on_session_ended)
	set_physics_process(false)


func npc_count() -> int:
	return _npcs.size()


## Server only. Bakes the navmesh, then spawns [param count] dummies.
func start(count: int, sync_mode: StringName) -> void:
	assert(multiplayer.is_server())
	mode = sync_mode
	# CSG builds its meshes deferred; on a quick --host start they may not exist yet.
	await get_tree().process_frame
	await get_tree().process_frame
	var started_usec: int = Time.get_ticks_usec()
	navigation_region.bake_navigation_mesh(false)
	var polygons: int = navigation_region.navigation_mesh.get_polygon_count()
	Log.info(&"spike", "Navmesh baked in %.1f ms, %d polygons" % [
		(Time.get_ticks_usec() - started_usec) / 1000.0, polygons])
	if polygons == 0:
		Log.error(&"spike", "Navmesh is empty: dummies will stand still")
	_map = navigation_region.get_navigation_map()
	# The navigation map picks up the new mesh on its next sync.
	await get_tree().physics_frame
	await get_tree().physics_frame
	for i: int in count:
		spawn({"index": i, "position": _spawn_position(i, count), "mode": mode})
	set_physics_process(true)
	Log.info(&"spike", "Spawned %d dummies, sync=%s" % [count, mode])


func _physics_process(delta: float) -> void:
	var now: float = Net.server_time()
	var started_usec: int = Time.get_ticks_usec()
	for npc: NpcDummy in _npcs:
		npc.server_step(delta, _map, now)
	last_step_usec = Time.get_ticks_usec() - started_usec
	if mode != NpcDummy.MODE_BATCHED:
		return
	_send_timer -= delta
	if _send_timer <= 0.0:
		_send_timer += 1.0 / NpcDummy.SYNC_RATE_HZ
		_send_batch(now)


## Server only.
func _send_batch(now: float) -> void:
	var positions: PackedVector3Array = PackedVector3Array()
	var yaws: PackedFloat32Array = PackedFloat32Array()
	for npc: NpcDummy in _npcs:
		positions.append(npc.sync_position)
		yaws.append(npc.sync_yaw)
	receive_npc_states.rpc(now, NpcStateCodec.encode(positions, yaws))


@rpc("authority", "call_remote", "unreliable_ordered", STATE_CHANNEL)
func receive_npc_states(time: float, payload: PackedByteArray) -> void:
	var count: int = NpcStateCodec.count(payload)
	if count < 0:
		return
	for i: int in mini(count, _npcs.size()):
		_npcs[i].push_snapshot(time, NpcStateCodec.decode_position(payload, i), NpcStateCodec.decode_yaw(payload, i))


func _spawn_position(i: int, count: int) -> Vector3:
	var angle: float = TAU * float(i) / float(maxi(count, 1))
	var radius: float = dummy_data.spawn_radius * (0.5 + 0.5 * float(i % 2))
	var wanted: Vector3 = Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
	return NavigationServer3D.map_get_closest_point(_map, wanted) + Vector3.UP * 0.1


func _build_npc(data: Variant) -> Node:
	var info: Dictionary = data
	var spawn_position: Vector3 = info.get("position", Vector3.ZERO)
	var sync_mode: StringName = info.get("mode", NpcDummy.MODE_PER_UNIT)
	mode = sync_mode
	var npc: NpcDummy = NpcDummy.create(NPC_SCENE, int(info.get("index", 0)), dummy_data, spawn_position, sync_mode)
	_npcs.append(npc)
	npc.tree_exiting.connect(_on_npc_exiting.bind(npc))
	return npc


func _on_npc_exiting(npc: NpcDummy) -> void:
	_npcs.erase(npc)


func _on_session_ended(_reason: String) -> void:
	set_physics_process(false)
	for npc: NpcDummy in _npcs.duplicate():
		npc.queue_free()
