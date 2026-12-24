extends CSGBox3D

signal sequence_finished

@export var shot: Node3D
@export var feed_viewport: SubViewport
@export var feed: Node3D
@export var airlock: Node3D
@export var static_brightness := 0.6
@export var feed_brightness := 0.9

@onready var screen: MeshInstance3D = $Screen
var _mat: StandardMaterial3D
var _static_texture: Texture2D
var _static_on := false


func _ready() -> void:
	_mat = screen.get_active_material(0) as StandardMaterial3D
	_static_texture = _mat.emission_texture
	_mat.emission_energy_multiplier = 0.0


func _process(_delta: float) -> void:
	if _static_on:
		_mat.uv1_offset = Vector3(randf(), randf(), 0.0)


func power_on() -> void:
	_begin_cutscene()
	await _wait(1.5)

	await _flicker()
	_show_static()
	_say("...Hello?")
	await _wait(2.0)

	_show_feed()
	await feed.play()          # Samantha pleads; the vines take her
	_show_static()
	await _wait(2.0)

	_say("I need to save her...")
	await _wait(2.5)

	if airlock:
		await airlock.unseal()

	_end_cutscene()
	sequence_finished.emit()


# --- Screen states ---

func _flicker() -> void:
	_mat.emission_texture = _static_texture
	for i in 4:
		_mat.emission_energy_multiplier = randf_range(0.6, 1.5)
		await _wait(0.05)
		_mat.emission_energy_multiplier = 0.0
		await _wait(randf_range(0.05, 0.15))


func _show_static() -> void:
	_mat.emission_texture = _static_texture
	_static_on = true
	_mat.emission_energy_multiplier = static_brightness


func _show_feed() -> void:
	_static_on = false
	_mat.uv1_offset = Vector3.ZERO
	_mat.emission_texture = feed_viewport.get_texture()
	_mat.emission_energy_multiplier = feed_brightness


# --- Helpers ---

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _say(text: String) -> void:
	get_tree().call_group("hud", "show_thought", text)


func _begin_cutscene() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.can_move = false
		player.face_point(global_position)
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
