extends Node2D

@onready var player1: Node2D = $Player
@onready var player2: Node2D = $Player2
@onready var lectern: Node2D = $Lectern
@onready var dialogue_ui: CanvasLayer = $DialogueUI

enum LevelState { START, EXPLORING, FOUND_LECTERN, WAITING_FOR_LECTERN, FINISHED }
var current_state: LevelState = LevelState.START

const LECTERN_DETECT_DISTANCE: float = 120.0

# Centralized configurations for all levels mapping to Level 3 template (Levels 3 to 25)
const LEVEL_CONFIGS = {
	3: {
		"operation": 1, # Operator.SUB
		"target": 125.0,
		"potions": [42.0, 9.0, 167.0],
		"intro_dialogue": [
			"Uncle: 'Excellent, kids. Each lectern requires different amounts of potions.",
			"Always search the area and find the lectern first before mixing!'"
		],
		"found_dialogue": [
			"The lectern glows Blue (Subtraction). Combine potions with an absolute difference of 125."
		]
	},
	4: {
		"operation": 2, # Operator.MUL
		"target": 24.0,
		"potions": [3.0, 8.0, 4.0, 6.0],
		"intro_dialogue": [
			"Otto: 'Wait... Great-Uncle is gone! He's disappeared!",
		],
		"found_dialogue": [
			"The lectern glows Yellow (Multiplication). Submit potions that multiply to 24."
		]
	},
	5: {
		"operation": 3, # Operator.DIV
		"target": 5.0,
		"potions": [10.0, 2.0, 15.0, 3.0],
		"intro_dialogue": [
			"Lily: 'Who goes there? A rabbit?'",
			"Rabbit: 'I am your Great-Uncle's familiar. Continue reinforcing the barrier, and I will search for clues to his whereabouts!'"
		],
		"found_dialogue": [
			"The lectern glows Green (Division). Submit two potions that divide to 5."
		]
	},
	# Lvl 6-10: Basic arithmetic (larger numbers)
	6: {
		"operation": 0, # Operator.ADD
		"target": 120.0,
		"potions": [30.0, 50.0, 80.0, 70.0],
		"intro_dialogue": [
			"We've pushed deeper into the Edge Forest.",
			"The rabbit continues searching, but the cracks in the barrier are getting larger."
		],
		"found_dialogue": [
			"The lectern glows Red (Addition). Submit potions that add up to 120."
		]
	},
	7: {
		"operation": 1, # Operator.SUB
		"target": 45.0,
		"potions": [100.0, 55.0, 90.0, 35.0],
		"intro_dialogue": [
			"The forest is growing darker. We must solve these arithmetic equations quickly."
		],
		"found_dialogue": [
			"The lectern glows Blue (Subtraction). The absolute difference must equal 45."
		]
	},
	8: {
		"operation": 2, # Operator.MUL
		"target": 240.0,
		"potions": [12.0, 20.0, 8.0, 15.0],
		"intro_dialogue": [
			"The rabbit is still searching. The formulas are getting more complex."
		],
		"found_dialogue": [
			"The lectern glows Yellow (Multiplication). The product must equal 240."
		]
	},
	9: {
		"operation": 3, # Operator.DIV
		"target": 16.0,
		"potions": [80.0, 5.0, 64.0, 4.0],
		"intro_dialogue": [
			"The cracks are failing faster now. Keep your balance."
		],
		"found_dialogue": [
			"The lectern glows Green (Division). The quotient must equal 16."
		]
	},
	10: {
		"operation": 0, # Operator.ADD
		"target": 350.0,
		"potions": [150.0, 200.0, 120.0, 250.0],
		"intro_dialogue": [
			"Otto: 'This is bad... the cracks are growing massive. Look at the sky!'"
		],
		"found_dialogue": [
			"The final basic arithmetic lectern. Submit potions that add up to 350."
		]
	},
	# Lvl 11-15: Basic ratios, scaling ratios
	11: {
		"operation": 4, # Operator.RATIO
		"ratio": Vector2i(1, 3),
		"potions": [3.0, 2.0, 5.0, 6.0],
		"intro_dialogue": [
			"Rabbit: 'I'm still searching for my master... but look at the forest floor.'",
			"Rabbit: 'It's very curious to find dragon scales all the way out here...'",
			"We must now mix potions in exact ratios."
		],
		"found_dialogue": [
			"The lectern glows Pink (Ratio). Submit two potions in a 1:3 ratio."
		]
	},
	12: {
		"operation": 4, # Operator.RATIO
		"ratio": Vector2i(2, 5),
		"potions": [4.0, 10.0, 3.0, 8.0],
		"intro_dialogue": [
			"Rabbit: 'Still no sign of my master. Keep working on the ratios!'"
		],
		"found_dialogue": [
			"Submit potions in a 2:5 ratio."
		]
	},
	13: {
		"operation": 4, # Operator.RATIO
		"ratio": Vector2i(3, 4),
		"potions": [9.0, 12.0, 6.0, 10.0],
		"intro_dialogue": [
			"Rabbit: 'More dragon scales... the air is warm and smells of ash. We must be close.'"
		],
		"found_dialogue": [
			"Submit potions in a 3:4 ratio."
		]
	},
	14: {
		"operation": 4, # Operator.RATIO
		"ratio": Vector2i(1, 5),
		"potions": [3.0, 15.0, 2.0, 12.0],
		"intro_dialogue": [
			"The ratio equations are scaling higher. Watch your measurements."
		],
		"found_dialogue": [
			"Submit potions in a 1:5 ratio."
		]
	},
	15: {
		"operation": 4, # Operator.RATIO
		"ratio": Vector2i(2, 3),
		"potions": [12.0, 18.0, 8.0, 10.0],
		"intro_dialogue": [
			"Rabbit: 'The scale of these cracks is getting out of hand... my master must be close.'"
		],
		"found_dialogue": [
			"Submit potions in a 2:3 ratio to fix the final crack in this section."
		]
	},
	# Lvl 16-20: Fractions & Mixed Fractions
	16: {
		"operation": 3, # Operator.DIV
		"target": 1.5, # 1 1/2
		"potions": [5.0, 2.0, 3.0, 2.0],
		"intro_dialogue": [
			"The difficulty of the Lectern equations continues to rise.",
			"We must now submit division potions that yield exact fractions."
		],
		"found_dialogue": [
			"The target is 1.5 (representing 1 1/2). Submit division potions to match it."
		]
	},
	17: {
		"operation": 3, # Operator.DIV
		"target": 2.5, # 2 1/2
		"potions": [5.0, 2.0, 6.0, 3.0],
		"intro_dialogue": [
			"Fractions require careful division. Keep your focus."
		],
		"found_dialogue": [
			"The target is 2.5 (representing 2 1/2). Match it using division."
		]
	},
	18: {
		"operation": 3, # Operator.DIV
		"target": 3.25, # 3 1/4
		"potions": [13.0, 4.0, 10.0, 3.0],
		"intro_dialogue": [
			"We are getting very close to the edge of the forest. The air is growing thick."
		],
		"found_dialogue": [
			"The target is 3.25 (representing 3 1/4). Match it using division."
		]
	},
	19: {
		"operation": 3, # Operator.DIV
		"target": 1.25, # 1 1/4
		"potions": [5.0, 4.0, 2.0, 3.0],
		"intro_dialogue": [
			"Keep your balance. The calculations require precise division."
		],
		"found_dialogue": [
			"Match the target of 1.25 (representing 1 1/4)."
		]
	},
	20: {
		"operation": 3, # Operator.DIV
		"target": 4.5, # 4 1/2
		"potions": [9.0, 2.0, 8.0, 2.0],
		"intro_dialogue": [
			"This is the final mixed fraction barrier before the edge of the forest."
		],
		"found_dialogue": [
			"Match the final mixed fraction target of 4.5 (representing 4 1/2)."
		],
		# End of Act IV: the siblings meet the dragon (the Act V card picks up from here)
		"solved_dialogue": [
			"A deep rumble shakes the trees. A massive Dragon steps out from the edge of the forest.",
			"Dragon: 'Ever since that barrier rose, my kind has burned with a scorching bloodlust toward humanity.'",
			"Dragon: 'But it has weakened... and your aura is strangely calming. I see no point in hurting you.'",
			"Otto: 'The cracks in the barrier keep growing. We have to find Great-Uncle soon!'",
			"Lily: 'Maybe the creatures outside the barrier were just misunderstood all along...'"
		]
	},
	# Level 21-25: Percentages
	21: {
		"operation": 3, # Operator.DIV
		"target": 50.0, # 50%
		"potions": [8.0, 10.0, 12.0, 20.0],
		"is_percentage": true,
		"intro_dialogue": [
			"In the dead of night, we will sneak into the Town Square.",
			"But before that... let's deal with this outer lectern first.",
			"We must submit our potions using percentage division!"
		],
		"found_dialogue": [
			"The target is 50%. Submit division potions to match it."
		]
	},
	22: {
		"operation": 3, # Operator.DIV
		"target": 25.0, # 25%
		"potions": [5.0, 20.0, 3.0, 15.0],
		"is_percentage": true,
		"intro_dialogue": [
			"Keep quiet."
		],
		"found_dialogue": [
			"Match the target percentage of 25%."
		]
	},
	23: {
		"operation": 3, # Operator.DIV
		"target": 75.0, # 75%
		"potions": [15.0, 20.0, 10.0, 18.0],
		"is_percentage": true,
		"intro_dialogue": [
			"Only three lecterns remain."
		],
		"found_dialogue": [
			"Match the target percentage of 75%."
		]
	},
	24: {
		"operation": 3, # Operator.DIV
		"target": 10.0, # 10%
		"potions": [4.0, 40.0, 2.0, 15.0],
		"is_percentage": true,
		"intro_dialogue": [
			"The tension is rising. The barrier is getting extremely thin."
		],
		"found_dialogue": [
			"Match the target percentage of 10%."
		]
	},
	25: {
		"operation": 3, # Operator.DIV
		"target": 40.0, # 40%
		"potions": [8.0, 20.0, 6.0, 12.0],
		"is_percentage": true,
		"intro_dialogue": [
			"Otto: 'Great-Uncle was 27 when gunpowder was created in 1044... that was decades ago!'",
			"Otto: 'This shield has stood for so long. This is the final stand, let's finish this!'"
		],
		"found_dialogue": [
			"Match the final target of 40% to complete the prophecy."
		]
	}
}

