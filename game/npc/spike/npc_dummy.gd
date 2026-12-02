class_name NpcDummy
extends CharacterBody3D
## T-012 spike: placeholder NPC. On the server it wanders the navmesh (driven by
## NpcSpikeDirector, which also times it); every other peer renders it from snapshots.
## Not the stage 4 NPCUnit: no perception, brain or health.

## Sync modes compared by the spike.
const MODE_PER_UNIT: StringName = &"per_unit"
const MODE_BATCHED: StringName = &"batched"
const SYNC_RATE_HZ: float = 12.0

var index: int = 0
var data: NpcDummyData
## Server-owned state, replicated by StateSync in per-unit mode.
var sync_position: Vector3 = Vector3.ZERO
var sync_yaw: float = 0.0
var sync_time: float = 0.0

var _buffer: SnapshotBuffer = SnapshotBuffer.new()
var _gravity: float = 9.8

@onready var _agent: NavigationAgent3D = $Agent


## Builds a dummy identically on every peer (called from the spawner's spawn_function).
static func create(scene: PackedScene, npc_index: int, npc_data: NpcDummyData, spawn_position: Vector3, mode: StringName) -> NpcDummy:
	var npc: NpcDummy = scene.instantiate() as NpcDummy
	npc.index = npc_index
	npc.data = npc_data
	npc.name = "npc_%d" % npc_index
	npc.position = spawn_position
	npc.sync_position = spawn_position
	if mode == MODE_PER_UNIT:
		npc.add_child(_make_synchronizer())
	return npc


func _ready() -> void:
	collision_layer = PhysicsLayers.bit(PhysicsLayers.NPC)
	collision_mask = PhysicsLayers.mask([PhysicsLayers.WORLD, PhysicsLayers.STRUCTURE, PhysicsLayers.DESTRUCTIBLE])
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	_agent.path_desired_distance = data.waypoint_reach
	_agent.target_desired_distance = data.waypoint_reach
	var server: bool = multiplayer.is_server()
	set_process(not server)
	var sync: MultiplayerSynchronizer = get_node_or_null(^"StateSync") as MultiplayerSynchronizer
	if sync != null and not server:
		sync.synchronized.connect(_on_state_synchronized)


## Server only. One movement step; picks a new random destination when the old one is reached.
func server_step(delta: float, map: RID, now: float) -> void:
	if _agent.is_navigation_finished():
		_agent.target_position = NavigationServer3D.map_get_random_point(map, _agent.navigation_layers, false)
	var to_next: Vector3 = _agent.get_next_path_position() - global_position
	to_next.y = 0.0
	if to_next.length_squared() > 0.0001:
		var direction: Vector3 = to_next.normalized()
		velocity.x = direction.x * data.move_speed
		velocity.z = direction.z * data.move_speed
		rotation.y = atan2(direction.x, direction.z)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravity * delta
	move_and_slide()
	sync_position = global_position
	sync_yaw = rotation.y
	sync_time = now


## Client side: adds a received snapshot (batched mode, or from StateSync).
func push_snapshot(time: float, snapshot_position: Vector3, yaw: float) -> void:
	_buffer.push(time, snapshot_position, yaw)


func _process(_delta: float) -> void:
	if _buffer.is_empty():
		return
	var render_time: float = Net.server_time() - Net.NPC_INTERPOLATION_DELAY
	global_position = _buffer.sample_position(render_time)
	rotation.y = _buffer.sample_yaw(render_time)


func _on_state_synchronized() -> void:
	push_snapshot(sync_time, sync_position, sync_yaw)


static func _make_synchronizer() -> MultiplayerSynchronizer:
	var config: SceneReplicationConfig = SceneReplicationConfig.new()
	for property: String in [".:sync_position", ".:sync_yaw", ".:sync_time"]:
		var path: NodePath = NodePath(property)
		config.add_property(path)
		config.property_set_spawn(path, true)
		config.property_set_replication_mode(path, SceneReplicationConfig.REPLICATION_MODE_ALWAYS)
	var sync: MultiplayerSynchronizer = MultiplayerSynchronizer.new()
	sync.name = "StateSync"
	sync.replication_interval = 1.0 / SYNC_RATE_HZ
	sync.replication_config = config
	return sync
