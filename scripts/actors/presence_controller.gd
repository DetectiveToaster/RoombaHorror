extends CharacterBody3D

signal player_contact

@export var speed: float = 1.7
@export var turn_interval_min: float = 2.0
@export var turn_interval_max: float = 4.5
@export var room_extent: Vector2 = Vector2(8.5, 8.5)

var direction: Vector3 = Vector3.FORWARD

@onready var direction_timer: Timer = $DirectionTimer


func _ready() -> void:
	add_to_group("presence")
	_pick_new_direction()
	direction_timer.timeout.connect(_on_direction_timer_timeout)
	_schedule_next_turn()


func _physics_process(_delta: float) -> void:
	velocity = direction * speed
	velocity.y = 0.0
	move_and_slide()
	_keep_inside_room()
	_check_player_contact()


func _on_direction_timer_timeout() -> void:
	_pick_new_direction()
	_schedule_next_turn()


func _schedule_next_turn() -> void:
	direction_timer.wait_time = randf_range(turn_interval_min, turn_interval_max)
	direction_timer.start()


func _pick_new_direction() -> void:
	direction = Vector3(
		randf_range(-1.0, 1.0),
		0.0,
		randf_range(-1.0, 1.0)
	).normalized()
	if direction == Vector3.ZERO:
		direction = Vector3.FORWARD


func _keep_inside_room() -> void:
	if absf(global_position.x) > room_extent.x:
		direction.x = -signf(global_position.x)
	if absf(global_position.z) > room_extent.y:
		direction.z = -signf(global_position.z)
	direction = direction.normalized()


func _check_player_contact() -> void:
	for i in range(get_slide_collision_count()):
		var collision: KinematicCollision3D = get_slide_collision(i)
		var collider: Object = collision.get_collider()
		if collider is Node and collider.is_in_group("player"):
			player_contact.emit()
			return
