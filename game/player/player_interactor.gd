class_name PlayerInteractor
extends Node
## Local player only: finds the Interactable under the crosshair, shows its prompt,
## and sends a use request when the interact key is pressed.

## Camera that defines "under the crosshair".
@export var camera: Camera3D
## The player body (excluded from the ray).
@export var body: CollisionObject3D
@export var ray_length: float = 8.0

var enabled: bool = false

var _current: Interactable = null


func _physics_process(_delta: float) -> void:
	if not enabled:
		return
	_set_current(_find_target())


func _unhandled_input(event: InputEvent) -> void:
	if enabled and _current != null and event.is_action_pressed(&"interact") \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_current.use_from_local()


func _find_target() -> Interactable:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return null
	var from: Vector3 = camera.global_position
	var to: Vector3 = from - camera.global_basis.z * ray_length
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, PhysicsLayers.mask([
		PhysicsLayers.WORLD, PhysicsLayers.STRUCTURE, PhysicsLayers.DESTRUCTIBLE, PhysicsLayers.INTERACTABLE,
	]), [body.get_rid()])
	query.collide_with_areas = true
	var hit: Dictionary = body.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	var target: Interactable = hit.get("collider") as Interactable
	if target == null:
		return null
	if not Interactable.is_within_reach(body.global_position, target.global_position, target.max_distance):
		return null
	return target


func _set_current(target: Interactable) -> void:
	if target == _current:
		return
	_current = target
	var prompt: String = "" if target == null else tr("[E] %s") % tr(target.prompt)
	GameEvents.local_interaction_prompt_changed.emit(prompt)
