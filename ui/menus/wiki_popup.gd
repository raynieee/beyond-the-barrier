extends CanvasLayer

var english_towne_font = load("res://assets/fonts/EnglishTowne.ttf")
var nickburg_font = load("res://assets/fonts/Nickburg.otf")

func _ready() -> void:
	# Dark overlay background
	var overlay = ColorRect.new()
	overlay.color = Color(0.05, 0.05, 0.07, 0.8)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	# Main container panel
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(520, 500)
	
	# Premium scroll/parchment style box
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.11, 0.14, 0.95)
	style.border_color = Color(0.8, 0.65, 0.35, 1.0) # Antique Gold border
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.shadow_color = Color(0, 0, 0, 0.6)
	style.shadow_size = 15
	panel.add_theme_stylebox_override("panel", style)
	
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	
	# Vertical layout box
	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 25
	vbox.offset_top = 25
	vbox.offset_right = -25
	vbox.offset_bottom = -25
	panel.add_child(vbox)
	
	# Header Label
	var header = Label.new()
	header.text = "Alchemist's Rune Guide"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_override("font", english_towne_font)
	header.add_theme_font_size_override("font_size", 34)
	header.add_theme_color_override("font_color", Color(0.9, 0.75, 0.45)) # Gold
	vbox.add_child(header)
	
	# Spacing
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 15)
	vbox.add_child(spacer)
	
	# List of Rune Guide Items
	var items = [
		{"name": "Red Runes (Addition)", "desc": "Combine potions to reach the required sum.", "eq": "? + ? = Target", "color": Color(1.0, 0.3, 0.3)},
		{"name": "Blue Runes (Subtraction)", "desc": "Subtract potion values to match the target difference.", "eq": "? - ? = Target", "color": Color(0.3, 0.8, 1.0)},
		{"name": "Yellow Runes (Multiplication)", "desc": "Multiply potion values to match the target product.", "eq": "? * ? = Target", "color": Color(1.0, 0.9, 0.3)},
		{"name": "Green Runes (Division & %)", "desc": "Divide values or compute percentages.", "eq": "? / ? = Target (or %)", "color": Color(0.3, 1.0, 0.4)},
		{"name": "Pink Runes (Ratios)", "desc": "Match the precise proportional ratio specified.", "eq": "? : ? = A : B", "color": Color(1.0, 0.5, 0.8)}
	]
	
	for item in items:
		var hbox = HBoxContainer.new()
		hbox.theme_type_variation = "HBoxContainer"
		vbox.add_child(hbox)
		
		# Glowing circular rune gem representation
		var gem_container = MarginContainer.new()
		gem_container.custom_minimum_size = Vector2(40, 40)
		gem_container.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hbox.add_child(gem_container)
		
		var gem = Panel.new()
		gem.custom_minimum_size = Vector2(20, 20)
		gem.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		gem.grow_horizontal = Control.GROW_DIRECTION_BOTH
		gem.grow_vertical = Control.GROW_DIRECTION_BOTH
		
		var gem_style = StyleBoxFlat.new()
		gem_style.bg_color = item["color"]
		gem_style.corner_radius_top_left = 10
		gem_style.corner_radius_top_right = 10
		gem_style.corner_radius_bottom_left = 10
		gem_style.corner_radius_bottom_right = 10
		gem_style.border_color = item["color"].lightened(0.4)
		gem_style.border_width_left = 2
		gem_style.border_width_top = 2
		gem_style.border_width_right = 2
		gem_style.border_width_bottom = 2
		gem_style.shadow_color = item["color"]
		gem_style.shadow_size = 8
		gem.add_theme_stylebox_override("panel", gem_style)
		gem_container.add_child(gem)
		
		# Spacer between gem and text
		var h_spacer = Control.new()
		h_spacer.custom_minimum_size = Vector2(10, 0)
		hbox.add_child(h_spacer)
		
		# Text Container
		var item_vbox = VBoxContainer.new()
		item_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(item_vbox)
		
		# Title line
		var title = Label.new()
		title.text = item["name"]
		title.add_theme_font_override("font", nickburg_font)
		title.add_theme_font_size_override("font_size", 16)
		title.add_theme_color_override("font_color", item["color"])
		item_vbox.add_child(title)
		
		# Description & Equation line
		var desc = Label.new()
		desc.text = item["desc"] + "  ->  " + item["eq"]
		desc.add_theme_font_override("font", nickburg_font)
		desc.add_theme_font_size_override("font_size", 13)
		desc.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD
		item_vbox.add_child(desc)
		
		# Spacer between items
		var item_spacer = Control.new()
		item_spacer.custom_minimum_size = Vector2(0, 8)
		vbox.add_child(item_spacer)
		
	# Spacer before close button
	var bottom_spacer = Control.new()
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(bottom_spacer)
	
	# Close Button
	var close_btn = Button.new()
	close_btn.text = "Resume Work"
	close_btn.custom_minimum_size = Vector2(160, 36)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.add_theme_font_override("font", nickburg_font)
	close_btn.add_theme_font_size_override("font_size", 16)
	
	var btn_style = StyleBoxFlat.new()
	btn_style.bg_color = Color(0.25, 0.22, 0.18, 1.0) # Warm brown
	btn_style.border_color = Color(0.7, 0.55, 0.3, 1.0)
	btn_style.border_width_left = 1
	btn_style.border_width_top = 1
	btn_style.border_width_right = 1
	btn_style.border_width_bottom = 1
	btn_style.corner_radius_top_left = 6
	btn_style.corner_radius_top_right = 6
	btn_style.corner_radius_bottom_left = 6
	btn_style.corner_radius_bottom_right = 6
	
	var btn_hover = btn_style.duplicate()
	btn_hover.bg_color = Color(0.35, 0.32, 0.25, 1.0)
	
	close_btn.add_theme_stylebox_override("normal", btn_style)
	close_btn.add_theme_stylebox_override("hover", btn_hover)
	close_btn.add_theme_stylebox_override("pressed", btn_style)
	
	close_btn.pressed.connect(func():
		queue_free()
	)
	vbox.add_child(close_btn)
