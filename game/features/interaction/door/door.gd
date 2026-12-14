class_name Door
extends Interactable
## A door with three states. Rules live here; visuals react to state_changed.

signal state_changed(new_state: State)

enum State { CLOSED, OPEN, LOCKED }

@export var initial_state: State = State.CLOSED
@export var blocker_shape: CollisionShape2D

var state: State = State.CLOSED


func _ready() -> void:
	super()
	state = initial_state
	state_changed.connect(_update_blocker)
	state_changed.emit(state)


func interact(by: Node) -> void:
	super(by)
	match state:
		State.CLOSED:
			_set_state(State.OPEN)
		State.OPEN:
			_set_state(State.CLOSED)
		State.LOCKED:
			pass


func lock() -> void:
	if state == State.CLOSED:
		_set_state(State.LOCKED)


func unlock() -> void:
	if state == State.LOCKED:
		_set_state(State.CLOSED)


func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	state_changed.emit(state)


func _update_blocker(new_state: State) -> void:
	if blocker_shape == null:
		return
	blocker_shape.set_deferred("disabled", new_state == State.OPEN)


func get_prompt(_by: Node) -> String:
	match state:
		State.CLOSED:
			return "Open"
		State.OPEN:
			return "Close"
		_:
			return "Locked"