func _ready() -> void:
	_apply_environmental_color_shift()
	if lectern:
		lectern.defer_level_transition = true
		lectern.puzzle_solved.connect(_on_puzzle_solved)
		lectern.puzzle_failed.connect(_on_puzzle_failed)
		
	if dialogue_ui:
		dialogue_ui.dialogue_finished.connect(_on_dialogue_finished)
		

	
	# Apply dynamic configuration based on active level ID
	var lvl = SaveManager.current_playing_level
	if LEVEL_CONFIGS.has(lvl):
		_configure_level(LEVEL_CONFIGS[lvl])
	else:
		# Fallback to level 3 default intro
		call_deferred("_start_intro_dialogue")

func _configure_level(config: Dictionary) -> void:
	# Configure the Lectern parameters
	if lectern:
		lectern.operation = config["operation"]
		if config.has("target"):
			lectern.required_target = config["target"]
		if config.has("ratio"):
			lectern.required_ratio = config["ratio"]
		if config.get("is_percentage", false):
			lectern.is_percentage = true
		# Re-initialize lectern so it updates labels and PointLight color
		lectern._ready()

	# Configure the potions dynamically on the map
	var potions = []
	for child in get_children():
		if child.name.begins_with("PickupTest"):
			potions.append(child)
			
	# Sort potions naturally (PickupTest1, PickupTest2, etc.)
	potions.sort_custom(func(a, b): return a.name.naturalnocasecmp_to(b.name) < 0)
	
	var val_arr = config["potions"]
	for i in range(potions.size()):
		if i < val_arr.size():
			potions[i].item_value = val_arr[i]
			potions[i].visible = true
			var label_node = potions[i].get_node_or_null("Label")
			if label_node:
				label_node.text = str(val_arr[i])
			# Make sure it's active and interactable
			if potions[i].has_node("Interactable"):
				potions[i].get_node("Interactable").is_interactable = true
		else:
			# Hide and disable any extra potions we don't need for this puzzle
			potions[i].visible = false
			potions[i].position = Vector2(-5000, -5000)
			if potions[i].has_node("Interactable"):
				potions[i].get_node("Interactable").is_interactable = false

	# Show intro dialogue
	if dialogue_ui and config.has("intro_dialogue"):
		call_deferred("show_dialogue_lines", config["intro_dialogue"])

