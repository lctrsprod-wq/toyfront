extends GdUnitTestSuite


func test_empty_stats_are_zero() -> void:
	var stats: FrameStats = FrameStats.new()
	assert_float(stats.average()).is_equal(0.0)
	assert_float(stats.max_value()).is_equal(0.0)
	assert_float(stats.percentile(0.99)).is_equal(0.0)


func test_average_max_and_percentiles() -> void:
	var stats: FrameStats = FrameStats.new()
	for i: int in range(1, 101):
		stats.add(float(i))
	assert_int(stats.size()).is_equal(100)
	assert_float(stats.average()).is_equal_approx(50.5, 0.0001)
	assert_float(stats.max_value()).is_equal(100.0)
	assert_float(stats.percentile(0.99)).is_equal(99.0)
	assert_float(stats.percentile(0.5)).is_equal(50.0)
	assert_float(stats.percentile(1.0)).is_equal(100.0)
	assert_float(stats.percentile(0.0)).is_equal(1.0)
