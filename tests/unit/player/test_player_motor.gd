extends GdUnitTestSuite

const DT: float = 1.0 / 60.0
const GRAVITY: float = 9.8

var _data: PlayerMovementData


func before_test() -> void:
	_data = load("res://data/player/player_movement.tres") as PlayerMovementData


func _frame(move: Vector2, sprint: bool = false, aim: bool = false, jump: bool = false) -> InputFrame:
	var frame: InputFrame = InputFrame.new()
	frame.move = move
	frame.sprint = sprint
	frame.aim = aim
	frame.jump = jump
	return frame


func _run(frame: InputFrame, steps: int) -> Vector3:
	var velocity: Vector3 = Vector3.ZERO
	for i: int in steps:
		velocity = PlayerMotor.compute_velocity(velocity, frame, true, DT, _data, GRAVITY)
	return velocity


func test_data_resource_loads() -> void:
	assert_object(_data).is_not_null()
	assert_float(_data.sprint_speed).is_greater(_data.walk_speed)
	assert_float(_data.walk_speed).is_greater(_data.aim_speed)


func test_walk_reaches_walk_speed_forward() -> void:
	var v: Vector3 = _run(_frame(Vector2(0, -1)), 60)
	assert_float(v.length()).is_equal_approx(_data.walk_speed, 0.01)
	assert_float(v.z).is_less(0.0) # forward is -Z at yaw 0


func test_sprint_is_faster_but_not_while_aiming() -> void:
	assert_float(_run(_frame(Vector2(0, -1), true), 60).length()).is_equal_approx(_data.sprint_speed, 0.01)
	assert_float(_run(_frame(Vector2(0, -1), true, true), 60).length()).is_equal_approx(_data.aim_speed, 0.01)


func test_no_sprint_backwards() -> void:
	assert_float(_run(_frame(Vector2(0, 1), true), 60).length()).is_equal_approx(_data.walk_speed, 0.01)


func test_yaw_rotates_movement() -> void:
	var frame: InputFrame = _frame(Vector2(0, -1))
	frame.yaw = PI / 2.0 # facing -X
	var v: Vector3 = _run(frame, 60)
	assert_float(v.x).is_less(-_data.walk_speed + 0.01)


func test_stops_without_input() -> void:
	var moving: Vector3 = _run(_frame(Vector2(0, -1)), 60)
	var v: Vector3 = moving
	for i: int in 30:
		v = PlayerMotor.compute_velocity(v, _frame(Vector2.ZERO), true, DT, _data, GRAVITY)
	assert_float(v.length()).is_equal_approx(0.0, 0.001)


func test_jump_and_gravity() -> void:
	var v: Vector3 = PlayerMotor.compute_velocity(Vector3.ZERO, _frame(Vector2.ZERO, false, false, true), true, DT, _data, GRAVITY)
	assert_float(v.y).is_equal(_data.jump_velocity)
	var airborne: Vector3 = PlayerMotor.compute_velocity(v, _frame(Vector2.ZERO), false, DT, _data, GRAVITY)
	assert_float(airborne.y).is_equal_approx(_data.jump_velocity - GRAVITY * DT, 0.0001)
