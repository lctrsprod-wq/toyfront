class_name LaunchArgs
extends RefCounted
## User command-line arguments (after "--"), used to start several instances quickly:
##   --host                     start hosting immediately
##   --connect=ADDRESS          join ADDRESS immediately
##   --port=N                   port for host/connect
##   --quit-after-seconds=N     quit after N seconds and log a smoke-test summary
##   --smoke-use-lever          smoke test: toggle the test lever 2 s after joining

var host: bool = false
var connect_address: String = ""
var port: int = 0
var quit_after_seconds: float = 0.0
var smoke_use_lever: bool = false


static func parse(args: PackedStringArray, default_port: int) -> LaunchArgs:
	var result: LaunchArgs = LaunchArgs.new()
	result.port = default_port
	for arg: String in args:
		if arg == "--host":
			result.host = true
		elif arg == "--smoke-use-lever":
			result.smoke_use_lever = true
		elif arg.begins_with("--connect="):
			result.connect_address = arg.get_slice("=", 1).strip_edges()
		elif arg.begins_with("--port="):
			var value: String = arg.get_slice("=", 1)
			if value.is_valid_int() and value.to_int() > 0 and value.to_int() < 65536:
				result.port = value.to_int()
		elif arg.begins_with("--quit-after-seconds="):
			var seconds: String = arg.get_slice("=", 1)
			if seconds.is_valid_float():
				result.quit_after_seconds = maxf(seconds.to_float(), 0.0)
	return result
