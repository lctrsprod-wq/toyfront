class_name PlayerCamera
extends Node3D
## Third-person over-the-shoulder camera for the local player.
## Top-level node that follows the target: yaw on this node, pitch on the Pitch child,
## distance and collision handled by the SpringArm.

@export var target: CollisionObject3D
@export var height: float = 1.45
@export var mouse_sensitivity: float = 0.0025
@export var min_pitch_degrees: float = -70.0
@export var max_pitch_degrees: float = 55.0
@export var shoulder_offset: float = 0.6
@export var normal_distance: float = 3.5
@export var aim_distance: float = 1.8
@export var normal_fov: float = 70.0
@export var aim_fov: float = 50.0
@export var zoom_speed: float = 12.0

var yaw: float = 0.0
var pitch: float = 0.0

var _active: bool = false
var _shoulder_sign: float = 1.0

@onready var _pitch_pivot: Node3D = $Pitch
@onready var _spring_arm: SpringArm3D = $Pitch/SpringArm
@onready var _camera: Camera3D = $Pitch/SpringArm/Camera


func _ready() -> void:
	top_level = true
	_spring_arm.collision_mask = PhysicsLayers.mask([
		PhysicsLayers.WORLD, PhysicsLayers.STRUCTURE, PhysicsLayers.DESTRUCTIBLE,
	])
	_apply_active()


func set_active(active: bool) -> void:
	_active = active
	if is_node_ready():
		_apply_active()


func is_aiming() -> bool:
	return _active and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_action_pressed(&"aim")


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null:
		yaw = wrapf(yaw - motion.relative.x * mouse_sensitivity, -PI, PI)
		pitch = clampf(pitch - motion.relative.y * mouse_sensitivity,
				deg_to_rad(min_pitch_degrees), deg_to_rad(max_pitch_degrees))
	elif event.is_action_pressed(&"switch_shoulder"):
		_shoulder_sign = -_shoulder_sign


func _process(delta: float) -> void:
	global_position = target.global_position + Vector3.UP * height
	rotation = Vector3(0.0, yaw, 0.0)
	_pitch_pivot.rotation.x = pitch
	var aiming: bool = is_aiming()
	var weight: float = 1.0 - exp(-zoom_speed * delta)
	_spring_arm.spring_length = lerpf(_spring_arm.spring_length, aim_distance if aiming else normal_distance, weight)
	_spring_arm.position.x = lerpf(_spring_arm.position.x, shoulder_offset * _shoulder_sign, weight)
	_camera.fov = lerpf(_camera.fov, aim_fov if aiming else normal_fov, weight)


func _apply_active() -> void:
	_camera.current = _active
	set_process(_active)
	set_process_unhandled_input(_active)
	if _active and target != null:
		yaw = target.global_rotation.y
		_spring_arm.add_excluded_object(target.get_rid())
