extends GutTest

const UI_SCENE: PackedScene = preload("res://features/inventory/inventory_ui.tscn")

var _vangrid_head: ItemData = load("res://tests/fixtures/items/vangrid_head.tres")

var _ui: InventoryUI
var _screen: InventoryScreen
var _button: Button


func before_each() -> void:
	_ui = UI_SCENE.instantiate()
	add_child_autofree(_ui)
	_screen = _ui.get_node("%InventoryScreen")
	_button = _ui.get_node("%InventoryButton")


func after_each() -> void:
	# Never leave the whole test run paused if a test fails halfway.
	get_tree().paused = false


func _press_action(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	_ui._input(event)


# --- starting state ---


func test_starts_closed_with_button_visible() -> void:
	assert_false(_screen.visible, "Inventory should start closed")
	assert_true(_button.visible, "Inventory button should show at the start")
	assert_false(get_tree().paused, "Game should not start paused")


# --- opening ---


func test_toggle_key_opens_and_pauses() -> void:
	_press_action(&"toggle_inventory")

	assert_true(_screen.visible, "I key should open the inventory")
	assert_true(get_tree().paused, "Game should pause while inventory is open")
	assert_false(_button.visible, "Button should hide while inventory is open")


func test_button_opens_and_pauses() -> void:
	_button.pressed.emit()

	assert_true(_screen.visible, "Button should open the inventory")
	assert_true(get_tree().paused, "Game should pause while inventory is open")


# --- closing ---


func test_toggle_key_again_closes_and_unpauses() -> void:
	_press_action(&"toggle_inventory")

	_press_action(&"toggle_inventory")

	assert_false(_screen.visible, "Second I press should close the inventory")
	assert_false(get_tree().paused, "Game should unpause after closing")
	assert_true(_button.visible, "Button should come back after closing")


func test_cancel_closes_open_inventory() -> void:
	_press_action(&"toggle_inventory")

	_press_action(&"ui_cancel")

	assert_false(_screen.visible, "Esc should close the inventory")
	assert_false(get_tree().paused, "Game should unpause after Esc")


func test_cancel_does_nothing_when_closed() -> void:
	watch_signals(_screen)

	_press_action(&"ui_cancel")

	assert_false(_screen.visible, "Esc should not open the inventory")
	assert_signal_not_emitted(_screen, "closed")


# --- sounds ---


func test_opening_plays_open_sound() -> void:
	_press_action(&"toggle_inventory")

	var player: AudioStreamPlayer = _ui.get_node("SfxPlayer")
	assert_eq(player.stream, InventoryUI.OPEN_SOUND, "Opening should play the open sound")


func test_closing_plays_close_sound() -> void:
	_press_action(&"toggle_inventory")
	_press_action(&"toggle_inventory")

	var player: AudioStreamPlayer = _ui.get_node("SfxPlayer")
	assert_eq(player.stream, InventoryUI.CLOSE_SOUND, "Closing should play the close sound")


func test_sounds_use_sfx_bus() -> void:
	var player: AudioStreamPlayer = _ui.get_node("SfxPlayer")
	assert_eq(player.bus, &"SFX", "SFX volume setting should apply to inventory sounds")


func test_sound_player_keeps_running_while_paused() -> void:
	_press_action(&"toggle_inventory")

	var player: AudioStreamPlayer = _ui.get_node("SfxPlayer")
	assert_true(get_tree().paused, "Opening pauses the game")
	assert_true(player.can_process(), "Open sound must not freeze with the paused game")


# --- inventory pass-through ---


func test_set_inventory_reaches_the_screen() -> void:
	var inventory := Inventory.new()
	inventory.add_item(_vangrid_head)

	_ui.set_inventory(inventory)

	var item_list: ItemList = _screen.get_node("%ItemList")
	assert_eq(item_list.item_count, 1, "Screen should list the item given to the UI")


func test_set_document_log_reaches_the_screen() -> void:
	var service_log: DocumentData = load("res://tests/fixtures/documents/vangrid_service_log.tres")
	var inventory := Inventory.new()
	inventory.add_item(service_log)
	var document_log := DocumentLog.new()
	_ui.set_inventory(inventory)

	_ui.set_document_log(document_log)
	var tabs: TabBar = _screen.get_node("%CategoryTabs")
	tabs.current_tab = 1
	var item_list: ItemList = _screen.get_node("%ItemList")
	item_list.item_selected.emit(0)

	assert_true(document_log.is_read(&"vangrid_service_log"), "Screen should use the UI's log")
