extends GdUnitTestSuite


func test_reach_inside_and_outside() -> void:
	assert_bool(Interactable.is_within_reach(Vector3(0, 0, 0), Vector3(0, 0, 2.9), 3.0)).is_true()
	assert_bool(Interactable.is_within_reach(Vector3(0, 0, 0), Vector3(0, 0, 3.1), 3.0)).is_false()


func test_send_to_server_offline_is_noop() -> void:
	# Not hosting or connected: requests are dropped instead of erroring.
	var target: Node = auto_free(Node.new())
	Net.send_to_server(target, &"request_use")
	assert_bool(Net.is_active()).is_false()
