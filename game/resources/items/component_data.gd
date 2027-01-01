class_name ComponentData
extends ItemData
## A recovered component that the player classifies, such as a power core.
## Its classification progress is kept in the player's ComponentRegistry, not in this resource.

## The characteristics the player sees when inspecting this component, in display order.
@export var visible_properties: Array[ComponentProperty] = []


func _init() -> void:
	category = Category.EQUIPMENT
