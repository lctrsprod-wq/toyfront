class_name Interactable
extends Area3D
## Something a player can use with the "interact" action.
## The client only asks; the server checks reach and rate, then emits `used` (server only).

## Server only: a validated use by [param peer_id].
signal used(peer_id: int)

const _MIN_INTERVAL_MSEC: int = 200

## Text shown after the key hint, e.g. "Pull lever". Translated with tr().
@export var prompt: String = "Use"
@export var max_distance: float = 3.0

var _last_use_msec: Dictionary[int, int] = {}


func _ready() -> void:
	collision_layer = PhysicsLayers.bit(PhysicsLayers.INTERACTABLE)
	collision_mask = 0
	monitoring = false
	monitorable = true


## Pure reach check shared by the client prompt and server validation.
## The server adds a small tolerance for movement latency.
static func is_within_reach(player_position: Vector3, target_position: Vector3, reach: float) -> bool:
	return player_position.distance_to(target_position) <= reach


## Called on the local client when the player presses the interact key.
func use_from_local() -> void:
	Net.send_to_server(self, &"request_use")


@rpc("any_peer", "call_remote", "reliable")
func request_use() -> void:
	if not multiplayer.is_server():
		return
	_handle_use(multiplayer.get_remote_sender_id())


## Server only.
func _handle_use(peer_id: int) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_use_msec.get(peer_id, -_MIN_INTERVAL_MSEC) < _MIN_INTERVAL_MSEC:
		return
	_last_use_msec[peer_id] = now
	var player: Player = Player.find_by_peer(get_tree(), peer_id)
	if player == null:
		return
	if not is_within_reach(player.global_position, global_position, max_distance + 1.0):
		Log.debug(&"interact", "Peer %d too far from %s" % [peer_id, get_path()])
		return
	used.emit(peer_id)
