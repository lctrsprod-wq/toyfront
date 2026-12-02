class_name NpcSpikeProbe
extends Node
## T-012: after a warm-up, records frame time, dummy step cost (server) and traffic,
## then reports one SPIKE summary line and a CSV row in user://perf/ (TEST_PLAN §6.2).

const WARMUP_SECONDS: float = 5.0
const CSV_DIR: String = "user://perf"

@export var director: NpcSpikeDirector

var _frame_ms: FrameStats = FrameStats.new()
var _step_ms: FrameStats = FrameStats.new()
var _physics_ms: FrameStats = FrameStats.new()
var _out_kbps: FrameStats = FrameStats.new()
var _in_kbps: FrameStats = FrameStats.new()
var _elapsed: float = 0.0
var _second_timer: float = 0.0


func _ready() -> void:
	set_process(false)
	set_physics_process(false)


func begin() -> void:
	_elapsed = 0.0
	for stats: FrameStats in [_frame_ms, _step_ms, _physics_ms, _out_kbps, _in_kbps]:
		stats.clear()
	set_process(true)
	set_physics_process(true)


func is_running() -> bool:
	return is_processing()


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed < WARMUP_SECONDS:
		return
	_frame_ms.add(delta * 1000.0)
	_second_timer += delta
	if _second_timer >= 1.0:
		_second_timer -= 1.0
		_out_kbps.add(Net.bytes_sent_per_second / 1024.0)
		_in_kbps.add(Net.bytes_received_per_second / 1024.0)
		_physics_ms.add(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)


func _physics_process(_delta: float) -> void:
	if _elapsed >= WARMUP_SECONDS and Net.is_active() and Net.is_server():
		_step_ms.add(director.last_step_usec / 1000.0)


func summary_line(role: String) -> String:
	var frame_avg: float = maxf(_frame_ms.average(), 0.001)
	var frame_p99: float = maxf(_frame_ms.percentile(0.99), 0.001)
	return "SPIKE role=%s mode=%s npcs=%d seconds=%.0f fps_avg=%.0f fps_1pct_low=%.0f frame_ms_p99=%.2f npc_step_ms_avg=%.3f npc_step_ms_max=%.3f physics_ms_avg=%.2f out_kbps=%.1f in_kbps=%.1f" % [
		role, director.mode, director.npc_count(), _frame_ms.size() * frame_avg / 1000.0,
		1000.0 / frame_avg, 1000.0 / frame_p99, frame_p99,
		_step_ms.average(), _step_ms.max_value(), _physics_ms.average(),
		_out_kbps.average(), _in_kbps.average(),
	]


## Appends the summary to user://perf/npc_spike.csv (header on first write).
func write_csv(role: String) -> void:
	DirAccess.make_dir_recursive_absolute(CSV_DIR)
	var path: String = CSV_DIR.path_join("npc_spike.csv")
	var is_new: bool = not FileAccess.file_exists(path)
	var file: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE if not is_new else FileAccess.WRITE)
	if file == null:
		Log.warn(&"spike", "Cannot write %s" % path)
		return
	if is_new:
		file.store_line("time,os,role,mode,npcs,fps_avg,fps_1pct_low,frame_ms_p99,npc_step_ms_avg,npc_step_ms_max,physics_ms_avg,out_kbps,in_kbps")
	file.seek_end()
	var frame_avg: float = maxf(_frame_ms.average(), 0.001)
	var frame_p99: float = maxf(_frame_ms.percentile(0.99), 0.001)
	file.store_line("%s,%s,%s,%s,%d,%.0f,%.0f,%.2f,%.3f,%.3f,%.2f,%.1f,%.1f" % [
		Time.get_datetime_string_from_system(), OS.get_name(), role, director.mode, director.npc_count(),
		1000.0 / frame_avg, 1000.0 / frame_p99, frame_p99,
		_step_ms.average(), _step_ms.max_value(), _physics_ms.average(),
		_out_kbps.average(), _in_kbps.average(),
	])
	Log.info(&"spike", "Results appended to %s" % ProjectSettings.globalize_path(path))
