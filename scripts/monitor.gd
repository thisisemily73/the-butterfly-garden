extends CSGBox3D

signal static_finished

@onready var screen: MeshInstance3D = $Screen
var _mat: StandardMaterial3D
var _static_on := false


func _ready() -> void:
	_mat = screen.get_active_material(0) as StandardMaterial3D
	_mat.emission_energy_multiplier = 0.0   # starts dark


func _process(_delta: float) -> void:
	if _static_on:
		# Jump the noise around every frame, which looks like static
		_mat.uv1_offset = Vector3(randf(), randf(), 0.0)


func power_on() -> void:
	var tween := create_tween()
	tween.tween_interval(1.5)   # a beat of silence after the bench is clean

	# A few stuttering flickers
	for i in 4:
		tween.tween_property(_mat, "emission_energy_multiplier", randf_range(0.6, 1.5), 0.05)
		tween.tween_property(_mat, "emission_energy_multiplier", 0.0, randf_range(0.05, 0.15))

	# Then steady static
	tween.tween_callback(_start_static)
	tween.tween_property(_mat, "emission_energy_multiplier", 1.2, 0.2)
	tween.tween_callback(_say_hello)
	tween.tween_interval(3.0)
	tween.tween_callback(_finish_static)


func _start_static() -> void:
	_static_on = true


func _say_hello() -> void:
	get_tree().call_group("hud", "show_thought", "...Hello?")


func _finish_static() -> void:
	static_finished.emit()
	