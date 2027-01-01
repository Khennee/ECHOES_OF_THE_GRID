extends GutTest

const GRID_SCENE: PackedScene = preload("res://world/grid/Grid.tscn")

var _vangrid_head: ItemData = load("res://tests/fixtures/items/vangrid_head.tres")

var _grid: Node2D
var _ui: InventoryUI
var _player: Node


func before_each() -> void:
	PlayerData.reset()
	_grid = GRID_SCENE.instantiate()
	add_child_autofree(_grid)
	_ui = _grid.get_node("InventoryUI")
	_player = _grid.get_node("CharacterBody2D")


func after_each() -> void:
	PlayerData.reset()
	get_tree().paused = false


func _press_toggle_key() -> void:
	var event := InputEventAction.new()
	event.action = &"toggle_inventory"
	event.pressed = true
	_ui._input(event)


func test_grid_starts_with_empty_inventory() -> void:
	assert_not_null(_grid.inventory, "Grid should create an inventory")
	assert_true(_grid.inventory.is_empty(), "Inventory should start empty")


func test_items_added_to_grid_inventory_appear_on_screen() -> void:
	_grid.inventory.add_item(_vangrid_head)

	var screen: InventoryScreen = _ui.get_node("%InventoryScreen")
	var item_list: ItemList = screen.get_node("%ItemList")
	assert_eq(item_list.item_count, 1, "Screen should show items from the Grid's inventory")


func test_reading_in_the_grid_is_saved_to_player_data() -> void:
	var service_log: DocumentData = load("res://tests/fixtures/documents/vangrid_service_log.tres")
	_grid.inventory.add_item(service_log)
	var screen: InventoryScreen = _ui.get_node("%InventoryScreen")
	var tabs: TabBar = screen.get_node("%CategoryTabs")
	var item_list: ItemList = screen.get_node("%ItemList")

	tabs.current_tab = 1
	item_list.item_selected.emit(0)

	assert_true(
		PlayerData.document_log.is_read(&"vangrid_service_log"),
		"The Grid should give the screen the player's document log"
	)


func test_opening_inventory_freezes_player() -> void:
	assert_true(_player.can_process(), "Player should move before opening")

	_press_toggle_key()

	assert_false(_player.can_process(), "Player should freeze while inventory is open")


func test_closing_inventory_unfreezes_player() -> void:
	_press_toggle_key()

	_press_toggle_key()

	assert_true(_player.can_process(), "Player should move again after closing")
