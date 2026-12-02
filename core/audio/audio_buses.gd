class_name AudioBuses
extends RefCounted
## Names of the audio buses defined in core/audio/default_bus_layout.tres.
## Game code refers to buses only through these constants.

const MASTER: StringName = &"Master"
const MUSIC: StringName = &"Music"
const SFX: StringName = &"SFX"
const WEAPONS: StringName = &"Weapons"
const IMPACTS: StringName = &"Impacts"
const CHARACTERS: StringName = &"Characters"
const VEHICLES: StringName = &"Vehicles"
const UI: StringName = &"UI"
const AMBIENCE: StringName = &"Ambience"

const ALL: Array[StringName] = [MASTER, MUSIC, SFX, WEAPONS, IMPACTS, CHARACTERS, VEHICLES, UI, AMBIENCE]
