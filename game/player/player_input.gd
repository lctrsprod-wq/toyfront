class_name PlayerInput
extends Node
## Reads local input actions into an InputFrame. Enabled only for the local player.
## Returns an empty frame while the mouse is free (menus, Esc), so UI never moves the character.

var enabled: bool = false


func sample(yaw: float, pitch: float) -> InputFrame:
	var frame: InputFrame = InputFrame.new()
	frame.yaw = yaw
	frame.pitch = pitch
	if not enabled or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return frame
	frame.move = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	frame.sprint = Input.is_action_pressed(&"sprint")
	frame.jump = Input.is_action_just_pressed(&"jump")
	frame.aim = Input.is_action_pressed(&"aim")
	return frame
