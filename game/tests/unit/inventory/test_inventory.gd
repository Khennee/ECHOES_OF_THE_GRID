extends GutTest

var _inventory: Inventory


func before_each() -> void:
	_inventory = Inventory.new()


func _make_item(
	id: StringName, category: ItemData.Category = ItemData.Category.EQUIPMENT
) -> ItemData:
	var item := ItemData.new()
	item.id = id
	item.display_name = String(id)
	item.category = category
	return item


# --- is_empty ---


func test_new_inventory_is_empty() -> void:
	assert_true(_inventory.is_empty(), "A new inventory should be empty")


func test_inventory_is_not_empty_after_adding() -> void:
	_inventory.add_item(_make_item(&"vangrid_head"))

	assert_false(_inventory.is_empty(), "Inventory should not be empty after adding")


# --- add_item ---


func test_add_item_stores_the_item() -> void:
	var head := _make_item(&"vangrid_head")

	assert_true(_inventory.add_item(head), "Adding a new item should succeed")
	assert_true(_inventory.has_item(&"vangrid_head"), "The item should be held")


func test_add_null_item_fails() -> void:
	assert_false(_inventory.add_item(null), "Adding null should fail")
	assert_true(_inventory.is_empty(), "Nothing should be stored after adding null")


func test_add_duplicate_id_fails() -> void:
	_inventory.add_item(_make_item(&"vangrid_head"))
	var duplicate := _make_item(&"vangrid_head")

	assert_false(_inventory.add_item(duplicate), "Adding the same id twice should fail")


func test_add_item_emits_item_added() -> void:
	var head := _make_item(&"vangrid_head")
	watch_signals(_inventory)

	_inventory.add_item(head)

	assert_signal_emitted_with_parameters(_inventory, "item_added", [head])


func test_failed_add_does_not_emit_item_added() -> void:
	watch_signals(_inventory)

	_inventory.add_item(null)

	assert_signal_not_emitted(_inventory, "item_added")


# --- has_item ---


func test_has_item_finds_item_that_is_not_first() -> void:
	_inventory.add_item(_make_item(&"vangrid_head"))
	_inventory.add_item(_make_item(&"power_core"))

	assert_true(_inventory.has_item(&"power_core"), "Should find the second item too")


func test_has_item_returns_false_for_missing_id() -> void:
	_inventory.add_item(_make_item(&"vangrid_head"))

	assert_false(_inventory.has_item(&"power_core"), "Should not find an item never added")


# --- remove_item ---


func test_remove_held_item_succeeds() -> void:
	_inventory.add_item(_make_item(&"vangrid_head"))

	assert_true(_inventory.remove_item(&"vangrid_head"), "Removing a held item should succeed")
	assert_false(_inventory.has_item(&"vangrid_head"), "The item should no longer be held")


func test_remove_missing_item_fails() -> void:
	assert_false(_inventory.remove_item(&"power_core"), "Removing a missing item should fail")


func test_remove_item_emits_item_removed() -> void:
	var head := _make_item(&"vangrid_head")
	_inventory.add_item(head)
	watch_signals(_inventory)

	_inventory.remove_item(&"vangrid_head")

	assert_signal_emitted_with_parameters(_inventory, "item_removed", [head])


func test_remove_missing_item_does_not_emit() -> void:
	watch_signals(_inventory)

	_inventory.remove_item(&"power_core")

	assert_signal_not_emitted(_inventory, "item_removed")


# --- get_items_by_category ---


func test_get_items_by_category_returns_only_matching_items() -> void:
	_inventory.add_item(_make_item(&"vangrid_head"))
	_inventory.add_item(_make_item(&"maintenance_log", ItemData.Category.DOCUMENT))

	var documents := _inventory.get_items_by_category(ItemData.Category.DOCUMENT)

	assert_eq(documents.size(), 1, "Only one document should be returned")
	assert_eq(documents[0].id, &"maintenance_log", "The returned item should be the document")


func test_get_items_by_category_returns_empty_when_none_match() -> void:
	_inventory.add_item(_make_item(&"vangrid_head"))

	var documents := _inventory.get_items_by_category(ItemData.Category.DOCUMENT)

	assert_true(documents.is_empty(), "No documents should be returned")
