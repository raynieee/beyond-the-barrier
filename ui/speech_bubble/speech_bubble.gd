extends Node2D
## Small parchment speech bubble that pops up above a character, then fades out.
## Usage: $SpeechBubble.say("Can't carry anymore ;;")

@export var hold_time: float = 1.6
@export var fade_time: float = 0.4

@onready var panel: PanelContainer = $Panel
@onready var label: Label = $Panel/Label
@onready var tail: Polygon2D = $Tail
@onready var tail_outline: Line2D = $TailOutline

var tween: Tween

func _ready() -> void:
	hide()

func say(text: String) -> void:
	label.text = text
	# Size the panel to the text and centre it above our origin, with the tail pointing down
	panel.reset_size()
	panel.size = panel.get_combined_minimum_size()
	panel.position = Vector2(-panel.size.x / 2.0, -panel.size.y - 5.0)

	# Restart instead of stacking if the same player triggers it again
	if tween and tween.is_valid():
		tween.kill()
	show()
	modulate.a = 1.0
	scale = Vector2(0.55, 0.55)
	tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.08, 1.08), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, 0.08)
	tween.tween_interval(hold_time)
	tween.tween_property(self, "modulate:a", 0.0, fade_time)
	tween.tween_callback(hide)
