extends Node
## Keeps the player's progress for the whole play session, across scene changes.
## Levels read the inventory and component registry from here instead of creating their own.

var inventory: Inventory = Inventory.new()
var component_registry: ComponentRegistry = ComponentRegistry.new()


## Starts over with an empty inventory and component registry, for a new game or a test.
## Call it before a level loads: a level that is already open keeps the old ones.
func reset() -> void:
	inventory = Inventory.new()
	component_registry = ComponentRegistry.new()
