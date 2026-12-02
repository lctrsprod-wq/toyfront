class_name InputFrame
extends RefCounted
## One physics tick of player intent. Built by PlayerInput, consumed by PlayerMotor.
## Kept transport-friendly so movement can later move to the server (ADR-0004).

## x = right, y = back (Input.get_vector convention: forward is negative y).
var move: Vector2 = Vector2.ZERO
var sprint: bool = false
var jump: bool = false
var aim: bool = false
## Camera yaw/pitch in radians.
var yaw: float = 0.0
var pitch: float = 0.0
