extends GutTest
## Collected documents must stay with the player when they leave a level and come back.

const GRID_SCENE: PackedScene = preload("res://world/grid/Grid.tscn")
const SERVICE_LOG_ID := &"vangrid_service_log"
const DOCUMENTS_TAB := 1


func before_each() -> void:
	PlayerData.reset()


func after_each() -> void:
	PlayerData.reset()
	get_tree().paused = false


## Opens the Grid, collects the service log, then closes the Grid again.
func _visit_grid_and_collect_service_log() -> void:
	var grid: Node2D = GRID_SCENE.instantiate()
	add_child(grid)
	var pickup: ItemPickup = grid.get_node("VanGridServiceLog")
	pickup.collect()
	remove_child(grid)
	grid.free()


func _open_grid() -> Node2D:
	var grid: Node2D = GRID_SCENE.instantiate()
	add_child_autofree(grid)
	return grid


func test_collected_document_is_kept_after_leaving_the_level() -> void:
	_visit_grid_and_collect_service_log()

	var grid := _open_grid()

	assert_true(
		grid.inventory.has_item(SERVICE_LOG_ID), "Document should still be in the inventory"
	)


func test_collected_document_still_shows_in_documents_tab() -> void:
	_visit_grid_and_collect_service_log()

	var grid := _open_grid()
	var screen: InventoryScreen = grid.get_node("InventoryUI").get_node("%InventoryScreen")
	var tabs: TabBar = screen.get_node("%CategoryTabs")
	var item_list: ItemList = screen.get_node("%ItemList")
	tabs.current_tab = DOCUMENTS_TAB

	assert_eq(item_list.item_count, 1, "Documents tab should still list the document")
	assert_eq(item_list.get_item_text(0), "VanGrid Service Log")


func test_collected_document_pickup_does_not_reappear() -> void:
	_visit_grid_and_collect_service_log()

	var grid := _open_grid()
	var pickup: ItemPickup = grid.get_node("VanGridServiceLog")

	assert_true(pickup.is_queued_for_deletion(), "Pickup should be removed on return")


func test_uncollected_document_pickup_stays_in_the_level() -> void:
	var grid := _open_grid()
	var pickup: ItemPickup = grid.get_node("VanGridServiceLog")

	assert_false(pickup.is_queued_for_deletion(), "Pickup should stay until collected")


func test_collecting_again_after_return_does_not_duplicate() -> void:
	_visit_grid_and_collect_service_log()
	var document: ItemData = load("res://resources/documents/vangrid_service_log.tres")

	var added := PlayerData.inventory.add_item(document)

	assert_false(added, "The same document should not be added twice")
	assert_eq(PlayerData.inventory.get_items_by_category(ItemData.Category.DOCUMENT).size(), 1)


func test_reset_empties_the_inventory() -> void:
	_visit_grid_and_collect_service_log()

	PlayerData.reset()

	assert_true(PlayerData.inventory.is_empty(), "Reset should start with an empty inventory")
