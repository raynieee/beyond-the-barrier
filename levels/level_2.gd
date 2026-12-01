extends "res://levels/level_handler.gd"

@onready var door_block: Node2D = $DoorBlock

var start_x: float = 0
var waiting_for_move := true
var waiting_for_button := true

func _ready() -> void:
	super()
	if player1:
		start_x = player1.global_position.x

func _start_intro_dialogue() -> void:
	if dialogue_ui:
		show_dialogue_lines([
			"The lectern requires the right amount of potency (those numbers you see above the potions). You must submit two potions to reach what the lectern requires.",
			"If you pick up the wrong potion, you can drop it by pressing on the item slot."
		])

func _process(_delta: float) -> void:
	if waiting_for_move:
		if player1 and player2:
			if player1.global_position.x > start_x + 160 or player2.global_position.x > start_x + 160:
				waiting_for_move = false
				show_dialogue_lines([
					"Sometimes things aren't as they seem. Find a way to get to those potions."
				])
				
	if not waiting_for_move and waiting_for_button:
		if door_block and door_block.get("is_open"):
			waiting_for_button = false
			show_dialogue_lines([
				"One of you, go get a potion there."
			])

func _on_puzzle_solved() -> void:
	if current_state != LevelState.FINISHED:
		current_state = LevelState.FINISHED
		show_dialogue_lines([
			"Good. See you again tomorrow."
		])
