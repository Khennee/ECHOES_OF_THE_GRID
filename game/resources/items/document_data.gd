class_name DocumentData
extends ItemData

@export var source_location: String
@export_multiline var content: String
@export var revealed_requirements: PackedStringArray


func _init() -> void:
	category = Category.DOCUMENT
