extends Marker2D

@onready var label = $Label

func _ready():
	pass

func start_text(value: float, is_critical: bool = false):
	label.text = str(int(value))
	
	var random_offset = Vector2(randf_range(-20, 20), randf_range(-20, 20))
	position += random_offset
	
	var scale_target = Vector2(1.0, 1.0)
	if is_critical:
		label.modulate = Color(1, 0.2, 0.2)
		scale = Vector2(1.5, 1.5)
		scale_target = Vector2(2.0, 2.0)
	else:
		label.modulate = Color(1, 1, 1)
		scale = Vector2(0.8, 0.8)
	
	# --- ANIMASI TWEEN ---
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 50, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", scale_target, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.5).set_delay(0.3)
	
	await tween.finished
	queue_free()
