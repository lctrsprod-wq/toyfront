extends Node
## Network session (autoload "Net"): host/join over ENet, peer events and server clock sync.
## Game systems never touch ENet directly; they use this node and Godot's MultiplayerAPI.

signal session_started
signal session_ended(reason: String)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal connection_failed(reason: String)

const DEFAULT_PORT: int = 24680
const MAX_CLIENTS: int = 7
## Increase on any change to RPC signatures or spawn data (NETWORKING §6.4).
const PROTOCOL_VERSION: int = 2
## Remote entities are rendered this far in the past (NETWORKING §5.3), seconds.
const INTERPOLATION_DELAY: float = 0.1
## NPCs update less often (12 Hz), so they are rendered further in the past (NETWORKING §5.3), seconds.
const NPC_INTERPOLATION_DELAY: float = 0.15

const _PING_INTERVAL: float = 2.0
const _FAST_PING_INTERVAL: float = 0.25

var clock: ClockSync = ClockSync.new()
## Traffic over the last full second, bytes/s (ENet totals incl. headers).
var bytes_sent_per_second: float = 0.0
var bytes_received_per_second: float = 0.0

var _active: bool = false
var _ping_timer: float = 0.0
var _traffic_timer: float = 0.0


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func _process(delta: float) -> void:
	if not _active:
		return
	_update_traffic(delta)
	if multiplayer.is_server():
		return
	_ping_timer -= delta
	if _ping_timer <= 0.0:
		var fast: bool = clock.sample_count() < ClockSync.MAX_SAMPLES
		_ping_timer = _FAST_PING_INTERVAL if fast else _PING_INTERVAL
		request_ping.rpc_id(1, local_time())


## Starts hosting. Returns OK or the ENet error (e.g. port in use).
func host(port: int = DEFAULT_PORT) -> Error:
	leave_silently()
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(port, MAX_CLIENTS)
	if err != OK:
		Log.error(&"net", "Cannot host on port %d: %s" % [port, error_string(err)])
		return err
	multiplayer.multiplayer_peer = peer
	_active = true
	Log.info(&"net", "Hosting on port %d (protocol %d)" % [port, PROTOCOL_VERSION])
	session_started.emit()
	return OK


## Starts connecting. Completion is reported by session_started or connection_failed.
func join(address: String, port: int = DEFAULT_PORT) -> Error:
	leave_silently()
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_client(address, port)
	if err != OK:
		Log.error(&"net", "Cannot connect to %s:%d: %s" % [address, port, error_string(err)])
		return err
	multiplayer.multiplayer_peer = peer
	Log.info(&"net", "Connecting to %s:%d" % [address, port])
	return OK


## Sends a client request to the server. On the host it calls the handler directly, so the
## same validation path runs for everyone (NETWORKING §6). Convention: the RPC is
## `request_<x>(args...)` and the server handler is `_handle_<x>(peer_id, args...)`.
func send_to_server(target: Node, request: StringName, args: Array = []) -> void:
	if not _active:
		return
	if multiplayer.is_server():
		var handler: StringName = StringName("_handle_" + String(request).trim_prefix("request_"))
		target.callv(handler, [multiplayer.get_unique_id()] + args)
	else:
		target.callv(&"rpc_id", [1, request] + args)


func leave(reason: String = "left") -> void:
	var was_active: bool = _active
	leave_silently()
	if was_active:
		session_ended.emit(reason)


## Closes the connection without emitting session_ended.
func leave_silently() -> void:
	if multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer):
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_active = false
	clock = ClockSync.new()


func is_active() -> bool:
	return _active


func is_server() -> bool:
	return _active and multiplayer.is_server()


func local_peer_id() -> int:
	return multiplayer.get_unique_id()


func local_time() -> float:
	return Time.get_ticks_usec() / 1_000_000.0


## Best estimate of the server clock, seconds. Exact on the server.
func server_time() -> float:
	if multiplayer.is_server():
		return local_time()
	return clock.to_server_time(local_time())


func rtt_ms() -> float:
	return 0.0 if multiplayer.is_server() else clock.rtt * 1000.0


func _update_traffic(delta: float) -> void:
	_traffic_timer += delta
	if _traffic_timer < 1.0:
		return
	var enet: ENetMultiplayerPeer = multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if enet != null and enet.host != null:
		bytes_sent_per_second = enet.host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA) / _traffic_timer
		bytes_received_per_second = enet.host.pop_statistic(ENetConnection.HOST_TOTAL_RECEIVED_DATA) / _traffic_timer
	_traffic_timer = 0.0


@rpc("any_peer", "call_remote", "unreliable", 3)
func request_ping(client_time: float) -> void:
	if not multiplayer.is_server() or not is_finite(client_time):
		return
	receive_pong.rpc_id(multiplayer.get_remote_sender_id(), client_time, local_time())


@rpc("authority", "call_remote", "unreliable", 3)
func receive_pong(client_time: float, server_time_value: float) -> void:
	clock.add_sample(client_time, server_time_value, local_time())


func _on_peer_connected(peer_id: int) -> void:
	if multiplayer.is_server():
		Log.info(&"net", "Peer %d joined" % peer_id)
		peer_joined.emit(peer_id)


func _on_peer_disconnected(peer_id: int) -> void:
	if multiplayer.is_server():
		Log.info(&"net", "Peer %d left" % peer_id)
		peer_left.emit(peer_id)


func _on_connected_to_server() -> void:
	_active = true
	_ping_timer = 0.0
	Log.info(&"net", "Connected as peer %d" % multiplayer.get_unique_id())
	session_started.emit()


func _on_connection_failed() -> void:
	leave_silently()
	Log.warn(&"net", "Connection failed")
	connection_failed.emit("connection failed")


func _on_server_disconnected() -> void:
	Log.warn(&"net", "Server disconnected")
	leave("server closed")
