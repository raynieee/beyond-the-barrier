extends Node

const SAVE_DIR = "user://"
const META_FILE = "user://profiles_meta.json"

const ACHIEVEMENT_DESCRIPTIONS = {
	"First Seal": "Complete Level 1.",
	"Puzzle Master": "Complete Level 10.",
	"Alchemist Supreme": "Complete Level 25.",
	"Speed Runner": "Complete any level in under 20 seconds.",
	"Calculated": "Complete a level in exactly 1 attempt."
}

var current_save_slot: int = -1
var current_save_data: Dictionary = {}
var current_playing_level: int = 1

var level_start_ticks: float = 0.0

func _ready() -> void:
	get_tree().root.child_entered_tree.connect(_on_child_entered_tree)

func _on_child_entered_tree(node: Node) -> void:
	if node.name.begins_with("Level"):
		var num_str = node.name.substr(5)
		if num_str.is_valid_int():
			var level_num = num_str.to_int()
			start_new_level_attempt(level_num)

# UUID Helper
func generate_uuid() -> String:
	var hex_chars = "0123456789abcdef"
	var uuid = ""
	for i in range(36):
		if i == 8 or i == 13 or i == 18 or i == 23:
			uuid += "-"
		elif i == 14:
			uuid += "4"
		elif i == 19:
			uuid += hex_chars[randi() % 4 + 8] # 8, 9, a, or b
		else:
			uuid += hex_chars[randi() % 16]
	return uuid

# Profile Metadata Management
func get_all_profiles_meta() -> Dictionary:
	if not FileAccess.file_exists(META_FILE):
		return {}
	var file = FileAccess.open(META_FILE, FileAccess.READ)
	if file:
		var content = file.get_as_text()
		var json = JSON.new()
		if json.parse(content) == OK:
			if typeof(json.data) == TYPE_DICTIONARY:
				return json.data
	return {}

func save_profiles_meta(meta_data: Dictionary) -> void:
	var file = FileAccess.open(META_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(meta_data, "  "))

func save_game() -> void:
	if current_save_slot < 0:
		push_error("No save slot selected!")
		return
	
	var current_time = Time.get_datetime_string_from_system()
	current_save_data["updated_time"] = current_time
	
	# Update save slot metadata last_updated
	var meta = get_all_profiles_meta()
	var slot_key = "slot_" + str(current_save_slot)
	if not meta.has(slot_key):
		meta[slot_key] = {
			"uuid": current_save_data.get("uuid", ""),
			"player_name": current_save_data.get("account_name", "Unknown"),
			"created_at": current_save_data.get("creation_time", current_time),
			"deleted_at": ""
		}
	meta[slot_key]["updated_at"] = current_time
	save_profiles_meta(meta)
		
	var file_path = SAVE_DIR + "save_" + str(current_save_slot) + ".save"
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_var(current_save_data)
		print("Saved to slot ", current_save_slot)
	else:
		push_error("Could not open file for writing: ", file_path)

func load_game(slot_id: int) -> bool:
	var file_path = SAVE_DIR + "save_" + str(slot_id) + ".save"
	if not FileAccess.file_exists(file_path):
		return false
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file:
		var data = file.get_var()
		if typeof(data) == TYPE_DICTIONARY:
			current_save_slot = slot_id
			current_save_data = data
			print("Loaded save from slot ", slot_id)
			return true
	return false

func get_save_info(slot_id: int) -> Dictionary:
	var file_path = SAVE_DIR + "save_" + str(slot_id) + ".save"
	if not FileAccess.file_exists(file_path):
		return {}
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file:
		var data = file.get_var()
		if typeof(data) == TYPE_DICTIONARY:
			return data
	return {}

func get_highest_unlocked_level() -> int:
	if current_save_data.has("highest_unlocked_level"):
		return current_save_data["highest_unlocked_level"]
	return 1

func complete_level(level_id: int) -> void:
	var highest = get_highest_unlocked_level()
	if level_id >= highest:
		current_save_data["highest_unlocked_level"] = level_id + 1
	
	complete_level_attempt(level_id)

