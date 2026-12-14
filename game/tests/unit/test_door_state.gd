extends GutTest
## Unit tests for the Door state rules.


func _make_door(start_state: Door.State = Door.State.CLOSED) -> Door:
	var door := Door.new()
	door.initial_state = start_state
	add_child_autofree(door)
	return door


func _make_actor() -> Node:
	var actor := Node.new()
	add_child_autofree(actor)
	return actor


func test_door_starts_closed_by_default() -> void:
	var door := _make_door()
	assert_eq(door.state, Door.State.CLOSED)


func test_door_respects_initial_state() -> void:
	var door := _make_door(Door.State.LOCKED)
	assert_eq(door.state, Door.State.LOCKED)


func test_interact_opens_closed_door() -> void:
	var door := _make_door()
	door.interact(_make_actor())
	assert_eq(door.state, Door.State.OPEN)


func test_interact_closes_open_door() -> void:
	var door := _make_door(Door.State.OPEN)
	door.interact(_make_actor())
	assert_eq(door.state, Door.State.CLOSED)


func test_interact_does_not_open_locked_door() -> void:
	var door := _make_door(Door.State.LOCKED)
	door.interact(_make_actor())
	assert_eq(door.state, Door.State.LOCKED)


func test_lock_locks_closed_door() -> void:
	var door := _make_door()
	door.lock()
	assert_eq(door.state, Door.State.LOCKED)


func test_lock_does_not_lock_open_door() -> void:
	var door := _make_door(Door.State.OPEN)
	door.lock()
	assert_eq(door.state, Door.State.OPEN)


func test_unlock_unlocks_to_closed() -> void:
	var door := _make_door(Door.State.LOCKED)
	door.unlock()
	assert_eq(door.state, Door.State.CLOSED)


func test_unlock_does_nothing_on_open_door() -> void:
	var door := _make_door(Door.State.OPEN)
	door.unlock()
	assert_eq(door.state, Door.State.OPEN)


func test_state_changed_emitted_once_per_interaction() -> void:
	var door := _make_door()
	watch_signals(door)
	door.interact(_make_actor())
	assert_signal_emit_count(door, "state_changed", 1)
	assert_signal_emitted_with_parameters(door, "state_changed", [Door.State.OPEN])


func test_locked_interaction_emits_no_state_change() -> void:
	var door := _make_door(Door.State.LOCKED)
	watch_signals(door)
	door.interact(_make_actor())
	assert_signal_not_emitted(door, "state_changed")


func test_interact_always_emits_interacted() -> void:
	var door := _make_door(Door.State.LOCKED)
	watch_signals(door)
	door.interact(_make_actor())
	assert_signal_emitted(door, "interacted")


func test_door_sits_on_interactable_layer_only() -> void:
	var door := _make_door()
	assert_true(door.get_collision_layer_value(Interactable.INTERACTABLE_LAYER))
	assert_false(door.get_collision_layer_value(1))
