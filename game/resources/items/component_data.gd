class_name ComponentData
extends ItemData
## A recovered component that the player classifies, such as a power core.
## Its classification progress is kept in the player's ComponentRegistry, not in this resource.


func _init() -> void:
	category = Category.EQUIPMENT
