extends GutTest
## Inspecting shows a component's visible properties, and the first inspection identifies it.

const UNIDENTIFIED := ComponentRegistry.Status.UNIDENTIFIED
const UNVERIFIED := ComponentRegistry.Status.UNVERIFIED
const APPROVED := ComponentRegistry.Status.APPROVED

var _registry: ComponentRegistry
var _inspector: ComponentInspector
var _power_core: ComponentData


func before_each() -> void:
	_registry = ComponentRegistry.new()
	_inspector = ComponentInspector.new(_registry)
	_power_core = _make_component(&"power_core", [["Model", "PC-7 Cell"], ["Condition", "Worn"]])


func after_each() -> void:
	PlayerData.reset()


func _make_component(id: StringName, pairs: Array) -> ComponentData:
	var component := ComponentData.new()
	component.id = id
	component.display_name = String(id)
	for pair in pairs:
		var property := ComponentProperty.new()
		property.label = pair[0]
		property.value = pair[1]
		component.visible_properties.append(property)
	return component


# --- what inspection shows ---


func test_inspect_returns_the_visible_properties_in_order() -> void:
	var properties := _inspector.inspect(_power_core)

	assert_eq(properties.size(), 2, "Both properties should be shown")
	assert_eq(properties[0].label, "Model")
	assert_eq(properties[0].value, "PC-7 Cell")
	assert_eq(properties[1].label, "Condition")
	assert_eq(properties[1].value, "Worn")


func test_component_without_properties_returns_an_empty_list() -> void:
	var bare := _make_component(&"bare_casing", [])

	assert_eq(_inspector.inspect(bare).size(), 0, "Nothing to show, but inspection still works")


func test_changing_the_result_does_not_change_the_component() -> void:
	var properties := _inspector.inspect(_power_core)

	properties.clear()

	assert_eq(_power_core.visible_properties.size(), 2, "The shared resource keeps its list")


func test_inspecting_null_returns_an_empty_list() -> void:
	assert_eq(_inspector.inspect(null).size(), 0, "Inspecting null should show nothing")


func test_inspect_works_with_a_component_from_a_file() -> void:
	var component: ComponentData = load("res://tests/fixtures/components/inspected_power_core.tres")

	var properties := _inspector.inspect(component)

	assert_eq(properties.size(), 3, "All saved properties should be shown")
	assert_eq(properties[2].value, "VanGrid Works")


# --- identifying ---


func test_first_inspection_identifies_the_component() -> void:
	_inspector.inspect(_power_core)

	assert_eq(_registry.get_status(&"power_core"), UNVERIFIED, "Inspection identifies it")


func test_inspecting_again_keeps_the_status() -> void:
	_inspector.inspect(_power_core)

	var properties := _inspector.inspect(_power_core)

	assert_eq(properties.size(), 2, "A second inspection still shows the properties")
	assert_eq(_registry.get_status(&"power_core"), UNVERIFIED)


func test_inspecting_an_approved_component_keeps_it_approved() -> void:
	_registry.mark_identified(_power_core)
	_registry.mark_approved(_power_core)

	_inspector.inspect(_power_core)

	assert_eq(_registry.get_status(&"power_core"), APPROVED, "Inspection never moves it back")


func test_inspecting_one_component_leaves_others_unidentified() -> void:
	_inspector.inspect(_power_core)

	assert_eq(_registry.get_status(&"vangrid_head"), UNIDENTIFIED)


func test_inspecting_null_changes_no_status() -> void:
	watch_signals(_registry)

	_inspector.inspect(null)

	assert_signal_not_emitted(_registry, "status_changed", "Nothing was inspected")


func test_inspector_without_a_registry_still_shows_properties() -> void:
	var inspector := ComponentInspector.new(null)

	assert_eq(inspector.inspect(_power_core).size(), 2, "Showing properties needs no registry")


# --- signals ---


func test_inspect_emits_inspected() -> void:
	watch_signals(_inspector)

	_inspector.inspect(_power_core)

	assert_signal_emitted_with_parameters(_inspector, "inspected", [_power_core])


func test_every_inspection_emits_inspected() -> void:
	watch_signals(_inspector)

	_inspector.inspect(_power_core)
	_inspector.inspect(_power_core)

	assert_signal_emit_count(_inspector, "inspected", 2, "Each look counts, e.g. for a sound")


func test_first_inspection_emits_status_changed_once() -> void:
	watch_signals(_registry)

	_inspector.inspect(_power_core)
	_inspector.inspect(_power_core)

	assert_signal_emit_count(_registry, "status_changed", 1, "Only the first look changes status")


func test_inspecting_null_emits_nothing() -> void:
	watch_signals(_inspector)

	_inspector.inspect(null)

	assert_signal_not_emitted(_inspector, "inspected")


# --- PlayerData ---


func test_inspector_using_player_data_updates_the_player_status() -> void:
	var inspector := ComponentInspector.new(PlayerData.component_registry)

	inspector.inspect(_power_core)

	assert_eq(PlayerData.component_registry.get_status(&"power_core"), UNVERIFIED)
