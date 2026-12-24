extends CSGBox3D


func unseal() -> void:
	var start := position
	var tween := create_tween()

	# A mechanical shudder
	for i in 3:
		tween.tween_property(self, "position:x", start.x + 0.03, 0.04)
		tween.tween_property(self, "position:x", start.x - 0.03, 0.04)
	tween.tween_property(self, "position:x", start.x, 0.04)
	tween.tween_interval(0.5)

	# Then it slides open
	tween.tween_property(self, "position:x", start.x - 2.1, 2.0) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	use_collision = false