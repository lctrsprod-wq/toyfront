extends GdUnitTestSuite
## The bus layout from core/audio/default_bus_layout.tres must provide every bus in AudioBuses.

const SFX_CHILDREN: Array[StringName] = [
	AudioBuses.WEAPONS, AudioBuses.IMPACTS, AudioBuses.CHARACTERS, AudioBuses.VEHICLES,
]


func test_all_buses_exist() -> void:
	for bus: StringName in AudioBuses.ALL:
		assert_int(AudioServer.get_bus_index(bus)) \
			.override_failure_message("Missing audio bus %s" % bus) \
			.is_not_equal(-1)


func test_gameplay_sfx_buses_route_through_sfx() -> void:
	for bus: StringName in SFX_CHILDREN:
		var index: int = AudioServer.get_bus_index(bus)
		assert_str(String(AudioServer.get_bus_send(index))).is_equal(String(AudioBuses.SFX))
