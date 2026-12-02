class_name SoundEvent
extends Resource
## A playable sound: one of several streams, picked at random, on a given bus.
## Lives in data/audio/events/<id>.tres; the file name must equal id.
## Authors replace audio by editing streams here; game code only references the id.

@export var id: StringName = &""
@export var streams: Array[AudioStream] = []
@export var bus: StringName = AudioBuses.SFX
@export_range(-40.0, 12.0) var volume_db: float = 0.0
## Random pitch spread, e.g. 0.05 means 0.95..1.05.
@export_range(0.0, 0.5) var pitch_variation: float = 0.05
## Maximum simultaneous voices of this event.
@export_range(1, 32) var max_polyphony: int = 4
## 3D sounds are positioned in the world; 2D sounds are UI/music-like.
@export var spatial: bool = true
@export var max_distance: float = 60.0


func pick_stream() -> AudioStream:
	if streams.is_empty():
		return null
	return streams[randi() % streams.size()]
