extends GutTest

const SCREEN_SCENE: PackedScene = preload("res://features/inventory/inventory_screen.tscn")
const DOCUMENTS_TAB := 1

var _service_log: DocumentData = load("res://tests/fixtures/documents/vangrid_service_log.tres")
var _vangrid_head: ItemData = load("res://tests/fixtures/items/vangrid_head.tres")

var _screen: InventoryScreen
var _inventory: Inventory
var _tabs: TabBar
var _item_list: ItemList
var _detail_source: Label
var _detail_description: Label


func before_each() -> void:
	_screen = SCREEN_SCENE.instantiate()
	add_child_autofree(_screen)
	_inventory = Inventory.new()
	_inventory.add_item(_service_log)
	_inventory.add_item(_vangrid_head)
	_screen.set_inventory(_inventory)
	_tabs = _screen.get_node("%CategoryTabs")
	_item_list = _screen.get_node("%ItemList")
	_detail_source = _screen.get_node("%DetailSource")
	_detail_description = _screen.get_node("%DetailDescription")


func _select_first_document() -> void:
	_tabs.current_tab = DOCUMENTS_TAB
	_item_list.item_selected.emit(0)


# --- reading a document ---


func test_document_shows_full_content() -> void:
	_select_first_document()

	assert_eq(_detail_description.text, _service_log.content, "Document should show its full text")


func test_document_shows_where_it_was_found() -> void:
	_select_first_document()

	assert_true(_detail_source.visible, "Source should show for documents")
	assert_eq(_detail_source.text, "Found at: Maintenance Bay")


func test_long_document_text_scrolls_inside_the_panel() -> void:
	var long_log: DocumentData = _service_log.duplicate()
	long_log.id = &"long_service_log"
	long_log.content = "Unit record entry, checked and logged by maintenance. ".repeat(40)
	var inventory := Inventory.new()
	inventory.add_item(long_log)
	_screen.set_inventory(inventory)
	_screen.show()
	_select_first_document()
	await wait_process_frames(3)

	var scroll := _detail_description.get_parent() as ScrollContainer
	assert_not_null(scroll, "Document text should sit inside a ScrollContainer")
	assert_gt(_detail_description.size.y, scroll.size.y, "Long text is taller than the panel")
	assert_true(scroll.get_v_scroll_bar().visible, "A scrollbar should appear for long text")
	assert_lte(_detail_description.size.x, scroll.size.x, "Text should wrap, not run off the side")


# --- equipment is unchanged ---


func test_equipment_hides_source_and_shows_description() -> void:
	_item_list.item_selected.emit(0)

	assert_false(_detail_source.visible, "Equipment has no source to show")
	assert_eq(_detail_description.text, _vangrid_head.description)


# --- clearing ---


func test_source_starts_hidden() -> void:
	assert_false(_detail_source.visible, "Nothing is selected yet")


func test_switching_tabs_clears_document_details() -> void:
	_select_first_document()

	_tabs.current_tab = 0

	assert_false(_detail_source.visible, "Old source should not stay on screen")
	assert_eq(_detail_description.text, "", "Old document text should be cleared")
