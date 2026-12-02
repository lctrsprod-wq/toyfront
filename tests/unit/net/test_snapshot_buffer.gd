extends GdUnitTestSuite


func _make() -> SnapshotBuffer:
	var buffer: SnapshotBuffer = SnapshotBuffer.new()
	buffer.push(1.0, Vector3(0, 0, 0), 0.0)
	buffer.push(2.0, Vector3(10, 0, 0), 1.0)
	return buffer


func test_interpolates_between_snapshots() -> void:
	var buffer: SnapshotBuffer = _make()
	assert_vector(buffer.sample_position(1.5)).is_equal_approx(Vector3(5, 0, 0), Vector3(0.001, 0.001, 0.001))
	assert_float(buffer.sample_yaw(1.5)).is_equal_approx(0.5, 0.001)


func test_clamps_before_first_snapshot() -> void:
	var buffer: SnapshotBuffer = _make()
	assert_vector(buffer.sample_position(0.0)).is_equal(Vector3(0, 0, 0))


func test_extrapolation_is_limited() -> void:
	var buffer: SnapshotBuffer = _make()
	buffer.max_extrapolation = 0.2
	# velocity 10 m/s; 5 s past the last snapshot is clamped to 0.2 s -> +2 m
	assert_vector(buffer.sample_position(7.0)).is_equal_approx(Vector3(12, 0, 0), Vector3(0.001, 0.001, 0.001))


func test_ignores_out_of_order_snapshots() -> void:
	var buffer: SnapshotBuffer = _make()
	buffer.push(1.5, Vector3(100, 0, 0), 0.0)
	assert_int(buffer.size()).is_equal(2)


func test_yaw_wraps_the_short_way() -> void:
	var buffer: SnapshotBuffer = SnapshotBuffer.new()
	buffer.push(0.0, Vector3.ZERO, PI - 0.1)
	buffer.push(1.0, Vector3.ZERO, -PI + 0.1)
	var yaw: float = buffer.sample_yaw(0.5)
	assert_float(absf(yaw)).is_equal_approx(PI, 0.001)


func test_size_is_capped() -> void:
	var buffer: SnapshotBuffer = SnapshotBuffer.new()
	for i: int in SnapshotBuffer.MAX_SNAPSHOTS + 10:
		buffer.push(float(i), Vector3.ZERO, 0.0)
	assert_int(buffer.size()).is_equal(SnapshotBuffer.MAX_SNAPSHOTS)
