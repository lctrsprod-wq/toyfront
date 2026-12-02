class_name MainMenu
extends Control
## Start menu: host a game or join one by IP address.

signal host_requested(port: int)
signal join_requested(address: String, port: int)

@onready var _address_edit: LineEdit = %AddressEdit
@onready var _host_button: Button = %HostButton
@onready var _join_button: Button = %JoinButton
@onready var _quit_button: Button = %QuitButton
@onready var _status_label: Label = %StatusLabel


func _ready() -> void:
	_host_button.pressed.connect(_on_host_pressed)
	_join_button.pressed.connect(_on_join_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	set_status("")


func set_status(text: String) -> void:
	_status_label.text = text


func set_busy(busy: bool) -> void:
	_host_button.disabled = busy
	_join_button.disabled = busy


func _on_host_pressed() -> void:
	host_requested.emit(Net.DEFAULT_PORT)


func _on_join_pressed() -> void:
	var address: String = _address_edit.text.strip_edges()
	if address.is_empty():
		address = "127.0.0.1"
	join_requested.emit(address, Net.DEFAULT_PORT)


func _on_quit_pressed() -> void:
	get_tree().quit()
