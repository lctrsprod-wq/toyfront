extends GdUnitTestSuite


func test_round_trip_within_one_centimetre() -> void:
	var positions: PackedVector3Array = PackedVector3Array([Vector3(1.234, 0.5, -17.891), Vector3(-39.99, 3.0, 39.99)])
	var yaws: PackedFloat32Array = PackedFloat32Array([0.0, 2.5])
	var payload: PackedByteArray = NpcStateCodec.encode(positions, yaws)
	assert_int(payload.size()).is_equal(2 * NpcStateCodec.BYTES_PER_NPC)
	assert_int(NpcStateCodec.count(payload)).is_equal(2)
	for i: int in positions.size():
		var decoded: Vector3 = NpcStateCodec.decode_position(payload, i)
		assert_float(decoded.distance_to(positions[i])).is_less_equal(0.01)
		assert_float(absf(angle_difference(NpcStateCodec.decode_yaw(payload, i), yaws[i]))).is_less_equal(TAU / 256.0)


func test_clamps_out_of_range_positions() -> void:
	var payload: PackedByteArray = NpcStateCodec.encode(PackedVector3Array([Vector3(1000.0, -1000.0, 0.0)]), PackedFloat32Array([0.0]))
	var decoded: Vector3 = NpcStateCodec.decode_position(payload, 0)
	assert_float(decoded.x).is_equal_approx(327.67, 0.001)
	assert_float(decoded.y).is_equal_approx(-327.67, 0.001)


func test_negative_and_wrapped_yaw() -> void:
	assert_int(NpcStateCodec.encode_yaw(-PI)).is_equal(128)
	assert_int(NpcStateCodec.encode_yaw(TAU)).is_equal(0)
	assert_int(NpcStateCodec.encode_yaw(TAU - 0.001)).is_equal(0)


func test_rejects_truncated_payload() -> void:
	var payload: PackedByteArray = PackedByteArray()
	payload.resize(NpcStateCodec.BYTES_PER_NPC + 3)
	assert_int(NpcStateCodec.count(payload)).is_equal(-1)
