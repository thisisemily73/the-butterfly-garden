extends Node3D

signal all_cleared

var _remaining := 0


func _ready() -> void:
	for child in get_children():
		if child.has_signal("cleared"):
			_remaining += 1
			child.cleared.connect(_on_item_cleared)


func _on_item_cleared() -> void:
	_remaining -= 1
	if _remaining == 0:
		get_tree().call_group("hud", "show_thought", "There. That's better.")
		all_cleared.emit()