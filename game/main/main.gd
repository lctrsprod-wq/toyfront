extends Node
## Root scene. For now it only reports that the project boots;
## menus and match loading arrive in later stage 1 tasks.


func _ready() -> void:
	Log.info(&"boot", "TOYFRONT %s on Godot %s (%s)" % [
		ProjectSettings.get_setting("application/config/version"),
		Engine.get_version_info().get("string", "?"),
		OS.get_name(),
	])
