extends CharacterBody3D

signal restart_requested
signal presence_contact
signal collision_bump

enum CameraMode {
	THIRD_PERSON,
	FIRST_PERSON,
}

@export var default_camera_mode: CameraMode = CameraMode.FIRST_PERSON

@export var move_speed: float = 2.2
@export var turn_speed: float = 1.7
@export var acceleration: float = 3.2
@export var friction: float = 2.2
@export var turn_acceleration: float = 5.0
@export var turn_friction: float = 4.2
@export var min_turn_factor_at_speed: float = 0.52
@export var bump_min_speed: float = 0.75
@export var bump_cooldown: float = 0.22

var _current_speed: float = 0.0
var _current_turn_velocity: float = 0.0
var _camera_mode: CameraMode = CameraMode.FIRST_PERSON
var _bump_timer: float = 0.0

@onready var scan_origin: Node3D = $ScanOrigin
@onready var third_person_camera: Camera3D = $CameraPivot/Camera3D
@onready var first_person_camera: Camera3D = $FirstPersonCamera


func _ready() -> void:
	add_to_group("player")
	set_camera_mode(default_camera_mode)


func _physics_process(delta: float) -> void:
	_bump_timer = maxf(_bump_timer - delta, 0.0)

	var drive_input: float = Input.get_axis("move_back", "move_forward")
	var turn_input: float = Input.get_axis("turn_right", "turn_left")

	var target_speed: float = drive_input * move_speed
	if drive_input != 0.0:
		_current_speed = lerpf(_current_speed, target_speed, acceleration * delta)
	else:
		_current_speed = lerpf(_current_speed, 0.0, friction * delta)

	var speed_ratio: float = clampf(absf(_current_speed) / maxf(move_speed, 0.01), 0.0, 1.0)
	var turn_factor: float = lerpf(1.0, min_turn_factor_at_speed, speed_ratio)
	var target_turn_velocity: float = turn_input * turn_speed * turn_factor

	if turn_input != 0.0:
		_current_turn_velocity = lerpf(_current_turn_velocity, target_turn_velocity, turn_acceleration * delta)
	else:
		_current_turn_velocity = lerpf(_current_turn_velocity, 0.0, turn_friction * delta)

	rotate_y(_current_turn_velocity * delta)

	var forward: Vector3 = -global_transform.basis.z
	var planar_velocity: Vector3 = forward * _current_speed
	velocity.x = planar_velocity.x
	velocity.z = planar_velocity.z
	velocity.y = 0.0

	move_and_slide()
	_check_collisions()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart_requested.emit()
	elif event.is_action_pressed("debug_toggle"):
		toggle_camera_mode()


func toggle_camera_mode() -> void:
	if _camera_mode == CameraMode.THIRD_PERSON:
		set_camera_mode(CameraMode.FIRST_PERSON)
	else:
		set_camera_mode(CameraMode.THIRD_PERSON)


func set_camera_mode(mode: CameraMode) -> void:
	_camera_mode = mode
	var use_first_person: bool = (_camera_mode == CameraMode.FIRST_PERSON)
	first_person_camera.current = use_first_person
	third_person_camera.current = not use_first_person


func set_visibility_distance(distance: float) -> void:
	var far_distance: float = maxf(distance, 1.0)
	third_person_camera.far = far_distance
	first_person_camera.far = far_distance


func get_camera_mode_name() -> String:
	if _camera_mode == CameraMode.FIRST_PERSON:
		return "FIRST PERSON"
	return "THIRD PERSON"


func get_scan_origin() -> Node3D:
	return scan_origin


func get_motion_ratio() -> float:
	return clampf(absf(_current_speed) / maxf(move_speed, 0.01), 0.0, 1.0)


func _check_collisions() -> void:
	for i in range(get_slide_collision_count()):
		var collision: KinematicCollision3D = get_slide_collision(i)
		var collider: Object = collision.get_collider()
		if collider is Node and collider.is_in_group("presence"):
			presence_contact.emit()
			return

		if _bump_timer > 0.0 or absf(_current_speed) < bump_min_speed:
			continue

		if collider is StaticBody3D:
			_bump_timer = bump_cooldown
			collision_bump.emit()
			return
