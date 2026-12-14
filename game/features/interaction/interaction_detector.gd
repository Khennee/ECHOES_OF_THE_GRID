class_name InteractionDetector
extends Area2D
## Lives on the player. Finds the best Interactable that is in range
## (the shape of this Area2D) and in front of the player (facing angle),
## and triggers it once per "interact" press.

## Half of the field of view in front of the player, in degrees.
@export_range(0.0, 180.0) var facing_half_angle: float = 60.0

var _body: Node2D


func _ready() -> void:
	_body = get_parent() as Node2D
	collision_layer = 0
	set_collision_mask_value(Interactable.INTERACTABLE_LAYER, true)
	set_collision_mask_value(1, false)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	var target: Interactable = get_best_target()
	if target != null:
		target.interact(_body)
		get_viewport().set_input_as_handled()


func get_best_target() -> Interactable:
	var facing: Vector2 = _body.get_facing_direction()
	var best: Interactable = null
	var best_distance: float = INF
	for area in get_overlapping_areas():
		var candidate := area as Interactable
		if candidate == null or not candidate.can_interact(_body):
			continue
		var to_target: Vector2 = candidate.global_position - global_position
		if absf(facing.angle_to(to_target)) > deg_to_rad(facing_half_angle):
			continue
		if to_target.length() < best_distance:
			best = candidate
			best_distance = to_target.length()
	return best
