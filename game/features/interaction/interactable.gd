class_name Interactable
extends Area2D
## Base class for anything the player can interact with.
## Subclasses (door, pickup, inspectable) override interact().

signal interacted(by: Node)

## Physics layer 2 is reserved for interactables.
const INTERACTABLE_LAYER: int = 2

const HIGHLIGHT_COLOR: Color = Color(1.0, 0.95, 0.5)

@export var prompt_text: String = "Interact"


func _ready() -> void:
	set_collision_layer_value(INTERACTABLE_LAYER, true)
	set_collision_layer_value(1, false)
	collision_mask = 0


func can_interact(_by: Node) -> bool:
	return true


func get_prompt(_by: Node) -> String:
	return prompt_text


func set_highlighted(on: bool) -> void:
	modulate = HIGHLIGHT_COLOR if on else Color.WHITE


func interact(by: Node) -> void:
	interacted.emit(by)
