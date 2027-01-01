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
var _document_log: DocumentLog
var _requirements_section: Control
var _detail_requirements: Label


func before_each() -> void:
	_screen = SCREEN_SCENE.instantiate()
	add_child_autofree(_screen)
	_inventory = Inventory.new()
	_inventory.add_item(_service_log)
	_inventory.add_item(_vangrid_head)
	_screen.set_inventory(_inventory)
	_document_log = DocumentLog.new()
	_screen.set_document_log(_document_log)
	_tabs = _screen.get_node("%CategoryTabs")
	_item_list = _screen.get_node("%ItemList")
	_detail_source = _screen.get_node("%DetailSource")
	_detail_description = _screen.get_node("%DetailDescription")
	_requirements_section = _screen.get_node("%RequirementsSection")
	_detail_requirements = _screen.get_node("%DetailRequirements")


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

	var scroll := _find_scroll_around(_detail_description)
	assert_not_null(scroll, "Document text should sit inside a ScrollContainer")
	assert_gt(_detail_description.size.y, scroll.size.y, "Long text is taller than the panel")
	assert_true(scroll.get_v_scroll_bar().visible, "A scrollbar should appear for long text")
	assert_lte(_detail_description.size.x, scroll.size.x, "Text should wrap, not run off the side")


## Regression: the requirements once took all the room and squeezed the text to 0 px tall.
func test_requirements_leave_room_for_the_document_text() -> void:
	_screen.show()
	_select_first_document()
	await wait_process_frames(3)

	var scroll := _find_scroll_around(_detail_description)
	assert_gt(scroll.size.y, 0.0, "The text area must not collapse")
	assert_true(scroll.is_ancestor_of(_requirements_section), "Requirements scroll with the text")


## The compact profile is meant to show a document's text and its requirements together.
## Checks the real in-game documents, so a longer one added later is caught here.
func test_game_documents_fit_without_scrolling() -> void:
	var paths := [
		"res://resources/documents/storage_intake_memo.tres",
		"res://resources/documents/vangrid_service_log.tres",
	]
	var scroll := _find_scroll_around(_detail_description)
	_screen.show()
	for path in paths:
		var inventory := Inventory.new()
		inventory.add_item(load(path))
		_screen.set_inventory(inventory)
		_select_first_document()
		await wait_process_frames(3)

		assert_false(scroll.get_v_scroll_bar().visible, path.get_file() + " should fit on one page")


## Returns the nearest ScrollContainer that holds [param node], or null if there is none.
func _find_scroll_around(node: Node) -> ScrollContainer:
	var parent := node.get_parent()
	while parent != null and not parent is ScrollContainer:
		parent = parent.get_parent()
	return parent as ScrollContainer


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


# --- station requirements ---


func test_requirements_start_hidden() -> void:
	assert_false(_requirements_section.visible, "Nothing is selected yet")


func test_document_shows_its_requirements() -> void:
	var first_line := "> Each VanGrid unit has a serial number"
	var second_line := "> Record model, power level and last inspection date"
	var expected := first_line + "\n" + second_line

	_select_first_document()

	assert_true(_requirements_section.visible, "Requirements should show for a document")
	assert_eq(_detail_requirements.text, expected, "Each requirement should be on its own line")


func test_document_without_requirements_hides_the_section() -> void:
	var note: DocumentData = _service_log.duplicate()
	note.id = &"blank_note"
	note.revealed_requirements = PackedStringArray()
	var inventory := Inventory.new()
	inventory.add_item(note)
	_screen.set_inventory(inventory)

	_select_first_document()

	assert_false(_requirements_section.visible, "No empty heading for a document without rules")


func test_equipment_hides_requirements() -> void:
	_select_first_document()
	_tabs.current_tab = 0

	_item_list.item_selected.emit(0)

	assert_false(_requirements_section.visible, "Equipment has no station requirements")
	assert_eq(_detail_requirements.text, "")


func test_switching_tabs_clears_requirements() -> void:
	_select_first_document()

	_tabs.current_tab = 0

	assert_false(_requirements_section.visible, "Old requirements should not stay on screen")
	assert_eq(_detail_requirements.text, "", "Old requirements text should be cleared")


# --- read tracking ---


func test_opening_a_document_marks_it_read() -> void:
	_select_first_document()

	assert_true(_document_log.is_read(&"vangrid_service_log"), "Opening a document reads it")
	assert_eq(_document_log.get_known_requirements(), _service_log.revealed_requirements)


func test_selecting_equipment_reads_nothing() -> void:
	_item_list.item_selected.emit(0)

	assert_true(_document_log.get_known_requirements().is_empty(), "Equipment teaches nothing")


func test_screen_without_a_document_log_still_shows_requirements() -> void:
	var screen: InventoryScreen = SCREEN_SCENE.instantiate()
	add_child_autofree(screen)
	screen.set_inventory(_inventory)
	var tabs: TabBar = screen.get_node("%CategoryTabs")
	var item_list: ItemList = screen.get_node("%ItemList")

	tabs.current_tab = DOCUMENTS_TAB
	item_list.item_selected.emit(0)

	var section: Control = screen.get_node("%RequirementsSection")
	assert_true(section.visible, "The log is optional: the screen works without one")
