extends CanvasLayer

var popup_scene = preload("res://ui/menus/achievement_popup.tscn")

func _ready() -> void:
	layer = 110

func show_achievement_notification(achievement_name: String, description: String) -> void:
	var popup = popup_scene.instantiate()
	popup.setup(achievement_name, description)
	
	# Position above viewport, centered horizontally
	var viewport_width = get_viewport().get_visible_rect().size.x
	popup.position = Vector2((viewport_width - popup.size.x) / 2.0, -popup.size.y - 10)
	add_child(popup)
	
	# Slide Down Tween
	var target_y = 20.0
	var tween_in = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween_in.tween_property(popup, "position:y", target_y, 0.6)
	
	# Wait 5 seconds
	await get_tree().create_timer(5.0).timeout
	
	# Slide Up and Fade Out Tween
	var tween_out = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween_out.tween_property(popup, "position:y", -popup.size.y - 10.0, 0.5)
	tween_out.tween_property(popup, "modulate:a", 0.0, 0.4)
	
	await tween_out.finished
	popup.queue_free()
