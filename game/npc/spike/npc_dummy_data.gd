class_name NpcDummyData
extends Resource
## Tuning for the T-012 spike dummies. Values live in data/npc/*.tres.

@export var id: StringName = &""
## Walking speed on the navmesh, m/s.
@export var move_speed: float = 3.5
## How close to a waypoint counts as reached, m.
@export var waypoint_reach: float = 0.6
## Where the dummies spawn, around the map origin, m.
@export var spawn_radius: float = 18.0
