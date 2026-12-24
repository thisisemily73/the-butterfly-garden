extends Camera3D

@export var target: Node3D                       # drag Gregory in here
@export var offset := Vector3(0.0, 4.0, 5.5)     # up and behind him
@export var look_height := 1.0                   # aim at his chest, not his feet
@export var smoothing := 4.0                     # higher = snappier, lower = floatier


func _ready() -> void:
	if target:
		global_position = target.global_position + offset
		# Set the angle once. The camera slides but never turns,
		# so the view keeps its flat, illustrated feel.
		look_at(target.global_position + Vector3.UP * look_height)


func _physics_process(delta: float) -> void:
	if not target:
		return
	var desired := target.global_position + offset
	global_position = global_position.lerp(desired, 1.0 - exp(-smoothing * delta))