func show_dialogue_lines(lines: Array) -> void:
	if dialogue_ui:
		var p1 = SaveManager.current_save_data.get("player_1_name", "Otto")
		var p2 = SaveManager.current_save_data.get("player_2_name", "Lily")
		var formatted_lines = []
		for line in lines:
			var formatted = str(line).replace("Otto", p1).replace("Lily", p2)
			formatted_lines.append(formatted)
		dialogue_ui.show_dialogue(formatted_lines)

func _start_intro_dialogue() -> void:
	var lvl = SaveManager.current_playing_level
	if LEVEL_CONFIGS.has(lvl) and LEVEL_CONFIGS[lvl].has("intro_dialogue"):
		show_dialogue_lines(LEVEL_CONFIGS[lvl]["intro_dialogue"])
	else:
		show_dialogue_lines(LEVEL_CONFIGS[3]["intro_dialogue"])

func _process(_delta: float) -> void:
	if not dialogue_ui: return
	
	if current_state == LevelState.START and not dialogue_ui.is_active():
		current_state = LevelState.EXPLORING
		
	if current_state == LevelState.EXPLORING and not dialogue_ui.is_active():
		if _player_near_lectern():
			current_state = LevelState.FOUND_LECTERN
			var lvl = SaveManager.current_playing_level
			if LEVEL_CONFIGS.has(lvl) and LEVEL_CONFIGS[lvl].has("found_dialogue"):
				show_dialogue_lines(LEVEL_CONFIGS[lvl]["found_dialogue"])
			else:
				show_dialogue_lines(LEVEL_CONFIGS[3]["found_dialogue"])
	
	if current_state == LevelState.FOUND_LECTERN and not dialogue_ui.is_active():
		current_state = LevelState.WAITING_FOR_LECTERN

