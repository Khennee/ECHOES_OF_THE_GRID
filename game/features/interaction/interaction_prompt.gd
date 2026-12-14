class_name InteractionPrompt
extends Node2D
## Shows "[E] <action>" above the currently targeted Interactable.

@export var offset: Vector2 = Vector2(0, -24)

var _detector: InteractionDetector
var _target: Interactable

@onready var _label: Label = $Label


func _ready() -> void:
	top_level = true
	visible = false
	_detector = get_parent() as InteractionDetector
	if _detector != null:
		_detector.target_changed.connect(_on_target_changed)


func _process(_delta: float) -> void:
	if not is_instance_valid(_target):
		visible = false
		return
	global_position = _target.global_position + offset
	_label.text = "[E] %s" % _target.get_prompt(_detector.get_parent())
	visible = true


func _on_target_changed(target: Interactable) -> void:
	_target = target
