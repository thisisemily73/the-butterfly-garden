extends CSGBox3D

signal static_finished

@export var shot: Node3D          # drag MonitorShot in here
@export var static_brightness := 0.6

@onready var screen: MeshInstance3D = $Screen
var _mat: StandardMaterial3D
var _static_on := false


func _ready() -> void:
	_mat = screen.get_active_material(0) as StandardMaterial3D
	_mat.emission_energy_multiplier = 0.0


func _process(_delta: float) -> void:
	if _static_on:
		_mat.uv1_offset = Vector3(randf(), randf(), 0.0)


func power_on() -> void:
	_begin_cutscene()

	var tween := create_tween()
	tween.tween_interval(1.5)   # time for the camera to arrive

	for i in 4:
		tween.tween_property(_mat, "emission_energy_multiplier", randf_range(0.6, 1.5), 0.05)
		tween.tween_property(_mat, "emission_energy_multiplier", 0.0, randf_range(0.05, 0.15))

	tween.tween_callback(_start_static)
	tween.tween_property(_mat, "emission_energy_multiplier", static_brightness, 0.2)
	tween.tween_callback(_say_hello)
	tween.tween_interval(3.0)
	tween.tween_callback(_finish_static)


func _begin_cutscene() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.can_move = false
	var cam := get_viewport().get_camera_3d()
	if cam and cam.has_method("play_shot") and shot:
		cam.play_shot(shot)


func _end_cutscene() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.can_move = true
	var cam := get_viewport().get_camera_3d()
	if cam and cam.has_method("end_shot"):
		cam.end_shot()


func _start_static() -> void:
	_static_on = true


func _say_hello() -> void:
	get_tree().call_group("hud", "show_thought", "...Hello?")


func _finish_static() -> void:
	_end_cutscene()
	static_finished.emit()