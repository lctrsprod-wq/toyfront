extends Node
## Cosmetic event bus (autoload "GameEvents"): audio, VFX and UI listen here.
## Gameplay logic never depends on these signals (TECHNICAL_DESIGN §9).

## Something was used (lever, ammo crate, ...). kind maps to a SoundEvent id.
signal interactable_used(kind: StringName, position: Vector3)
## The local player's interaction prompt changed; empty string hides it.
signal local_interaction_prompt_changed(prompt: String)
