extends CanvasLayer

@onready var left: TouchScreenButton = $Control/Left
@onready var right: TouchScreenButton = $Control/Right
@onready var jump: TouchScreenButton = $Control/Jump
@onready var interact: TouchScreenButton = $Control/Interact

@onready var left_dir: TouchScreenButton = $Control/LeftDirectional
@onready var right_dir: TouchScreenButton = $Control/RightDirectional

@export var action_left := "p1_left"
@export var action_right := "p1_right"
@export var action_jump := "p1_jump"
@export var action_interact := "p1_interact"

# Track touch states so they only update on events, allowing keyboard inputs to work on PC
var is_left_pressed := false
var is_right_pressed := false
var is_jump_pressed := false
var is_interact_pressed := false
var is_left_dir_pressed := false
var is_right_dir_pressed := false

func _ready() -> void:
	left.passby_press = true
	right.passby_press = true
	jump.passby_press = true
	interact.passby_press = true
	
	if left_dir:
		left_dir.passby_press = true
	if right_dir:
		right_dir.passby_press = true

func _update_input_states() -> void:
	# Resolve LEFT
	if is_left_pressed or is_left_dir_pressed:
		Input.action_press(action_left)
	else:
		Input.action_release(action_left)
		
	# Resolve RIGHT
	if is_right_pressed or is_right_dir_pressed:
		Input.action_press(action_right)
	else:
		Input.action_release(action_right)
		
	# Resolve JUMP
	if is_jump_pressed or is_left_dir_pressed or is_right_dir_pressed:
		Input.action_press(action_jump)
	else:
		Input.action_release(action_jump)
		
	# Resolve INTERACT
	if is_interact_pressed:
		Input.action_press(action_interact)
	else:
		Input.action_release(action_interact)

func _on_left_pressed() -> void:
	left.modulate.a = 0.5
	is_left_pressed = true
	_update_input_states()

func _on_left_released() -> void:
	left.modulate.a = 1.0
	is_left_pressed = false
	_update_input_states()

func _on_right_pressed() -> void:
	right.modulate.a = 0.5
	is_right_pressed = true
	_update_input_states()

func _on_right_released() -> void:
	right.modulate.a = 1.0
	is_right_pressed = false
	_update_input_states()

func _on_jump_pressed() -> void:
	jump.modulate.a = 0.5
	is_jump_pressed = true
	_update_input_states()

func _on_jump_released() -> void:
	jump.modulate.a = 1.0
	is_jump_pressed = false
	_update_input_states()
	
func _on_interact_pressed() -> void:
	interact.modulate.a = 0.5
	is_interact_pressed = true
	_update_input_states()

func _on_interact_released() -> void:
	interact.modulate.a = 1.0
	is_interact_pressed = false
	_update_input_states()

func _on_left_directional_pressed() -> void:
	if left_dir:
		left_dir.modulate.a = 0.5
	is_left_dir_pressed = true
	_update_input_states()

func _on_left_directional_released() -> void:
	if left_dir:
		left_dir.modulate.a = 1.0
	is_left_dir_pressed = false
	_update_input_states()

func _on_right_directional_pressed() -> void:
	if right_dir:
		right_dir.modulate.a = 0.5
	is_right_dir_pressed = true
	_update_input_states()

func _on_right_directional_released() -> void:
	if right_dir:
		right_dir.modulate.a = 1.0
	is_right_dir_pressed = false
	_update_input_states()
