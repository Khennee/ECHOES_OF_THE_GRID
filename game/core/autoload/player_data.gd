extends Node
## Keeps the player's progress for the whole play session, across scene changes.
## Levels read the inventory from here instead of creating their own.

var inventory: Inventory = Inventory.new()


## Starts over with an empty inventory, for a new game or a test.
## Call it before a level loads: a level that is already open keeps the old inventory.
func reset() -> void:
	inventory = Inventory.new()
