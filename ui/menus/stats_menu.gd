extends Control

@onready var p1_name_label = $VBoxContainer/ProfileInfo/ProfileNameContainer/Player1Name
@onready var p2_name_label = $VBoxContainer/ProfileInfo/ProfileNameContainer/Player2Name
@onready var ampersand_label = $VBoxContainer/ProfileInfo/ProfileNameContainer/Ampersand

@onready var created_label = $VBoxContainer/ProfileInfo/CreatedContainer/CreatedDate
@onready var updated_label = $VBoxContainer/ProfileInfo/UpdatedContainer/UpdatedDate
@onready var total_attempts_label = $VBoxContainer/ProfileInfo/TotalAttemptsContainer/TotalAttempts

@onready var stats_list = $VBoxContainer/HBoxContainer/LevelsPanel/Margin/VBox/ScrollContainer/StatsList
@onready var achievements_list = $VBoxContainer/HBoxContainer/AchievementsPanel/Margin/VBox/ScrollContainer/AchievementsList

func _ready() -> void:
	if SaveManager.current_save_slot < 0:
		get_tree().change_scene_to_file("res://ui/menus/save_selection.tscn")
		return
		
	var data = SaveManager.current_save_data
	var created_time = data.get("creation_time", "Unknown").replace("T", " ")
	var updated_time = data.get("updated_time", "Unknown").replace("T", " ")
	
	# Load metadata for timestamps
	var meta = SaveManager.get_all_profiles_meta()
	var slot_key = "slot_" + str(SaveManager.current_save_slot)
	if meta.has(slot_key):
		created_time = meta[slot_key].get("created_at", created_time).replace("T", " ")
		updated_time = meta[slot_key].get("updated_at", updated_time).replace("T", " ")
		
	var p_name = data.get("account_name", "Unknown")
	var parts = p_name.split(" & ")
	if parts.size() >= 2:
		p1_name_label.text = parts[0]
		p2_name_label.text = parts[1]
		ampersand_label.show()
	else:
		p1_name_label.text = p_name
		p2_name_label.text = ""
		ampersand_label.hide()
		
	created_label.text = created_time
	updated_label.text = updated_time
	
	var attempts = data.get("level_attempts", [])
	total_attempts_label.text = str(attempts.size())
	
	populate_level_stats(attempts)
	populate_achievements(data.get("achievements", []))

func populate_level_stats(attempts: Array) -> void:
	var level_stats = {}
	for i in range(1, 26):
		level_stats[i] = { "attempts": 0, "best_time": -1 }
		
	for att in attempts:
		var lvl = att.get("level_number", 0)
		if lvl >= 1 and lvl <= 25:
			level_stats[lvl]["attempts"] += 1
			var time_comp = att.get("time_completed", -1)
			if time_comp > 0:
				if level_stats[lvl]["best_time"] == -1 or time_comp < level_stats[lvl]["best_time"]:
					level_stats[lvl]["best_time"] = time_comp
					
	for child in stats_list.get_children():
		child.queue_free()
		
	var highest_unlocked = SaveManager.get_highest_unlocked_level()
	for lvl in range(1, 26):
		var stats = level_stats[lvl]
		if lvl <= highest_unlocked or stats["attempts"] > 0:
			var container = HBoxContainer.new()
			container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			
			var lvl_label = Label.new()
			lvl_label.text = "Level %d" % lvl
			lvl_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			container.add_child(lvl_label)
			
			var att_label = Label.new()
			att_label.text = "Attempts: %d" % stats["attempts"]
			att_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			att_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			container.add_child(att_label)
			
			var time_label = Label.new()
			if stats["best_time"] > 0:
				time_label.text = "Best Time: %ds" % stats["best_time"]
			else:
				time_label.text = "Best Time: N/A"
			time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			container.add_child(time_label)
			
			stats_list.add_child(container)

func populate_achievements(unlocked_achievements: Array) -> void:
	var all_ach = {
		"First Seal": "Complete Level 1.",
		"Puzzle Master": "Complete Level 10.",
		"Alchemist Supreme": "Complete Level 25.",
		"Speed Runner": "Complete any level in under 20 seconds.",
		"Calculated": "Complete a level in exactly 1 attempt."
	}
	
	for child in achievements_list.get_children():
		child.queue_free()
		
	var unlocked_dict = {}
	for ach in unlocked_achievements:
		unlocked_dict[ach["achievement_name"]] = ach.get("unlocked_at", "")
		
	for ach_name in all_ach.keys():
		var container = VBoxContainer.new()
		container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var title_hbox = HBoxContainer.new()
		title_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		container.add_child(title_hbox)
		
		var title_label = Label.new()
		title_label.text = ach_name
		title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		if unlocked_dict.has(ach_name):
			title_label.text += " [UNLOCKED]"
			title_label.add_theme_color_override("font_color", Color.GOLD)
		else:
			title_label.text += " [LOCKED]"
			title_label.add_theme_color_override("font_color", Color.GRAY)
			
		title_hbox.add_child(title_label)
		
		if unlocked_dict.has(ach_name):
			var date_label = Label.new()
			date_label.text = unlocked_dict[ach_name].replace("T", " ")
			date_label.add_theme_font_size_override("font_size", 14)
			date_label.add_theme_color_override("font_color", Color.DARK_KHAKI)
			title_hbox.add_child(date_label)
			
		var desc_label = Label.new()
		desc_label.text = all_ach[ach_name]
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_label.add_theme_font_size_override("font_size", 16)
		desc_label.add_theme_color_override("font_color", Color.LIGHT_GRAY)
		container.add_child(desc_label)
		
		achievements_list.add_child(container)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://ui/menus/level_selection.tscn")
