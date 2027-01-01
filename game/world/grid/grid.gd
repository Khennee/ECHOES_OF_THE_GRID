extends Node2D

## The player's inventory lives in the PlayerData autoload, so it survives leaving this level.
var inventory: Inventory:
	get:
		return PlayerData.inventory

@onready var _inventory_ui: InventoryUI = $InventoryUI


func _ready() -> void:
	_inventory_ui.set_inventory(inventory)
	_inventory_ui.set_document_log(PlayerData.document_log)
	for node in get_tree().get_nodes_in_group(&"pickups"):
		if node is ItemPickup and is_ancestor_of(node):
			_setup_pickup(node as ItemPickup)


func _setup_pickup(pickup: ItemPickup) -> void:
	# Items collected on an earlier visit are already in the inventory: remove their pickups.
	if pickup.item != null and inventory.has_item(pickup.item.id):
		pickup.queue_free()
		return
	pickup.collected.connect(_on_pickup_collected)


func _on_pickup_collected(item: ItemData) -> void:
	inventory.add_item(item)
