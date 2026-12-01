extends "res://levels/level_handler.gd"

var waiting_for_potions := true

func _ready() -> void:
	super()

func _start_intro_dialogue() -> void:
	if dialogue_ui:
		show_dialogue_lines([
			"Well since you're here, might as well help me with making the barrier stronger.",
			"See those potions on the floor? Pick them up."
		])

func _process(_delta: float) -> void:
	if waiting_for_potions:
		if _both_players_have_potions():
			waiting_for_potions = false
			show_dialogue_lines([
				"Great. Bring them to the lectern. It's that stand over there with a book on top."
			])

func _both_players_have_potions() -> bool:
	if not player1 or not player2:
		return false
	return (player1.get("held_item") != null) and (player2.get("held_item") != null)

func _on_puzzle_solved() -> void:
	if current_state != LevelState.FINISHED:
		current_state = LevelState.FINISHED
		show_dialogue_lines([
			"Great. Same time tomorrow."
		])
