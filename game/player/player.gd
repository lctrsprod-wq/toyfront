class_name Player
extends CharacterBody3D
## Player character root.
## Movement is owned by the controlling peer (ADR-0004): it simulates locally and publishes
## sync_* properties through MotionSync. Every other peer renders it via SnapshotBuffer.
## Health, weapons and other server-owned state arrive in stage 2 on a separate synchronizer.

const GROUP: StringName = &"players"

@export var movement: PlayerMovementData

## Peer that controls this character. Set by PlayerSpawner before the node enters the tree.
var owner_peer_id: int = 1

## Replicated by MotionSync (authority = owner peer).
var sync_position: Vector3 = Vector3.ZERO
var sync_yaw: float = 0.0
var sync_pitch: float = 0.0
## Server-clock time at which the sync_* values were sampled.
var sync_time: float = 0.0

var _buffer: SnapshotBuffer = SnapshotBuffer.new()
var _gravity: float = 9.8

@onready var _motion_sync: MultiplayerSynchronizer = $MotionSync
@onready var _input: PlayerInput = $PlayerInput
@onready var _camera_rig: PlayerCamera = $CameraRig
@onready var _name_label: Label3D = $NameLabel
@onready var _interactor: PlayerInteractor = $Interactor


func _enter_tree() -> void:
	# Authority must be set before the synchronizer starts replicating.
	$MotionSync.set_multiplayer_authority(owner_peer_id)


func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = PhysicsLayers.bit(PhysicsLayers.PLAYER)
	collision_mask = PhysicsLayers.mask([
		PhysicsLayers.WORLD, PhysicsLayers.PLAYER, PhysicsLayers.NPC,
		PhysicsLayers.STRUCTURE, PhysicsLayers.DESTRUCTIBLE, PhysicsLayers.VEHICLE,
	])
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	sync_position = global_position
	sync_yaw = rotation.y

	var local: bool = is_local()
	_input.enabled = local
	_camera_rig.set_active(local)
	_interactor.enabled = local
	_name_label.text = "P%d" % owner_peer_id
	_name_label.visible = not local
	set_physics_process(local)
	set_process(not local)
	if not local:
		_motion_sync.synchronized.connect(_on_motion_synchronized)


## Returns the player controlled by [param peer_id], or null.
static func find_by_peer(tree: SceneTree, peer_id: int) -> Player:
	for node: Node in tree.get_nodes_in_group(GROUP):
		var player: Player = node as Player
		if player != null and player.owner_peer_id == peer_id:
			return player
	return null


func is_local() -> bool:
	return owner_peer_id == multiplayer.get_unique_id()


func _physics_process(delta: float) -> void:
	var frame: InputFrame = _input.sample(_camera_rig.yaw, _camera_rig.pitch)
	velocity = PlayerMotor.compute_velocity(velocity, frame, is_on_floor(), delta, movement, _gravity)
	move_and_slide()
	if not frame.move.is_zero_approx() or frame.aim:
		rotation.y = frame.yaw
	sync_position = global_position
	sync_yaw = rotation.y
	sync_pitch = frame.pitch
	sync_time = Net.server_time()


func _process(_delta: float) -> void:
	if _buffer.is_empty():
		return
	var render_time: float = Net.server_time() - Net.INTERPOLATION_DELAY
	global_position = _buffer.sample_position(render_time)
	rotation.y = _buffer.sample_yaw(render_time)


func _on_motion_synchronized() -> void:
	_buffer.push(sync_time, sync_position, sync_yaw)
