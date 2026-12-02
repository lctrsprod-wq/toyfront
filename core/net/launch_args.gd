class_name LaunchArgs
extends RefCounted
## User command-line arguments (after "--"), used to start several instances quickly:
##   --host                     start hosting immediately
##   --connect=ADDRESS          join ADDRESS immediately
##   --port=N                   port for host/connect
##   --quit-after-seconds=N     quit after N seconds and log a smoke-test summary
##   --smoke-use-lever          smoke test: toggle the test lever 2 s after joining
##   --spike-npcs=N             T-012 spike: host spawns N dummy NPCs; any peer records metrics
##   --spike-sync=MODE          T-012 spike sync mode: per_unit (default) or batched

const SPIKE_SYNC_MODES: Array[StringName] = [&"per_unit", &"batched"]
const MAX_SPIKE_NPCS: int = 256

var host: bool = false
var connect_address: String = ""
var port: int = 0
var quit_after_seconds: float = 0.0
var smoke_use_lever: bool = false
var spike_npcs: int = 0
var spike_sync: StringName = &"per_unit"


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
		elif arg.begins_with("--spike-npcs="):
			var npcs: String = arg.get_slice("=", 1)
			if npcs.is_valid_int():
				result.spike_npcs = clampi(npcs.to_int(), 0, MAX_SPIKE_NPCS)
		elif arg.begins_with("--spike-sync="):
			var mode: StringName = StringName(arg.get_slice("=", 1).strip_edges())
			if mode in SPIKE_SYNC_MODES:
				result.spike_sync = mode
	return result
