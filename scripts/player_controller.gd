extends CharacterBody3D
## Third-person player controller for Sankranthi Utsav.
## Supports WASD movement, Shift to run, Space to jump, and mouse-look camera.

@export_group("Movement")
@export var walk_speed: float = 5.0
@export var run_speed: float = 9.0
@export var acceleration: float = 12.0
@export var deceleration: float = 14.0
@export var jump_velocity: float = 6.2
@export var turn_speed: float = 10.0
@export var coyote_time: float = 0.12

@export_group("Camera")
@export var mouse_sensitivity: float = 0.0028
@export var min_pitch_deg: float = -55.0
@export var max_pitch_deg: float = 18.0
@export var camera_follow_speed: float = 14.0
@export var camera_height_offset: float = 1.55

@onready var model: Node3D = $Model
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var left_arm: Node3D = $Model/LeftArmPivot
@onready var right_arm: Node3D = $Model/RightArmPivot
@onready var left_leg: Node3D = $Model/LeftLegPivot
@onready var right_leg: Node3D = $Model/RightLegPivot

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity") as float
var _cam_yaw: float = 0.0
var _cam_pitch: float = deg_to_rad(-16.0)
var _coyote_timer: float = 0.0
var _walk_cycle: float = 0.0


func _ready() -> void:
	# Detach camera pivot transform so we can smoothly follow the player.
	camera_pivot.top_level = true
	camera_pivot.global_position = global_position + Vector3(0.0, camera_height_offset, 0.0)
	_cam_yaw = rotation.y
	_update_camera_rotation()

	# Prevent the spring arm from colliding with the player's own capsule.
	spring_arm.add_excluded_object(get_rid())

	# Capture the mouse for third-person camera look on start.
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent) -> void:
	# Toggle mouse lock with Escape so beginners can easily exit or use the editor.
	if event.is_action_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		return

	# Clicking inside the game window recaptures the mouse.
	if event is InputEventMouseButton and event.pressed and Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		return

	# Rotate camera using relative mouse movement while captured.
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		_cam_yaw -= event.relative.x * mouse_sensitivity
		_cam_pitch -= event.relative.y * mouse_sensitivity
		_cam_pitch = clamp(_cam_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		_update_camera_rotation()


func _physics_process(delta: float) -> void:
	# Track grounded state with a short coyote-time window for forgiving jumps.
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer = max(_coyote_timer - delta, 0.0)
		velocity.y -= gravity * delta

	# Jump with Space.
	if Input.is_action_just_pressed("jump") and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_coyote_timer = 0.0

	# Read WASD directional input relative to camera yaw.
	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var cam_basis: Basis = Basis(Vector3.UP, _cam_yaw)
	var direction: Vector3 = (cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()

	var is_running: bool = Input.is_action_pressed("run")
	var target_speed: float = run_speed if is_running else walk_speed
	var target_vel: Vector3 = direction * target_speed

	# Smoothly accelerate or decelerate horizontal velocity.
	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	var accel_rate: float = acceleration if direction.length() > 0.01 else deceleration
	horiz_vel = horiz_vel.lerp(target_vel, clamp(accel_rate * delta, 0.0, 1.0))
	velocity.x = horiz_vel.x
	velocity.z = horiz_vel.z

	# Rotate the character mesh to face the movement direction smoothly.
	if direction.length() > 0.05:
		var target_angle: float = atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_angle, clamp(turn_speed * delta, 0.0, 1.0))

	move_and_slide()

	# Smoothly animate limbs based on horizontal speed.
	_update_limb_animation(horiz_vel.length(), is_running, delta)

	# Keep the player safely inside the village ground if they ever jump off the edge.
	if global_position.y < -10.0:
		global_position = Vector3(0.0, 1.0, 9.5)
		velocity = Vector3.ZERO


func _process(delta: float) -> void:
	# Smooth camera follow so movement feels fluid.
	var target_pos: Vector3 = global_position + Vector3(0.0, camera_height_offset, 0.0)
	camera_pivot.global_position = camera_pivot.global_position.lerp(
		target_pos,
		clamp(camera_follow_speed * delta, 0.0, 1.0)
	)


func _update_camera_rotation() -> void:
	camera_pivot.rotation = Vector3(_cam_pitch, _cam_yaw, 0.0)


func _update_limb_animation(horiz_speed: float, is_running: bool, delta: float) -> void:
	if not is_on_floor():
		# Slight mid-air jump pose.
		left_arm.rotation.x = lerp(left_arm.rotation.x, -0.45, 10.0 * delta)
		right_arm.rotation.x = lerp(right_arm.rotation.x, 0.35, 10.0 * delta)
		left_leg.rotation.x = lerp(left_leg.rotation.x, 0.35, 10.0 * delta)
		right_leg.rotation.x = lerp(right_leg.rotation.x, -0.25, 10.0 * delta)
		return

	if horiz_speed > 0.25:
		var cycle_speed: float = 13.0 if is_running else 8.5
		var swing_amount: float = 0.65 if is_running else 0.42
		_walk_cycle += delta * cycle_speed
		var swing: float = sin(_walk_cycle) * swing_amount
		left_arm.rotation.x = swing
		right_arm.rotation.x = -swing
		left_leg.rotation.x = -swing
		right_leg.rotation.x = swing
	else:
		# Smoothly return limbs to idle pose.
		left_arm.rotation.x = lerp(left_arm.rotation.x, 0.0, 10.0 * delta)
		right_arm.rotation.x = lerp(right_arm.rotation.x, 0.0, 10.0 * delta)
		left_leg.rotation.x = lerp(left_leg.rotation.x, 0.0, 10.0 * delta)
		right_leg.rotation.x = lerp(right_leg.rotation.x, 0.0, 10.0 * delta)
