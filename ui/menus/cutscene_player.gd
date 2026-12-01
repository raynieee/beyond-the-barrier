extends Control

@onready var label = $VBoxContainer/TextLabel
@onready var texture_rect = $VBoxContainer/TextureRect
@onready var next_prompt = $NextPrompt

var slides: Array = []
var current_slide_index: int = 0
var next_level_id: int = 1
var last_touch_time := 0.0

func setup(p_slides: Array, p_next_level: int) -> void:
	slides = p_slides
	next_level_id = p_next_level
	
	current_slide_index = 0
	if slides.size() > 0:
		show_slide(0)
	else:
		_finish()

func _ready() -> void:
	label.text = ""

func _input(event: InputEvent) -> void:
	var now = Time.get_ticks_msec()
	
	if event is InputEventScreenTouch and event.is_pressed():
		last_touch_time = now
		_on_next_pressed()
	elif event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		if now - last_touch_time < 100:
			return
		_on_next_pressed()
	elif event is InputEventKey and event.is_pressed() and event.keycode == KEY_SPACE:
		_on_next_pressed()

func _on_next_pressed() -> void:
	# Ignore inputs if slides are not initialized yet
	if slides.size() == 0:
		return
		
	current_slide_index += 1
	if current_slide_index < slides.size():
		show_slide(current_slide_index)
	else:
		_finish()

func show_slide(idx: int) -> void:
	var tween = create_tween()
	tween.tween_property(label, "modulate:a", 0.0, 0.2)
	await tween.finished
	
	label.text = slides[idx]
	
	var tween2 = create_tween()
	tween2.tween_property(label, "modulate:a", 1.0, 0.4)

func _finish() -> void:
	# Use the day's own level design when it exists, otherwise its act's shared layout
	var target_level = next_level_id
	if ResourceLoader.exists("res://levels/level_" + str(next_level_id) + ".tscn"):
		pass
	elif next_level_id >= 21:
		target_level = 21
	elif next_level_id >= 16:
		target_level = 16
	elif next_level_id >= 11:
		target_level = 11
	elif next_level_id >= 6:
		target_level = 6
	elif next_level_id >= 3:
		target_level = 3
	get_tree().change_scene_to_file("res://levels/level_" + str(target_level) + ".tscn")
