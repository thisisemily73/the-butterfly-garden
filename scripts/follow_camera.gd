extends Camera3D

@export var target: Node3D
@export var offset := Vector3(4.5, 4.0, 4.5)
@export var look_height := 1.0
@export var smoothing := 4.0          # following Gregory
@export var shot_smoothing := 2.5     # gliding to and from a cutscene shot

var _follow_basis: Basis
var _shot: Node3D = null


func _ready() -> void:
	if target:
		global_position = target.global_position + offset
		look_at(target.global_position + Vector3.UP * look_height)
	_follow_basis = global_basis   # remember the normal angle


func _physics_process(delta: float) -> void:
	if not target:
		return

	if _shot:
		var w := 1.0 - exp(-shot_smoothing * delta)
		global_position = global_position.lerp(_shot.global_position, w)
		global_basis = global_basis.slerp(_shot.global_basis, w)
	else:
		var w := 1.0 - exp(-smoothing * delta)
		global_position = global_position.lerp(target.global_position + offset, w)
		global_basis = global_basis.slerp(_follow_basis, w)


func play_shot(shot: Node3D) -> void:
	_shot = shot


func end_shot() -> void:
	_shot = null