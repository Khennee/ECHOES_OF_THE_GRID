extends GutTest

var _service_log: DocumentData = load("res://tests/fixtures/documents/vangrid_service_log.tres")


func _make_document(id: StringName) -> DocumentData:
	var document := DocumentData.new()
	document.id = id
	document.display_name = String(id)
	return document


# --- defaults ---


func test_new_document_is_in_document_category() -> void:
	var document := DocumentData.new()

	assert_eq(
		document.category, ItemData.Category.DOCUMENT, "New documents should default to Document"
	)


func test_new_document_starts_without_requirements() -> void:
	var document := DocumentData.new()

	assert_true(document.revealed_requirements.is_empty(), "No requirements until written")


func test_document_counts_as_item_data() -> void:
	var item: Resource = DocumentData.new()

	assert_true(item is ItemData, "A document should be usable anywhere an ItemData is")


# --- with the inventory ---


func test_inventory_lists_document_under_documents() -> void:
	var inventory := Inventory.new()
	inventory.add_item(_make_document(&"security_memo"))

	var documents := inventory.get_items_by_category(ItemData.Category.DOCUMENT)
	var equipment := inventory.get_items_by_category(ItemData.Category.EQUIPMENT)

	assert_eq(documents.size(), 1, "Document should be listed under Documents")
	assert_true(equipment.is_empty(), "Document should not appear under Equipment")


func test_same_document_cannot_be_collected_twice() -> void:
	var inventory := Inventory.new()
	inventory.add_item(_make_document(&"security_memo"))

	var added_again := inventory.add_item(_make_document(&"security_memo"))

	assert_false(added_again, "Collecting the same document twice should fail")
	assert_eq(inventory.get_items_by_category(ItemData.Category.DOCUMENT).size(), 1)


# --- fixture ---


func test_service_log_fixture_has_document_fields() -> void:
	assert_eq(_service_log.category, ItemData.Category.DOCUMENT)
	assert_eq(_service_log.source_location, "Maintenance Bay")
	assert_false(_service_log.content.is_empty(), "Service log should have readable text")
	assert_eq(_service_log.revealed_requirements.size(), 2, "Service log reveals 2 requirements")
