extends GutTest

const GRID_SCENE: PackedScene = preload("res://world/grid/Grid.tscn")
const DOCUMENTS_TAB := 1

var _grid: Node2D
var _player: Node2D
var _pickup: ItemPickup


func before_each() -> void:
	PlayerData.reset()
	_grid = GRID_SCENE.instantiate()
	add_child_autofree(_grid)
	_player = _grid.get_node("CharacterBody2D")
	_pickup = _grid.get_node("VanGridServiceLog")


func after_each() -> void:
	PlayerData.reset()
	get_tree().paused = false


func _collect_service_log() -> void:
	_pickup.body_entered.emit(_player)
	var event := InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	_pickup._unhandled_input(event)


func test_grid_has_a_document_pickup() -> void:
	assert_true(_pickup.item is DocumentData, "Grid should contain a document to collect")
	assert_false(_grid.inventory.has_item(&"vangrid_service_log"), "Not collected yet")


func test_grid_has_two_documents_with_props() -> void:
	var memo: ItemPickup = _grid.get_node("StorageIntakeMemo")

	assert_true(memo.item is DocumentData, "Memo should be a document")
	assert_ne(memo.item.id, _pickup.item.id, "The two documents should be different")
	for pickup: ItemPickup in [_pickup, memo]:
		assert_not_null(pickup.prop_texture, "%s should have a world prop" % pickup.name)
		assert_not_null(pickup.pickup_sound, "%s should have a pickup sound" % pickup.name)


func test_both_documents_appear_in_documents_tab() -> void:
	var memo: ItemPickup = _grid.get_node("StorageIntakeMemo")
	_collect_service_log()
	memo.collect()

	var screen: InventoryScreen = _grid.get_node("InventoryUI").get_node("%InventoryScreen")
	var tabs: TabBar = screen.get_node("%CategoryTabs")
	var item_list: ItemList = screen.get_node("%ItemList")
	tabs.current_tab = DOCUMENTS_TAB

	assert_eq(item_list.item_count, 2, "Both documents should be listed")


func test_collecting_puts_document_in_inventory() -> void:
	_collect_service_log()

	assert_true(_grid.inventory.has_item(&"vangrid_service_log"), "Document should be collected")


func test_collected_document_appears_in_documents_tab() -> void:
	_collect_service_log()

	var screen: InventoryScreen = _grid.get_node("InventoryUI").get_node("%InventoryScreen")
	var tabs: TabBar = screen.get_node("%CategoryTabs")
	var item_list: ItemList = screen.get_node("%ItemList")
	tabs.current_tab = DOCUMENTS_TAB

	assert_eq(item_list.item_count, 1, "Documents tab should list the collected document")
	assert_eq(item_list.get_item_text(0), "VanGrid Service Log")


func test_collected_document_can_be_read() -> void:
	_collect_service_log()

	var screen: InventoryScreen = _grid.get_node("InventoryUI").get_node("%InventoryScreen")
	var tabs: TabBar = screen.get_node("%CategoryTabs")
	var item_list: ItemList = screen.get_node("%ItemList")
	var detail_description: Label = screen.get_node("%DetailDescription")
	tabs.current_tab = DOCUMENTS_TAB
	item_list.item_selected.emit(0)

	var document := _pickup.item as DocumentData
	assert_eq(detail_description.text, document.content, "Player should be able to read it")
