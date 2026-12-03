extends GutTest

const SCREEN_SCENE: PackedScene = preload("res://features/inventory/inventory_screen.tscn")

var _vangrid_head: ItemData = load("res://tests/fixtures/items/vangrid_head.tres")
var _power_core: ItemData = load("res://tests/fixtures/items/power_core.tres")
var _maintenance_log: ItemData = load("res://tests/fixtures/items/maintenance_log.tres")

var _screen: InventoryScreen
var _inventory: Inventory
var _tabs: TabBar
var _item_list: ItemList
var _empty_label: Label


func before_each() -> void:
	_screen = SCREEN_SCENE.instantiate()
	add_child_autofree(_screen)
	_inventory = Inventory.new()
	_tabs = _screen.get_node("%CategoryTabs")
	_item_list = _screen.get_node("%ItemList")
	_empty_label = _screen.get_node("%EmptyLabel")


func _fill_inventory() -> void:
	_inventory.add_item(_vangrid_head)
	_inventory.add_item(_power_core)
	_inventory.add_item(_maintenance_log)


# --- empty state ---


func test_shows_empty_message_before_inventory_is_set() -> void:
	assert_true(_empty_label.visible, "Empty message should show with no inventory")
	assert_false(_item_list.visible, "List should be hidden with no inventory")


func test_shows_empty_message_for_empty_inventory() -> void:
	_screen.set_inventory(_inventory)

	assert_true(_empty_label.visible, "Empty message should show for an empty inventory")
	assert_false(_item_list.visible, "List should be hidden for an empty inventory")


# --- tabs ---


func test_equipment_tab_lists_only_equipment() -> void:
	_fill_inventory()
	_screen.set_inventory(_inventory)

	assert_eq(_item_list.item_count, 2, "Equipment tab should list 2 items")
	assert_eq(_item_list.get_item_text(0), "VanGrid Head")
	assert_false(_empty_label.visible, "Empty message should be hidden when items exist")


func test_documents_tab_lists_only_documents() -> void:
	_fill_inventory()
	_screen.set_inventory(_inventory)

	_tabs.current_tab = 1

	assert_eq(_item_list.item_count, 1, "Documents tab should list 1 item")
	assert_eq(_item_list.get_item_text(0), "Maintenance Log")


# --- live updates ---


func test_list_updates_when_item_is_added() -> void:
	_screen.set_inventory(_inventory)

	_inventory.add_item(_vangrid_head)

	assert_eq(_item_list.item_count, 1, "New item should appear without reopening")
	assert_false(_empty_label.visible, "Empty message should hide after adding")


func test_list_updates_when_item_is_removed() -> void:
	_inventory.add_item(_vangrid_head)
	_screen.set_inventory(_inventory)

	_inventory.remove_item(&"vangrid_head")

	assert_eq(_item_list.item_count, 0, "Removed item should disappear")
	assert_true(_empty_label.visible, "Empty message should return when empty")


# --- details ---


func test_selecting_item_shows_details() -> void:
	_inventory.add_item(_vangrid_head)
	_screen.set_inventory(_inventory)

	_item_list.item_selected.emit(0)

	var detail_name: Label = _screen.get_node("%DetailName")
	var detail_description: Label = _screen.get_node("%DetailDescription")
	assert_eq(detail_name.text, _vangrid_head.display_name)
	assert_eq(detail_description.text, _vangrid_head.description)


# --- close ---


func test_close_button_hides_screen_and_emits_closed() -> void:
	var close_button: Button = _screen.get_node("%CloseButton")
	watch_signals(_screen)

	close_button.pressed.emit()

	assert_false(_screen.visible, "Screen should hide after Close")
	assert_signal_emitted(_screen, "closed")


# --- open / close / toggle ---


func test_open_shows_screen_and_emits_opened() -> void:
	_screen.hide()
	watch_signals(_screen)

	_screen.open()

	assert_true(_screen.visible, "Screen should show after open()")
	assert_signal_emitted(_screen, "opened")


func test_toggle_switches_between_open_and_closed() -> void:
	_screen.hide()

	_screen.toggle()
	assert_true(_screen.visible, "First toggle should open")

	_screen.toggle()
	assert_false(_screen.visible, "Second toggle should close")


func test_open_when_already_open_does_not_emit_again() -> void:
	_screen.open()
	watch_signals(_screen)

	_screen.open()

	assert_signal_not_emitted(_screen, "opened")