func _player_near_lectern() -> bool:
	if not lectern: return false
	var lectern_pos = lectern.global_position
	if player1 and player1.global_position.distance_to(lectern_pos) < LECTERN_DETECT_DISTANCE:
		return true
	if player2 and player2.global_position.distance_to(lectern_pos) < LECTERN_DETECT_DISTANCE:
		return true
	return false

func _on_puzzle_solved() -> void:
	if current_state != LevelState.FINISHED:
		current_state = LevelState.FINISHED
		var config: Dictionary = LEVEL_CONFIGS.get(SaveManager.current_playing_level, {})
		show_dialogue_lines(config.get("solved_dialogue", ["Good. We are done here."]))

func _on_dialogue_finished() -> void:
	if current_state == LevelState.FINISHED:
		SaveManager.complete_level(SaveManager.current_playing_level)
		if SaveManager.current_playing_level < 25:
			SaveManager.current_playing_level += 1
			SceneTransition.transition_to_next_day(SaveManager.current_playing_level)
		else:
			get_tree().change_scene_to_file("res://ui/menus/level_selection.tscn")

func _apply_environmental_color_shift() -> void:
	var lvl = SaveManager.current_playing_level
	var tint_color: Color = Color(1.0, 1.0, 1.0) # Default
	
	if lvl >= 6 and lvl <= 15:
		tint_color = Color(0.5, 0.4, 0.7) # Deep Woods (Dark Blue/Purple)
	elif lvl >= 16 and lvl <= 20:
		tint_color = Color(0.8, 0.5, 0.4) # Dragon Domain (Warm Orange/Red)
	elif lvl >= 21 and lvl <= 25:
		tint_color = Color(0.4, 0.6, 0.8) # Town Square (Mystical Indigo)
		
	var modulate_node = CanvasModulate.new()
	modulate_node.color = tint_color
	add_child(modulate_node)

func _on_puzzle_failed() -> void:
	if dialogue_ui:
		show_dialogue_lines(["Hm.. that's not right..."])
	
	# Wait a bit for the player to read before transitioning
	await get_tree().create_timer(1.2).timeout
	SceneTransition.reload_current_scene_with_fade()
