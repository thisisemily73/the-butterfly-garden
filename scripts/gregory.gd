extends CharacterBody3D

@export var walk_speed := 2.5      # slow, quiet walk to fit the mood
@export var acceleration := 12.0   # how quickly he starts and stops
@export var turn_speed := 10.0     # how quickly he turns to face his direction

var can_move := true
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	add_to_group("player")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if not can_move:
		input_dir = Vector2.ZERO

	var direction := Vector3.ZERO
	var cam := get_viewport().get_camera_3d()
	if cam:
		var forward := -cam.global_basis.z
		forward.y = 0
		forward = forward.normalized()
		var right := cam.global_basis.x
		right.y = 0
		right = right.normalized()
		direction = right * input_dir.x - forward * input_dir.y

	if direction.length() > 0.01:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, turn_speed * delta)

	var target_velocity := direction * walk_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	move_and_slide()


func face_point(point: Vector3) -> void:
	var dir := point - global_position
	var target_yaw := atan2(-dir.x, -dir.z)
	var end_yaw := rotation.y + wrapf(target_yaw - rotation.y, -PI, PI)
	var tween := create_tween()
	tween.tween_method(_set_yaw, rotation.y, end_yaw, 0.5) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _set_yaw(angle: float) -> void:
	rotation.y = angle