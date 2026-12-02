class_name DebugOverlay
extends CanvasLayer
## F3 overlay: frame timing and network state. Extended with traffic and entity counts later (T-011).

@export var player_spawner: PlayerSpawner

@onready var _label: Label = $Label


func _ready() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_overlay"):
		visible = not visible


func _process(_delta: float) -> void:
	if not visible:
		return
	var role: String = "offline"
	if Net.is_active():
		role = "host" if Net.is_server() else "client"
	var players: int = player_spawner.player_count() if player_spawner != null else 0
	_label.text = "FPS %d | process %.1f ms | physics %.1f ms\n%s | peer %d | players %d\nRTT %.0f ms | clock offset %.1f ms\nnet out %.1f KB/s | in %.1f KB/s" % [
		Engine.get_frames_per_second(),
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		role, Net.local_peer_id(), players,
		Net.rtt_ms(), Net.clock.offset * 1000.0,
		Net.bytes_sent_per_second / 1024.0, Net.bytes_received_per_second / 1024.0,
	]
