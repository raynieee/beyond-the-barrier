extends CanvasLayer

var color_rect: ColorRect
var day_word_label: Label
var day_number_label: Label
var english_towne_font = load("res://assets/fonts/EnglishTowne.ttf")
var nickburg_font = load("res://assets/fonts/Nickburg.otf")

const CUTSCENES = {
	1: [
		"Prologue: The Royals of Mischief",
		"In the royal castle of a vast kingdom, Prince Otto and Princess Lily are known as the 'royals who aren't royals at all'.",
		"After accidentally causing a gunpowder explosion in the kitchen...",
		"They are exiled by their father to the Edge Forest to live with their Great-Uncle."
	],
	6: [
		"Act II: Deception in the Woods",
		"Otto and Lily push deeper into the forest, realizing that the cracks in the barrier seem larger than before.",
		"The rabbit familiar continues to search for clues about their Great-Uncle's disappearance.",
		"They must now solve more complex arithmetic puzzles to keep the creatures at bay."
	],
	11: [
		"Act III: Scaling Ratios",
		"The rabbit familiar continues to search for their great-uncle.",
		"But it finds something curious deep inside these woods...",
		"Dragon scales are scattered on the forest floor, signaling that something is close."
	],
	16: [
		"Act IV: Fraction Calibration",
		"The cracks in the barrier have reached critical structural instability.",
		"Simple sums and ratios are no longer enough to seal them.",
		"Otto and Lily must now calibrate the lecterns using precise division and mixed fractions."
	],
	21: [
		"Act V: The Dragon's Revelation",
		"At the edge of the forest, Otto and Lily come face-to-face with a massive Dragon.",
		"The Dragon speaks: 'The barrier has cursed our kind with a scorching bloodlust toward humanity. But its weakness and your calm aura have quieted our rage.'",
		"Otto: 'The cracks are still growing. We must find our Great-Uncle soon!'",
		"Lily: 'Maybe the creatures outside the barrier were just misunderstood all along...'",
		"Rabbit: 'Wait... I remember the prophecy my master spoke: \"When the blood of the 7th prince meets the scale, the shield shall become the veil.\" It all adds up!'",
		"Rabbit: 'The remaining lecterns are located in the Town Square, and citizens have reported sightings of my master there. Let us go!'"
	],
	26: [
		"Epilogue: The Shattered Veil",
		"In the dead of night, they sneak into the Town Square to submit the final potions.",
		"With the final percentages submitted, the barrier is at its weakest, but no monster nor dragon tries to break through.",
		"Instead, the shield completely shatters into a glittering, peaceful veil.",
		"The prophecy is complete: the curse of bloodlust is lifted, and peace returns to the land. The end."
	]
}

func _ready() -> void:
	layer = 100
	
	color_rect = ColorRect.new()
	color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	color_rect.color = Color.BLACK
	color_rect.modulate.a = 0.0
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(color_rect)
	
	var hbox = HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_CENTER)
	hbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 15)
	color_rect.add_child(hbox)
	
	day_word_label = Label.new()
	day_word_label.text = "DAY"
	day_word_label.add_theme_font_size_override("font_size", 64)
	day_word_label.add_theme_font_override("font", nickburg_font)
	hbox.add_child(day_word_label)
	
	day_number_label = Label.new()
	day_number_label.text = "1"
	day_number_label.add_theme_font_size_override("font_size", 108)
	day_number_label.add_theme_font_override("font", english_towne_font)
	hbox.add_child(day_number_label)

func transition_to_next_day(day_number: int) -> void:
	if day_number <= 25:
		day_number_label.text = str(day_number)
	else:
		day_number_label.text = ""
	
	# Fade to black
	var tween = create_tween()
	tween.tween_property(color_rect, "modulate:a", 1.0, 0.5)
	await tween.finished
	
	if CUTSCENES.has(day_number):
		# Load cutscene instead of the level
		get_tree().change_scene_to_file("res://ui/menus/cutscene_player.tscn")
		
		# Wait for scene to fully load and set as current_scene
		while get_tree().current_scene == null or get_tree().current_scene.scene_file_path != "res://ui/menus/cutscene_player.tscn":
			await get_tree().process_frame
			
		var current_scene = get_tree().current_scene
		if current_scene and current_scene.has_method("setup"):
			var p1 = SaveManager.current_save_data.get("player_1_name", "Otto")
			var p2 = SaveManager.current_save_data.get("player_2_name", "Lily")
			var formatted_slides = []
			for slide in CUTSCENES[day_number]:
				var formatted = slide.replace("Otto", p1).replace("Lily", p2)
				formatted_slides.append(formatted)
			current_scene.setup(formatted_slides, day_number)
			
		# Fade back
		var tween2 = create_tween()
		tween2.tween_property(color_rect, "modulate:a", 0.0, 0.5)
	else:
		if day_number <= 25:
			# Use the day's own level design when it exists, otherwise its act's shared layout
			var target_level = day_number
			if ResourceLoader.exists("res://levels/level_" + str(day_number) + ".tscn"):
				pass
			elif day_number >= 21:
				target_level = 21
			elif day_number >= 16:
				target_level = 16
			elif day_number >= 11:
				target_level = 11
			elif day_number >= 6:
				target_level = 6
			elif day_number >= 3:
				target_level = 3
			get_tree().change_scene_to_file("res://levels/level_" + str(target_level) + ".tscn")
			
			# Wait a bit
			await get_tree().create_timer(1.0).timeout
			
			# Fade back
			var tween2 = create_tween()
			tween2.tween_property(color_rect, "modulate:a", 0.0, 0.5)
		else:
			# Completed the game, return to level selection
			get_tree().change_scene_to_file("res://ui/menus/level_selection.tscn")
			var tween2 = create_tween()
			tween2.tween_property(color_rect, "modulate:a", 0.0, 0.5)

func reload_current_scene_with_fade() -> void:
	# Fade to black
	var tween = create_tween()
	tween.tween_property(color_rect, "modulate:a", 1.0, 1.0)
	await tween.finished
	
	# Reload
	get_tree().reload_current_scene()
	
	# Wait for scene to reload
	await get_tree().process_frame
	
	# Fade back from black
	var tween2 = create_tween()
	tween2.tween_property(color_rect, "modulate:a", 0.0, 1.0)
