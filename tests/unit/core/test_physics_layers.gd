extends GdUnitTestSuite
## PhysicsLayers constants must match the layer names in project.godot.


func test_names_match_project_settings() -> void:
	for layer: int in PhysicsLayers.NAMES:
		var setting: String = "layer_names/3d_physics/layer_%d" % layer
		assert_str(str(ProjectSettings.get_setting(setting, ""))) \
			.override_failure_message("Layer %d name mismatch in project.godot" % layer) \
			.is_equal(PhysicsLayers.NAMES[layer])


func test_layer_numbers_are_unique() -> void:
	var names: Array[String] = []
	names.assign(PhysicsLayers.NAMES.values())
	var unique: Dictionary[String, bool] = {}
	for layer_name: String in names:
		unique[layer_name] = true
	assert_int(unique.size()).is_equal(names.size())


func test_bit_converts_one_based_layer() -> void:
	assert_int(PhysicsLayers.bit(PhysicsLayers.WORLD)).is_equal(1)
	assert_int(PhysicsLayers.bit(PhysicsLayers.NPC)).is_equal(4)


func test_mask_combines_layers() -> void:
	var m: int = PhysicsLayers.mask([PhysicsLayers.WORLD, PhysicsLayers.STRUCTURE])
	assert_int(m).is_equal(1 | 8)
