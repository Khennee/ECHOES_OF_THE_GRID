class_name InventoryUI
extends CanvasLayer

@onready var _screen: InventoryScreen = %InventoryScreen
@onready var _button: Button = %InventoryButton


func _ready() -> void:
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


func _on_screen_opened() -> void:
	_button.hide()
	get_tree().paused = true


func _on_screen_closed() -> void:
	_button.show()
	get_tree().paused = false
