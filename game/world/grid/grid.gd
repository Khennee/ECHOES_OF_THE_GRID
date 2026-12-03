extends Node2D

var inventory: Inventory = Inventory.new()

@onready var _inventory_ui: InventoryUI = $InventoryUI


func _ready() -> void:
	_inventory_ui.set_inventory(inventory)
