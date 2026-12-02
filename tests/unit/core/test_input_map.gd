extends GdUnitTestSuite
## Input actions used by the game must be defined in project.godot (no hard-coded keys in code).

const REQUIRED_ACTIONS: Array[StringName] = [
	&"move_forward", &"move_back", &"move_left", &"move_right",
	&"sprint", &"jump", &"crouch",
	&"fire", &"aim", &"reload", &"weapon_1", &"weapon_2",
	&"interact", &"switch_shoulder",
	&"build_mode", &"shop",
	&"order_context", &"order_follow", &"order_hold", &"order_radial",
	&"scoreboard", &"pause_menu", &"debug_overlay", &"debug_console",
]


func test_required_actions_exist() -> void:
	for action: StringName in REQUIRED_ACTIONS:
		assert_bool(InputMap.has_action(action)) \
			.override_failure_message("Missing input action %s" % action) \
			.is_true()


func test_every_action_has_an_event() -> void:
	for action: StringName in REQUIRED_ACTIONS:
		assert_int(InputMap.action_get_events(action).size()) \
			.override_failure_message("Action %s has no events" % action) \
			.is_greater(0)
