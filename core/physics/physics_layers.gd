class_name PhysicsLayers
extends RefCounted
## Physics layer numbers (1-based, as shown in the editor) and helpers.
## Must match [code][layer_names][/code] in project.godot; a unit test checks this.

const WORLD: int = 1
const PLAYER: int = 2
const NPC: int = 3
const STRUCTURE: int = 4
const DESTRUCTIBLE: int = 5
const VEHICLE: int = 6
const PROJECTILE: int = 7
const HURTBOX: int = 8
const INTERACTABLE: int = 9
const DEBRIS: int = 10
const BUILD_BLOCKER: int = 11
const CAPTURE_ZONE: int = 12

## Layer number -> name used in project settings.
const NAMES: Dictionary[int, String] = {
	WORLD: "world",
	PLAYER: "player",
	NPC: "npc",
	STRUCTURE: "structure",
	DESTRUCTIBLE: "destructible",
	VEHICLE: "vehicle",
	PROJECTILE: "projectile",
	HURTBOX: "hurtbox",
	INTERACTABLE: "interactable",
	DEBRIS: "debris",
	BUILD_BLOCKER: "build_blocker",
	CAPTURE_ZONE: "capture_zone",
}


## Returns the collision bit for a 1-based layer number.
static func bit(layer: int) -> int:
	assert(layer >= 1 and layer <= 32, "Physics layer must be in 1..32")
	return 1 << (layer - 1)


## Combines several 1-based layer numbers into one collision mask.
static func mask(layers: Array[int]) -> int:
	var result: int = 0
	for layer: int in layers:
		result |= bit(layer)
	return result
