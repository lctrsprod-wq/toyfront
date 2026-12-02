extends GdUnitTestSuite
## Every sound event file must load, match its file name and use an existing bus.


func _event_files() -> PackedStringArray:
	var files: PackedStringArray = []
	for file: String in DirAccess.get_files_at(AudioManager.EVENTS_DIR):
		if file.ends_with(".tres"):
			files.append(file)
	return files


func test_events_exist() -> void:
	assert_int(_event_files().size()).is_greater(0)


func test_event_files_are_valid() -> void:
	for file: String in _event_files():
		var event: SoundEvent = load(AudioManager.EVENTS_DIR + file) as SoundEvent
		assert_object(event).override_failure_message("%s is not a SoundEvent" % file).is_not_null()
		assert_str(String(event.id)).override_failure_message("%s: id must equal file name" % file) \
			.is_equal(file.get_basename())
		assert_int(AudioServer.get_bus_index(event.bus)) \
			.override_failure_message("%s: unknown bus %s" % [file, event.bus]).is_not_equal(-1)


func test_missing_event_is_safe() -> void:
	assert_bool(AudioManager.play_event(&"does_not_exist", Vector3.ZERO)).is_false()


func test_event_without_audio_is_safe() -> void:
	# The lever placeholder has no audio files yet; playing it must not fail loudly.
	assert_bool(AudioManager.play_event(&"lever", Vector3.ZERO)).is_false()
