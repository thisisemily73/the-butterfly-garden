extends Node3D

@onready var samantha: Node3D = $Samantha
@onready var vines: Node3D = $Samantha/Vines
@onready var lunge: Node3D = $Lunge


func _ready() -> void:
	vines.scale = Vector3(1.0, 0.01, 1.0)   # vines start hidden in the ground
	lunge.visible = false


func play() -> void:
	# She steps toward the camera, pleading
	var approach := create_tween()
	approach.tween_property(samantha, "position:z", -2.2, 1.2).set_trans(Tween.TRANS_SINE)
	await approach.finished

	# A desperate sway
	var sway := create_tween().set_loops(3)
	sway.tween_property(samantha, "rotation_degrees:z", 4.0, 0.3)
	sway.tween_property(samantha, "rotation_degrees:z", -4.0, 0.3)
	await sway.finished

	# The vines rise around her
	var grow := create_tween()
	grow.tween_property(vines, "scale:y", 1.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await grow.finished
	await get_tree().create_timer(0.3).timeout

	# She's dragged back into the fog
	var pull := create_tween()
	pull.tween_property(samantha, "position:z", -16.0, 0.9).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	await pull.finished

	# Something lunges at the camera
	lunge.visible = true
	var hit := create_tween()
	hit.tween_property(lunge, "position", Vector3(0.0, 1.5, -0.6), 0.3).set_ease(Tween.EASE_IN)
	await hit.finished