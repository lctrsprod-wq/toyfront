extends Node
## Root scene: world with the test map, player spawner, menu, HUD and debug overlay.
## Stage 1 keeps the world loaded from the start so spawners exist before a peer connects
## (ADR-0017); a proper loading phase replaces this in T-202.

@onready var _menu: MainMenu = %MainMenu
@onready var _hud: Control = %Hud
@onready var _menu_camera: Camera3D = %MenuCamera
@onready var _spawner: PlayerSpawner = %PlayerSpawner

var _headless: bool = false


func _ready() -> void:
	_headless = DisplayServer.get_name() == "headless"
	Log.info(&"boot", "TOYFRONT %s on Godot %s (%s)" % [
		ProjectSettings.get_setting("application/config/version"),
		Engine.get_version_info().get("string", "?"),
		OS.get_name(),
	])
	Net.session_started.connect(_on_session_started)
	Net.session_ended.connect(_on_session_ended)
	Net.connection_failed.connect(_on_connection_failed)
	_menu.host_requested.connect(_on_host_requested)
	_menu.join_requested.connect(_on_join_requested)
	_hud.visible = false

	var args: LaunchArgs = LaunchArgs.parse(OS.get_cmdline_user_args(), Net.DEFAULT_PORT)
	if args.quit_after_seconds > 0.0:
		get_tree().create_timer(args.quit_after_seconds).timeout.connect(_finish_smoke_test)
	if args.host:
		_on_host_requested(args.port)
	elif not args.connect_address.is_empty():
		_on_join_requested(args.connect_address, args.port)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause_menu"):
		_set_mouse_captured(false)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		if Net.is_active() and not _menu.visible:
			_set_mouse_captured(true)


func _on_host_requested(port: int) -> void:
	_menu.set_busy(true)
	var err: Error = Net.host(port)
	if err != OK:
		_menu.set_busy(false)
		_menu.set_status(tr("Could not host on port %d (already in use?)") % port)


func _on_join_requested(address: String, port: int) -> void:
	_menu.set_busy(true)
	_menu.set_status(tr("Connecting to %s…") % address)
	if Net.join(address, port) != OK:
		_menu.set_busy(false)
		_menu.set_status(tr("Invalid address"))


func _on_session_started() -> void:
	_menu.visible = false
	_menu.set_busy(false)
	_hud.visible = true
	_set_mouse_captured(true)


func _on_session_ended(reason: String) -> void:
	_menu.visible = true
	_menu.set_status(tr("Disconnected: %s") % reason)
	_hud.visible = false
	_menu_camera.current = true
	_set_mouse_captured(false)


func _on_connection_failed(reason: String) -> void:
	_menu.set_busy(false)
	_menu.set_status(tr("Could not connect: %s") % reason)


func _set_mouse_captured(captured: bool) -> void:
	if _headless:
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE


## Used by tools/net_smoke.*: prints a one-line summary the script checks, then quits.
func _finish_smoke_test() -> void:
	var role: String = "offline"
	if Net.is_active():
		role = "host" if Net.is_server() else "client"
	print("SMOKE role=%s peer=%d players=%d peak=%d rtt_ms=%.0f" % [
		role, Net.local_peer_id(), _spawner.player_count(), _spawner.peak_player_count, Net.rtt_ms()])
	Net.leave_silently()
	get_tree().quit()
