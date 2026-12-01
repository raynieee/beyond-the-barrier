extends CanvasLayer

signal dialogue_finished

@onready var color_rect: ColorRect = $ColorRect
@onready var label: RichTextLabel = $Panel/VBoxContainer/RichTextLabel
@onready var _timer: Timer = $Timer

var dialogue_queue: Array[String] = []
var is_typing := false
var last_touch_time := 0.0

func _ready() -> void:
	# Removed background gui_input connection to prevent double-firing inputs with _input()
	_timer.timeout.connect(_on_timer_timeout)
	hide()
	
func is_active() -> bool:
	return visible

func show_dialogue(lines: Array) -> void:
	dialogue_queue.clear()
	for line in lines:
		dialogue_queue.append(str(line))
		
	show()
	_show_next_line()

func _show_next_line() -> void:
	if dialogue_queue.is_empty():
		hide()
		dialogue_finished.emit()
		return

	var current_text = dialogue_queue.pop_front()
	label.text = "[center]" + current_text + "[/center]"
	label.visible_characters = 0
	is_typing = true
	_timer.start(0.04)

func _on_timer_timeout() -> void:
	label.visible_characters += 1
	if label.visible_ratio >= 1.0 or label.visible_characters >= label.get_parsed_text().length():
		is_typing = false
		_timer.stop()

func _handle_input() -> void:
	if not visible:
		return
		
	if is_typing:
		# If typing, complete the current line first
		is_typing = false
		_timer.stop()
		label.visible_characters = -1
	else:
		# If already complete, go to the next line
		_show_next_line()

func _input(event: InputEvent) -> void:
	if not visible:
		return
		
	var now = Time.get_ticks_msec()
	
	if event is InputEventScreenTouch and event.pressed:
		last_touch_time = now
		get_viewport().set_input_as_handled()
		_handle_input()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if now - last_touch_time < 100:
			return
		get_viewport().set_input_as_handled()
		_handle_input()
