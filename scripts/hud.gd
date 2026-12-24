extends CanvasLayer

@onready var label: Label = $ThoughtLabel
var _tween: Tween


func _ready() -> void:
	add_to_group("hud")
	label.modulate.a = 0.0


func show_thought(text: String) -> void:
	if _tween:
		_tween.kill()          # a new thought interrupts the old one
	label.text = text
	label.visible_ratio = 0.0
	label.modulate.a = 1.0

	_tween = create_tween()
	_tween.tween_property(label, "visible_ratio", 1.0, text.length() * 0.03)  # typewriter
	_tween.tween_interval(2.5)                                               # linger
	_tween.tween_property(label, "modulate:a", 0.0, 0.6)                     # fade out