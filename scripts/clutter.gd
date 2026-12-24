extends StaticBody3D

signal cleared

@export var interact_range := 2.0
@export_multiline var thought := "Spilled soil."

@onready var mesh: MeshInstance3D = $Mesh
@onready var shape: CollisionShape3D = $CollisionShape3D

var _highlight := StandardMaterial3D.new()


func _ready() -> void:
	# A soft amber glow drawn over the object on hover
	_highlight.albedo_color = Color(1.0, 0.8, 0.45, 0.3)
	_highlight.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	mouse_entered.connect(func(): mesh.material_overlay = _highlight)
	mouse_exited.connect(func(): mesh.material_overlay = null)
	input_event.connect(_on_input_event)


func _on_input_event(_camera, event, _pos, _normal, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var player := get_tree().get_first_node_in_group("player") as Node3D
		if player:
			var flat_distance := Vector2(player.global_position.x, player.global_position.z) \
				.distance_to(Vector2(global_position.x, global_position.z))
			if flat_distance > interact_range:
				get_tree().call_group("hud", "show_thought", "I need to get closer.")
				return
		_clear()


func _clear() -> void:
	get_tree().call_group("hud", "show_thought", thought)
	shape.set_deferred("disabled", true)
	mesh.material_overlay = null
	cleared.emit()

	# Shrink away, then remove
	var tween := create_tween()
	tween.tween_property(mesh, "scale", Vector3.ONE * 0.01, 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)