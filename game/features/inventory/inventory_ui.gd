class_name InventoryUI
extends CanvasLayer

const OPEN_SOUND: AudioStream = preload("res://assets/audio/sfx/inventory_open.wav")
const CLOSE_SOUND: AudioStream = preload("res://assets/audio/sfx/inventory_close.wav")

## Plays the open and close sounds. It lives here rather than in AudioManager because
## opening the inventory pauses the game, and only this UI keeps running while paused.
var _sfx_player := AudioStreamPlayer.new()

@onready var _screen: InventoryScreen = %InventoryScreen
@onready var _button: Button = %InventoryButton


func _ready() -> void:
	_sfx_player.name = "SfxPlayer"
	_sfx_player.bus = &"SFX"
	add_child(_sfx_player)
	_screen.hide()
	_button.pressed.connect(_screen.toggle)
	_screen.opened.connect(_on_screen_opened)
	_screen.closed.connect(_on_screen_closed)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		_screen.toggle()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") and _screen.visible:
		_screen.close()
		get_viewport().set_input_as_handled()


func set_inventory(inventory: Inventory) -> void:
	_screen.set_inventory(inventory)


func set_document_log(document_log: DocumentLog) -> void:
	_screen.set_document_log(document_log)


func _on_screen_opened() -> void:
	_button.hide()
	get_tree().paused = true
	_play_sound(OPEN_SOUND)


func _on_screen_closed() -> void:
	_button.show()
	get_tree().paused = false
	_play_sound(CLOSE_SOUND)


func _play_sound(sound: AudioStream) -> void:
	_sfx_player.stream = sound
	_sfx_player.play()
