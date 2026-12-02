class_name PlayerSpawner
extends MultiplayerSpawner
## Server-side creation and removal of player characters for connected peers.
## spawn_function runs on every peer, so the same Player is built everywhere.

const PLAYER_SCENE: PackedScene = preload("res://game/player/player.tscn")

## Node whose Marker3D children are spawn positions (from the map).
@export var spawn_points_root: Node3D

## Highest number of players seen at once this session (used by the network smoke test).
var peak_player_count: int = 0

var _next_spawn_index: int = 0


func _ready() -> void:
	spawn_function = _build_player
	spawned.connect(_on_player_added)
	Net.session_started.connect(_on_session_started)
	Net.session_ended.connect(_on_session_ended)
	Net.peer_joined.connect(_on_peer_joined)
	Net.peer_left.connect(_on_peer_left)


func player_count() -> int:
	return get_node(spawn_path).get_child_count()


func _on_session_started() -> void:
	if Net.is_server():
		_spawn_for(multiplayer.get_unique_id())


func _on_peer_joined(peer_id: int) -> void:
	if Net.is_server():
		_spawn_for(peer_id)


func _on_peer_left(peer_id: int) -> void:
	if not Net.is_server():
		return
	var player: Node = get_node(spawn_path).get_node_or_null(str(peer_id))
	if player != null:
		player.queue_free()


## Runs on clients for replicated spawns; the server counts in _spawn_for.
func _on_player_added(_node: Node) -> void:
	_update_peak()


func _update_peak() -> void:
	peak_player_count = maxi(peak_player_count, player_count())


func _on_session_ended(_reason: String) -> void:
	for child: Node in get_node(spawn_path).get_children():
		child.queue_free()
	_next_spawn_index = 0


## Server only.
func _spawn_for(peer_id: int) -> void:
	assert(multiplayer.is_server())
	spawn({"peer_id": peer_id, "position": _next_spawn_position()})
	_update_peak()
	Log.info(&"spawn", "Spawned player for peer %d" % peer_id)


func _next_spawn_position() -> Vector3:
	if spawn_points_root == null or spawn_points_root.get_child_count() == 0:
		return Vector3.UP
	var point: Node3D = spawn_points_root.get_child(_next_spawn_index % spawn_points_root.get_child_count()) as Node3D
	_next_spawn_index += 1
	return point.global_position


func _build_player(data: Variant) -> Node:
	var info: Dictionary = data
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.owner_peer_id = int(info.get("peer_id", 1))
	player.name = str(player.owner_peer_id)
	player.position = info.get("position", Vector3.UP)
	return player
