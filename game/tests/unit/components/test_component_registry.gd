extends GutTest
## Components move one way, one step at a time: UNIDENTIFIED -> UNVERIFIED -> APPROVED.

const UNIDENTIFIED := ComponentRegistry.Status.UNIDENTIFIED
const UNVERIFIED := ComponentRegistry.Status.UNVERIFIED
const APPROVED := ComponentRegistry.Status.APPROVED

var _registry: ComponentRegistry
var _power_core: ComponentData


func before_each() -> void:
	_registry = ComponentRegistry.new()
	_power_core = _make_component(&"power_core")


func after_each() -> void:
	PlayerData.reset()


func _make_component(id: StringName) -> ComponentData:
	var component := ComponentData.new()
	component.id = id
	component.display_name = String(id)
	return component


# --- starting status ---


func test_unknown_component_is_unidentified() -> void:
	assert_eq(_registry.get_status(&"power_core"), UNIDENTIFIED, "Everything starts unidentified")


# --- mark_identified ---


func test_identifying_makes_it_unverified() -> void:
	assert_true(_registry.mark_identified(_power_core), "Identifying a new component works")
	assert_eq(_registry.get_status(&"power_core"), UNVERIFIED)


func test_identifying_only_changes_that_component() -> void:
	_registry.mark_identified(_power_core)

	assert_eq(_registry.get_status(&"vangrid_head"), UNIDENTIFIED, "Others stay unidentified")


func test_identifying_twice_fails() -> void:
	_registry.mark_identified(_power_core)

	assert_false(_registry.mark_identified(_power_core), "It is already identified")
	assert_eq(_registry.get_status(&"power_core"), UNVERIFIED)


func test_identifying_an_approved_component_fails() -> void:
	_registry.mark_identified(_power_core)
	_registry.mark_approved(_power_core)

	assert_false(_registry.mark_identified(_power_core), "Status never moves backwards")
	assert_eq(_registry.get_status(&"power_core"), APPROVED)


func test_identifying_null_fails() -> void:
	assert_false(_registry.mark_identified(null), "Identifying null should fail")


# --- mark_approved ---


func test_approving_an_unverified_component_works() -> void:
	_registry.mark_identified(_power_core)

	assert_true(_registry.mark_approved(_power_core), "An unverified component can be approved")
	assert_eq(_registry.get_status(&"power_core"), APPROVED)


func test_approving_an_unidentified_component_fails() -> void:
	assert_false(_registry.mark_approved(_power_core), "Steps cannot be skipped")
	assert_eq(_registry.get_status(&"power_core"), UNIDENTIFIED)


func test_approving_twice_fails() -> void:
	_registry.mark_identified(_power_core)
	_registry.mark_approved(_power_core)

	assert_false(_registry.mark_approved(_power_core), "It is already approved")


func test_approving_null_fails() -> void:
	assert_false(_registry.mark_approved(null), "Approving null should fail")


# --- status_changed signal ---


func test_identifying_emits_status_changed() -> void:
	watch_signals(_registry)

	_registry.mark_identified(_power_core)

	assert_signal_emitted_with_parameters(_registry, "status_changed", [_power_core, UNVERIFIED])


func test_approving_emits_status_changed() -> void:
	_registry.mark_identified(_power_core)
	watch_signals(_registry)

	_registry.mark_approved(_power_core)

	assert_signal_emitted_with_parameters(_registry, "status_changed", [_power_core, APPROVED])


func test_failed_change_does_not_emit() -> void:
	watch_signals(_registry)

	_registry.mark_approved(_power_core)

	assert_signal_not_emitted(_registry, "status_changed", "Nothing changed, so no signal")


# --- shared resources ---


func test_status_is_kept_in_the_registry_not_the_resource() -> void:
	var other_registry := ComponentRegistry.new()

	_registry.mark_identified(_power_core)

	assert_eq(other_registry.get_status(&"power_core"), UNIDENTIFIED, "Each registry is separate")


# --- PlayerData ---


func test_player_data_has_a_component_registry() -> void:
	assert_not_null(PlayerData.component_registry, "PlayerData should own a component registry")


func test_player_data_reset_forgets_statuses() -> void:
	PlayerData.component_registry.mark_identified(_power_core)

	PlayerData.reset()

	assert_eq(
		PlayerData.component_registry.get_status(&"power_core"), UNIDENTIFIED, "Reset starts over"
	)
