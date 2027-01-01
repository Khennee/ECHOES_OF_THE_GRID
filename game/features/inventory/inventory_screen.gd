class_name InventoryScreen
extends Control

signal closed
signal opened

const _TAB_CATEGORIES := [ItemData.Category.EQUIPMENT, ItemData.Category.DOCUMENT]

var _inventory: Inventory
var _shown_items: Array[ItemData] = []
var _document_log: DocumentLog

@onready var _close_button: Button = %CloseButton
@onready var _category_tabs: TabBar = %CategoryTabs
@onready var _item_list: ItemList = %ItemList
@onready var _empty_label: Label = %EmptyLabel
@onready var _detail_icon: TextureRect = %DetailIcon
@onready var _detail_name: Label = %DetailName
@onready var _detail_source: Label = %DetailSource
@onready var _detail_description: Label = %DetailDescription
@onready var _requirements_section: VBoxContainer = %RequirementsSection
@onready var _detail_requirements: Label = %DetailRequirements


func _ready() -> void:
	_close_button.pressed.connect(_on_close_button_pressed)
	_category_tabs.tab_changed.connect(_on_tab_changed)
	_item_list.item_selected.connect(_on_item_selected)
	_refresh()


func set_inventory(inventory: Inventory) -> void:
	_inventory = inventory
	_inventory.item_added.connect(_on_inventory_changed)
	_inventory.item_removed.connect(_on_inventory_changed)
	_refresh()


func set_document_log(document_log: DocumentLog) -> void:
	_document_log = document_log


func open() -> void:
	if visible:
		return
	show()
	opened.emit()


func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func _refresh() -> void:
	_item_list.clear()
	var category: ItemData.Category = _TAB_CATEGORIES[_category_tabs.current_tab]
	if _inventory == null:
		_shown_items = []
	else:
		_shown_items = _inventory.get_items_by_category(category)
	for item in _shown_items:
		_item_list.add_item(item.display_name, item.icon)
	_empty_label.visible = _shown_items.is_empty()
	_item_list.visible = not _shown_items.is_empty()
	_clear_details()


func _show_details(item: ItemData) -> void:
	_detail_icon.texture = item.icon
	_detail_name.text = item.display_name
	if item is DocumentData:
		var document := item as DocumentData
		_detail_source.text = "Found at: " + document.source_location
		_detail_source.show()
		_detail_description.text = document.content
		_show_requirements(document)
		if _document_log != null:
			_document_log.mark_read(document)
	else:
		_detail_source.hide()
		_detail_description.text = item.description
		_hide_requirements()


## Lists the document's requirements, one per line. The section stays hidden when there are none.
func _show_requirements(document: DocumentData) -> void:
	var lines := PackedStringArray()
	for requirement in document.revealed_requirements:
		lines.append("> " + requirement)
	_detail_requirements.text = "\n".join(lines)
	_requirements_section.visible = not lines.is_empty()


func _hide_requirements() -> void:
	_detail_requirements.text = ""
	_requirements_section.hide()


func _clear_details() -> void:
	_detail_icon.texture = null
	_detail_name.text = ""
	_detail_source.text = ""
	_detail_source.hide()
	_detail_description.text = ""
	_hide_requirements()


func _on_inventory_changed(_item: ItemData) -> void:
	_refresh()


func _on_tab_changed(_tab: int) -> void:
	_refresh()


func _on_item_selected(index: int) -> void:
	_show_details(_shown_items[index])


func _on_close_button_pressed() -> void:
	close()
