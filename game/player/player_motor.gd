class_name PlayerMotor
extends RefCounted
## Pure movement math for the player character: no scene access, unit-tested.


## Returns the new velocity for one physics step.
static func compute_velocity(
		current: Vector3,
		frame: InputFrame,
		on_floor: bool,
		delta: float,
		data: PlayerMovementData,
		gravity: float) -> Vector3:
	var result: Vector3 = current
	var wish: Vector3 = Basis(Vector3.UP, frame.yaw) * Vector3(frame.move.x, 0.0, frame.move.y)
	if wish.length_squared() > 1.0:
		wish = wish.normalized()

	var target: Vector3 = wish * target_speed(frame, data)
	var accel: float = data.air_acceleration
	if on_floor:
		accel = data.ground_deceleration if wish.is_zero_approx() else data.ground_acceleration
	var horizontal: Vector3 = Vector3(result.x, 0.0, result.z).move_toward(target, accel * delta)
	result.x = horizontal.x
	result.z = horizontal.z

	if on_floor:
		if frame.jump:
			result.y = data.jump_velocity
		elif result.y < 0.0:
			result.y = 0.0
	else:
		result.y -= gravity * data.gravity_scale * delta
	return result


## Sprinting only works moving forward and not while aiming.
static func target_speed(frame: InputFrame, data: PlayerMovementData) -> float:
	if frame.aim:
		return data.aim_speed
	if frame.sprint and frame.move.y < 0.0:
		return data.sprint_speed
	return data.walk_speed
