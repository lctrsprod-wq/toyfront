extends Node
## Project logger (autoload "Log").
## Usage: Log.info(&"net", "Peer %d connected" % id)
## Channels let us filter noisy systems (net, ai, build, ...).

enum Level { DEBUG, INFO, WARN, ERROR }

## Messages below this level are dropped.
var min_level: Level = Level.DEBUG if OS.is_debug_build() else Level.INFO
## Channels muted at runtime (e.g. from the debug console).
var muted_channels: Dictionary[StringName, bool] = {}

var _warned_once: Dictionary[String, bool] = {}


func debug(channel: StringName, message: String) -> void:
	_write(Level.DEBUG, channel, message)


func info(channel: StringName, message: String) -> void:
	_write(Level.INFO, channel, message)


func warn(channel: StringName, message: String) -> void:
	_write(Level.WARN, channel, message)


func error(channel: StringName, message: String) -> void:
	_write(Level.ERROR, channel, message)


## Logs a warning only the first time a given key is seen (e.g. a missing sound).
func warn_once(channel: StringName, key: String, message: String) -> void:
	if _warned_once.has(key):
		return
	_warned_once[key] = true
	warn(channel, message)


func _write(level: Level, channel: StringName, message: String) -> void:
	if level < min_level or muted_channels.get(channel, false):
		return
	var line: String = "[%s] [%s] [%s] %s" % [_timestamp(), Level.keys()[level], channel, message]
	match level:
		Level.WARN:
			push_warning(line)
		Level.ERROR:
			push_error(line)
	print(line)


func _timestamp() -> String:
	return "%.3f" % (Time.get_ticks_msec() / 1000.0)
