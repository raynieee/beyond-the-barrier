extends Node2D

@onready var interact_label: Label = $InteractLabel
@export var interact_action := "p?_interact"

var current_interactions := []
var can_interact := true

func _process(_delta: float) -> void:
	# Read the unique action from the player script dynamically
	var action = owner.get("interact_action") if owner and "interact_action" in owner else interact_action

	# Pick the target fresh every frame so the prompt and the key press always agree
	var target := _get_best_target()

	if Input.is_action_just_pressed(action) and can_interact and target:
		can_interact = false
		interact_label.hide()

		await target.interact.call(owner)

		can_interact = true
		return

	# Hide the prompt while this player's speech bubble is up so they don't overlap
	var bubble = owner.get("speech_bubble") if owner else null
	var bubble_showing: bool = bubble != null and bubble.visible

	if target and can_interact and not bubble_showing:
		interact_label.text = target.interact_name
		interact_label.show()
	else:
		interact_label.hide()

# When a potion and the lectern are both in range, use what the player can actually do:
# holding a potion -> submit it, empty hands -> pick one up. Ties go to the nearest one.
func _get_best_target() -> Area2D:
	var holding: bool = owner != null and owner.get("held_item") != null
	var best: Area2D = null
	var best_score := INF
	for area in current_interactions:
		if not is_instance_valid(area) or not area.is_inside_tree() or not area.is_interactable:
			continue
		var score := global_position.distance_to(area.global_position)
		var parent: Node = area.get_parent()
		var wants_item: bool = parent != null and parent.has_method("_unlock_door")
		var is_pickup: bool = parent != null and "item_value" in parent
		if (holding and wants_item) or (not holding and is_pickup):
			score -= 10000.0
		if score < best_score:
			best_score = score
			best = area
	return best

func _on_interact_range_area_entered(area: Area2D) -> void:
	current_interactions.push_back(area)

func _on_interact_range_area_exited(area: Area2D) -> void:
	current_interactions.erase(area)
