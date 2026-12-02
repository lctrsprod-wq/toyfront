class_name PlayerMovementData
extends Resource
## Movement tuning for player characters. Values live in data/player/*.tres.

@export_group("Speed")
@export var walk_speed: float = 4.5
@export var sprint_speed: float = 7.5
@export var aim_speed: float = 2.8

@export_group("Acceleration")
@export var ground_acceleration: float = 40.0
@export var ground_deceleration: float = 50.0
@export var air_acceleration: float = 8.0

@export_group("Jump")
@export var jump_velocity: float = 5.5
@export var gravity_scale: float = 1.0
