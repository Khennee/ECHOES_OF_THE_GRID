extends PanelContainer

const TYPING_SPEED: float = 0.04

@export_file("*.json") var subtitle_path: String

var subtitles: Array = []
var subtitle_tween: Tween

@onready var subtitle_label: Label = $MarginContainer/SubtitleLabel


func _ready() -> void:
	load_subtitles()


func load_subtitles() -> void:
	var file := FileAccess.open(subtitle_path, FileAccess.READ)

	if file == null:
		push_error("Failed to load subtitles.")
		return

	var data = JSON.parse_string(file.get_as_text())

	if data is Array:
		subtitles = data
	else:
		push_error("Invalid subtitle data.")


func show_subtitle(slide: int) -> void:
	var index: int = slide - 1

	if index >= 0 and index < subtitles.size():
		subtitle_label.text = subtitles[index]
	else:
		subtitle_label.text = ""

	animate_subtitle()


func animate_subtitle() -> void:
	if subtitle_tween != null:
		subtitle_tween.kill()

	subtitle_label.visible_characters = 0

	var count: int = subtitle_label.get_total_character_count()

	if count == 0:
		return

	subtitle_tween = create_tween()
	subtitle_tween.tween_property(subtitle_label, "visible_characters", count, count * TYPING_SPEED)