func create_new_save(slot_id: int, p1_name: String, p2_name: String) -> void:
	current_save_slot = slot_id
	var new_uuid = generate_uuid()
	var created_time = Time.get_datetime_string_from_system()
	
	current_save_data = {
		"uuid": new_uuid,
		"account_name": p1_name + " & " + p2_name,
		"player_1_name": p1_name,
		"player_2_name": p2_name,
		"highest_unlocked_level": 1,
		"creation_time": created_time,
		"level_attempts": [],
		"achievements": []
	}
	
	# Save profile metadata globally
	var meta = get_all_profiles_meta()
	var slot_key = "slot_" + str(slot_id)
	meta[slot_key] = {
		"uuid": new_uuid,
		"player_name": p1_name + " & " + p2_name,
		"created_at": created_time,
		"updated_at": created_time,
		"deleted_at": ""
	}
	save_profiles_meta(meta)
	
	save_game()

func delete_save(slot_id: int) -> void:
	# Update deletion metadata globally before removing the file
	var meta = get_all_profiles_meta()
	var slot_key = "slot_" + str(slot_id)
	if meta.has(slot_key):
		meta[slot_key]["deleted_at"] = Time.get_datetime_string_from_system()
		save_profiles_meta(meta)
		
	var file_path = SAVE_DIR + "save_" + str(slot_id) + ".save"
	if FileAccess.file_exists(file_path):
		DirAccess.remove_absolute(file_path)
		if current_save_slot == slot_id:
			current_save_slot = -1
			current_save_data = {}

# Level Attempts and Achievements Logic
func start_new_level_attempt(level_id: int) -> void:
	if current_save_slot < 0:
		return
	
	level_start_ticks = Time.get_ticks_msec()
	
	if not current_save_data.has("level_attempts"):
		current_save_data["level_attempts"] = []
		
	var attempt = {
		"id": generate_uuid(),
		"save_slot_id": current_save_data.get("uuid", ""),
		"level_number": level_id,
		"time_completed": -1, # -1 represents incomplete/failed attempt
		"created_at": Time.get_datetime_string_from_system()
	}
	current_save_data["level_attempts"].append(attempt)
	save_game()

func complete_level_attempt(level_id: int) -> void:
	if current_save_slot < 0:
		return
		
	var elapsed_seconds = int((Time.get_ticks_msec() - level_start_ticks) / 1000.0)
	if elapsed_seconds <= 0:
		elapsed_seconds = 1
		
	if current_save_data.has("level_attempts"):
		var attempts = current_save_data["level_attempts"]
		var updated = false
		for i in range(attempts.size() - 1, -1, -1):
			if attempts[i]["level_number"] == level_id and attempts[i]["time_completed"] == -1:
				attempts[i]["time_completed"] = elapsed_seconds
				attempts[i]["created_at"] = Time.get_datetime_string_from_system()
				updated = true
				break
				
		if not updated:
			var attempt = {
				"id": generate_uuid(),
				"save_slot_id": current_save_data.get("uuid", ""),
				"level_number": level_id,
				"time_completed": elapsed_seconds,
				"created_at": Time.get_datetime_string_from_system()
			}
			attempts.append(attempt)
			
	check_and_unlock_achievements(level_id, elapsed_seconds)
	save_game()

func unlock_achievement(achievement_name: String) -> void:
	if current_save_slot < 0:
		return
	if not current_save_data.has("achievements"):
		current_save_data["achievements"] = []
		
	# Enforce only unlocking once
	for ach in current_save_data["achievements"]:
		if ach["achievement_name"] == achievement_name:
			return
			
	var ach = {
		"id": generate_uuid(),
		"save_slot_id": current_save_data.get("uuid", ""),
		"achievement_name": achievement_name,
		"unlocked_at": Time.get_datetime_string_from_system()
	}
	current_save_data["achievements"].append(ach)
	print("Unlocked Achievement: ", achievement_name)
	
	var desc = ACHIEVEMENT_DESCRIPTIONS.get(achievement_name, "")
	if has_node("/root/NotificationManager"):
		get_node("/root/NotificationManager").show_achievement_notification(achievement_name, desc)

func check_and_unlock_achievements(level_id: int, elapsed_seconds: int) -> void:
	if level_id == 1:
		unlock_achievement("First Seal")
	if level_id == 10:
		unlock_achievement("Puzzle Master")
	if level_id == 25:
		unlock_achievement("Alchemist Supreme")
	if elapsed_seconds < 20:
		unlock_achievement("Speed Runner")
		
	# Calculated: Completed a level in exactly 1 attempt
	var attempts_count = 0
	for att in current_save_data.get("level_attempts", []):
		if att["level_number"] == level_id:
			attempts_count += 1
	if attempts_count == 1:
		unlock_achievement("Calculated")
