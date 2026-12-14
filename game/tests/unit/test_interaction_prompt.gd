extends GutTest


func _make_door(start_state: Door.State) -> Door:
	var door := Door.new()
	door.initial_state = start_state
	add_child_autofree(door)
	return door


func test_closed_door_prompt_is_open() -> void:
	assert_eq(_make_door(Door.State.CLOSED).get_prompt(self), "Open")


func test_open_door_prompt_is_close() -> void:
	assert_eq(_make_door(Door.State.OPEN).get_prompt(self), "Close")


func test_locked_door_prompt_is_locked() -> void:
	assert_eq(_make_door(Door.State.LOCKED).get_prompt(self), "Locked")


func test_highlight_tints_and_restores() -> void:
	var door := _make_door(Door.State.CLOSED)
	door.set_highlighted(true)
	assert_eq(door.modulate, Interactable.HIGHLIGHT_COLOR)
	door.set_highlighted(false)
	assert_eq(door.modulate, Color.WHITE)
