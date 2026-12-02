extends GdUnitTestSuite


func test_defaults() -> void:
	var args: LaunchArgs = LaunchArgs.parse(PackedStringArray(), 24680)
	assert_bool(args.host).is_false()
	assert_str(args.connect_address).is_empty()
	assert_int(args.port).is_equal(24680)
	assert_float(args.quit_after_seconds).is_equal(0.0)


func test_parses_all_options() -> void:
	var args: LaunchArgs = LaunchArgs.parse(
		PackedStringArray(["--host", "--connect=192.168.1.5", "--port=30000", "--quit-after-seconds=8"]), 24680)
	assert_bool(args.host).is_true()
	assert_str(args.connect_address).is_equal("192.168.1.5")
	assert_int(args.port).is_equal(30000)
	assert_float(args.quit_after_seconds).is_equal(8.0)


func test_rejects_invalid_port() -> void:
	var args: LaunchArgs = LaunchArgs.parse(PackedStringArray(["--port=99999"]), 24680)
	assert_int(args.port).is_equal(24680)


func test_smoke_use_lever_flag() -> void:
	var args: LaunchArgs = LaunchArgs.parse(PackedStringArray(["--smoke-use-lever"]), 24680)
	assert_bool(args.smoke_use_lever).is_true()


func test_spike_options() -> void:
	var args: LaunchArgs = LaunchArgs.parse(PackedStringArray(["--spike-npcs=32", "--spike-sync=batched"]), 24680)
	assert_int(args.spike_npcs).is_equal(32)
	assert_str(String(args.spike_sync)).is_equal("batched")


func test_spike_options_are_validated() -> void:
	var args: LaunchArgs = LaunchArgs.parse(PackedStringArray(["--spike-npcs=100000", "--spike-sync=magic"]), 24680)
	assert_int(args.spike_npcs).is_equal(LaunchArgs.MAX_SPIKE_NPCS)
	assert_str(String(args.spike_sync)).is_equal("per_unit")
	var none: LaunchArgs = LaunchArgs.parse(PackedStringArray(["--spike-npcs=abc"]), 24680)
	assert_int(none.spike_npcs).is_equal(0)
