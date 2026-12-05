class_name ItemData
extends Resource

enum Category { EQUIPMENT, DOCUMENT }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var category: Category = Category.EQUIPMENT
