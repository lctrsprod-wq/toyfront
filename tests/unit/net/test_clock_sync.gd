extends GdUnitTestSuite


func test_symmetric_delay_gives_exact_offset() -> void:
	var clock: ClockSync = ClockSync.new()
	# Client sends at 10.0, server clock reads 105.05 on receipt, reply arrives at 10.1.
	clock.add_sample(10.0, 105.05, 10.1)
	assert_float(clock.rtt).is_equal_approx(0.1, 0.0001)
	assert_float(clock.offset).is_equal_approx(95.0, 0.0001)
	assert_float(clock.to_server_time(20.0)).is_equal_approx(115.0, 0.0001)


func test_median_ignores_single_outlier() -> void:
	var clock: ClockSync = ClockSync.new()
	for i: int in 4:
		var t: float = float(i)
		clock.add_sample(t, t + 50.025, t + 0.05)
	clock.add_sample(10.0, 60.5, 11.0) # one very late reply
	assert_float(clock.offset).is_equal_approx(50.0, 0.001)


func test_keeps_only_recent_samples() -> void:
	var clock: ClockSync = ClockSync.new()
	for i: int in ClockSync.MAX_SAMPLES + 5:
		clock.add_sample(float(i), float(i), float(i))
	assert_int(clock.sample_count()).is_equal(ClockSync.MAX_SAMPLES)
