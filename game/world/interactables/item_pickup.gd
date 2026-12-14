class_name ItemPickup
extends Area2D

signal collected(item: ItemData)

@export var item: ItemData
## Optional world sprite, shown at full size. Without it, the item's icon is used.
@export var prop_texture: Texture2D
## Optional sound played when the item is collected.
@export var pickup_sound: AudioStream

var _player_in_range := false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group(&"pickups")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if prop_texture != null:
		_sprite.texture = prop_texture
		_sprite.scale = Vector2.ONE
	elif item != null and item.icon != null:
		_sprite.texture = item.icon


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range and event.is_action_pressed("interact"):
		collect()
		get_viewport().set_input_as_handled()


func is_player_in_range() -> bool:
	return _player_in_range


func collect() -> void:
	if item == null:
		return
	if pickup_sound != null:
		AudioManager.play_sfx(pickup_sound)
	collected.emit(item)
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		_player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		_player_in_range = false
