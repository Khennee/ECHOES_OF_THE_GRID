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


func test_new_component_has_no_visible_properties() -> void:
	var component := ComponentData.new()

	assert_eq(component.visible_properties.size(), 0, "Properties are filled in per component")


func test_new_components_do_not_share_a_property_list() -> void:
	var first := ComponentData.new()
	var second := ComponentData.new()

	first.visible_properties.append(ComponentProperty.new())

	assert_eq(second.visible_properties.size(), 0, "Each component should have its own list")


func test_component_saved_in_a_file_keeps_its_properties_in_order() -> void:
	var component: ComponentData = load("res://tests/fixtures/components/inspected_power_core.tres")

	var labels: Array[String] = []
	for property in component.visible_properties:
		labels.append(property.label)
	assert_eq(labels, ["Model", "Condition", "Manufacturer"], "Order is kept from the file")
	assert_eq(component.visible_properties[1].value, "Cracked casing")
