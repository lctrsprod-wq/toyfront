class_name Lever
extends Node3D
## Test prop for T-010: a lever any player can toggle. The server owns `is_on`;
## StateSync replicates it, and the setter updates visuals and fires a cosmetic event on every peer.

@export var is_on: bool = false:
	set(value):
		if value == is_on:
			return
		is_on = value
		if is_node_ready():
			_apply_state(true)

const GROUP: StringName = &"levers"

@onready var _interactable: Interactable = $Interactable
@onready var _handle: Node3D = $Handle


func _ready() -> void:
	add_to_group(GROUP)
	_interactable.used.connect(_on_used)
	_apply_state(false)


## Local request to toggle (used by the HUD path via Interactable and by the smoke test).
func use_from_local() -> void:
	_interactable.use_from_local()


## Server only.
func _on_used(_peer_id: int) -> void:
	is_on = not is_on


func _apply_state(announce: bool) -> void:
	_handle.rotation_degrees.x = -35.0 if is_on else 35.0
	_interactable.prompt = "Lever: turn off" if is_on else "Lever: turn on"
	if announce:
		GameEvents.interactable_used.emit(&"lever", global_position)
