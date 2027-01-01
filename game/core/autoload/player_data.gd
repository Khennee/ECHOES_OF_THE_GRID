extends Node
## Keeps the player's progress for the whole play session, across scene changes.
## Levels read the inventory and document log from here instead of creating their own.

var inventory: Inventory = Inventory.new()

var document_log: DocumentLog = DocumentLog.new()


## Starts over with an empty inventory and document log, for a new game or a test.
## Call it before a level loads: a level that is already open keeps
## the old inventory and document log.
func reset() -> void:
	inventory = Inventory.new()
	document_log = DocumentLog.new()
