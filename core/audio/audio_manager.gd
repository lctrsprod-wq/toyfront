extends Node
## Plays SoundEvents from pooled players (autoload "AudioManager").
## Game systems emit GameEvents; this node maps them to sounds (ADR-0010).

const EVENTS_DIR: String = "res://data/audio/events/"
const POOL_3D_SIZE: int = 24
const POOL_2D_SIZE: int = 8

var _cache: Dictionary[StringName, SoundEvent] = {}
var _pool_3d: Array[AudioStreamPlayer3D] = []
var _pool_2d: Array[AudioStreamPlayer] = []
var _voices: Dictionary[StringName, int] = {}


func _ready() -> void:
	for i: int in POOL_3D_SIZE:
		var player_3d: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		player_3d.finished.connect(_on_voice_finished.bind(player_3d))
		add_child(player_3d)
		_pool_3d.append(player_3d)
	for i: int in POOL_2D_SIZE:
		var player_2d: AudioStreamPlayer = AudioStreamPlayer.new()
		player_2d.finished.connect(_on_voice_finished.bind(player_2d))
		add_child(player_2d)
		_pool_2d.append(player_2d)
	GameEvents.interactable_used.connect(_on_interactable_used)


## Plays a sound event. Returns false if it is missing, has no audio yet, or is at its voice limit.
func play_event(id: StringName, position: Vector3 = Vector3.ZERO) -> bool:
	var event: SoundEvent = get_event(id)
	if event == null:
		return false
	var stream: AudioStream = event.pick_stream()
	if stream == null:
		Log.warn_once(&"audio", "no_stream:%s" % id, "Sound event '%s' has no audio files yet" % id)
		return false
	if _voices.get(id, 0) >= event.max_polyphony:
		return false
	var pitch: float = 1.0 + randf_range(-event.pitch_variation, event.pitch_variation)
	if event.spatial:
		var voice_3d: AudioStreamPlayer3D = _free_voice_3d()
		if voice_3d == null:
			return false
		voice_3d.stream = stream
		voice_3d.bus = event.bus
		voice_3d.volume_db = event.volume_db
		voice_3d.pitch_scale = pitch
		voice_3d.max_distance = event.max_distance
		voice_3d.global_position = position
		voice_3d.set_meta(&"event_id", id)
		voice_3d.play()
	else:
		var voice_2d: AudioStreamPlayer = _free_voice_2d()
		if voice_2d == null:
			return false
		voice_2d.stream = stream
		voice_2d.bus = event.bus
		voice_2d.volume_db = event.volume_db
		voice_2d.pitch_scale = pitch
		voice_2d.set_meta(&"event_id", id)
		voice_2d.play()
	_voices[id] = _voices.get(id, 0) + 1
	return true


## Loads (and caches) data/audio/events/<id>.tres. Returns null and warns once if missing.
func get_event(id: StringName) -> SoundEvent:
	if _cache.has(id):
		return _cache[id]
	var path: String = EVENTS_DIR + String(id) + ".tres"
	if not ResourceLoader.exists(path):
		Log.warn_once(&"audio", "missing:%s" % id, "Sound event '%s' not found at %s" % [id, path])
		return null
	var event: SoundEvent = load(path) as SoundEvent
	_cache[id] = event
	return event


func _free_voice_3d() -> AudioStreamPlayer3D:
	for voice: AudioStreamPlayer3D in _pool_3d:
		if not voice.playing:
			return voice
	return null


func _free_voice_2d() -> AudioStreamPlayer:
	for voice: AudioStreamPlayer in _pool_2d:
		if not voice.playing:
			return voice
	return null


func _on_voice_finished(voice: Node) -> void:
	var id: StringName = voice.get_meta(&"event_id", &"")
	if _voices.has(id):
		_voices[id] = maxi(_voices[id] - 1, 0)


func _on_interactable_used(kind: StringName, position: Vector3) -> void:
	play_event(kind, position)
