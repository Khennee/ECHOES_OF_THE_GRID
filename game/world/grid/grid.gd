extends Node2D

var inventory: Inventory = Inventory.new()

@onready var _inventory_ui: InventoryUI = $InventoryUI


func _ready() -> void:
	_inventory_ui.set_inventory(inventory)
	for node in get_tree().get_nodes_in_group(&"pickups"):
		if node is ItemPickup and is_ancestor_of(node):
			(node as ItemPickup).collected.connect(_on_pickup_collected)


func _on_pickup_collected(item: ItemData) -> void:
	inventory.add_item(item)
