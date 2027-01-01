extends GutTest


func test_new_component_is_in_equipment_category() -> void:
	var component := ComponentData.new()

	assert_eq(
		component.category, ItemData.Category.EQUIPMENT, "Components belong in the Equipment tab"
	)


func test_component_counts_as_item_data() -> void:
	var item: Resource = ComponentData.new()

	assert_true(item is ItemData, "A component should be usable anywhere an ItemData is")


func test_inventory_lists_component_under_equipment() -> void:
	var inventory := Inventory.new()
	var component := ComponentData.new()
	component.id = &"power_core"
	inventory.add_item(component)

	var equipment := inventory.get_items_by_category(ItemData.Category.EQUIPMENT)
	assert_eq(equipment.size(), 1, "The component should be listed as equipment")
