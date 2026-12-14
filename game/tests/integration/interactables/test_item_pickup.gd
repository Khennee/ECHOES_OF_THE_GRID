extends GutTest

const PICKUP_SCENE: PackedScene = preload("res://world/interactables/item_pickup.tscn")
const PLACEHOLDER_ICON: Texture2D = preload("res://icon.svg")

var _service_log: DocumentData = load("res://tests/fixtures/documents/vangrid_service_log.tres")

var _pickup: ItemPickup
var _sprite: Sprite2D


func before_each() -> void:
	_pickup = PICKUP_SCENE.instantiate()
	_pickup.item = _service_log
	add_child_autofree(_pickup)
	_sprite = _pickup.get_node("Sprite2D")


func _make_player() -> Node2D:
	var player := Node2D.new()
	player.add_to_group(&"player")
	add_child_autofree(player)
	return player


func _press_interact() -> void:
	var event := InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	_pickup._unhandled_input(event)


# --- setup ---


func test_pickup_joins_pickups_group() -> void:
	assert_true(_pickup.is_in_group(&"pickups"), "Levels find pickups through this group")


func test_item_without_icon_keeps_placeholder() -> void:
	assert_eq(_sprite.texture, PLACEHOLDER_ICON, "No icon on the item, so keep the placeholder")


func test_item_with_icon_replaces_placeholder() -> void:
	var icon := PlaceholderTexture2D.new()
	var item := ItemData.new()
	item.id = &"power_core"
	item.icon = icon
	var pickup: ItemPickup = PICKUP_SCENE.instantiate()
	pickup.item = item
	add_child_autofree(pickup)

	var sprite: Sprite2D = pickup.get_node("Sprite2D")
	assert_eq(sprite.texture, icon, "Pickup should show the item's own icon")


func test_prop_texture_is_shown_at_full_size() -> void:
	var prop := PlaceholderTexture2D.new()
	var pickup: ItemPickup = PICKUP_SCENE.instantiate()
	pickup.item = _service_log
	pickup.prop_texture = prop
	add_child_autofree(pickup)

	var sprite: Sprite2D = pickup.get_node("Sprite2D")
	assert_eq(sprite.texture, prop, "Prop should be used as the world sprite")
	assert_eq(sprite.scale, Vector2.ONE, "Prop art is drawn at world scale, so no shrinking")


# --- range ---


func test_player_entering_is_in_range() -> void:
	_pickup.body_entered.emit(_make_player())

	assert_true(_pickup.is_player_in_range())


func test_player_leaving_is_out_of_range() -> void:
	var player := _make_player()
	_pickup.body_entered.emit(player)

	_pickup.body_exited.emit(player)

	assert_false(_pickup.is_player_in_range())


func test_non_player_body_is_ignored() -> void:
	var robot := Node2D.new()
	add_child_autofree(robot)

	_pickup.body_entered.emit(robot)

	assert_false(_pickup.is_player_in_range(), "Only the player group counts")


# --- collecting ---


func test_interact_in_range_collects_item() -> void:
	_pickup.body_entered.emit(_make_player())
	watch_signals(_pickup)

	_press_interact()

	assert_signal_emitted_with_parameters(_pickup, "collected", [_service_log])
	assert_true(_pickup.is_queued_for_deletion(), "Pickup should disappear once collected")


func test_interact_out_of_range_does_nothing() -> void:
	watch_signals(_pickup)

	_press_interact()

	assert_signal_not_emitted(_pickup, "collected")
	assert_false(_pickup.is_queued_for_deletion(), "Pickup should stay in the world")


func test_collecting_plays_pickup_sound() -> void:
	var sound := AudioStreamWAV.new()
	_pickup.pickup_sound = sound

	_pickup.collect()

	assert_eq(AudioManager.sfx_player.stream, sound, "Pickup sound should play on collect")


func test_collecting_without_sound_plays_nothing_new() -> void:
	var before: AudioStream = AudioManager.sfx_player.stream

	_pickup.collect()

	assert_eq(AudioManager.sfx_player.stream, before, "No sound set, so nothing new plays")


func test_pickup_without_item_does_not_emit() -> void:
	var empty_pickup: ItemPickup = PICKUP_SCENE.instantiate()
	add_child_autofree(empty_pickup)
	watch_signals(empty_pickup)

	empty_pickup.collect()

	assert_signal_not_emitted(empty_pickup, "collected")
