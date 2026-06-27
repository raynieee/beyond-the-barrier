extends NinePatchRect

var achievement_name: String = ""
var achievement_desc: String = ""

func setup(p_name: String, p_desc: String) -> void:
	achievement_name = p_name
	achievement_desc = p_desc

func _ready() -> void:
	$VBox/Description.text = achievement_name + ": " + achievement_desc
