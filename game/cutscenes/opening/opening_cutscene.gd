extends Control

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings/settings.tscn")
const TOTAL_SLIDES: int = 23

var current_slide: int = 1
var settings: Control

@onready var story_image: TextureRect = $StoryImage
@onready var subtitle_controller: PanelContainer = $SubtitleContainer


func _ready() -> void:
	$BackgroundMusic.play()
	settings = SETTINGS_SCENE.instantiate()
	add_child(settings)

	settings.hide()
	settings.closed.connect(_on_settings_closed)

	show_slide()


func show_slide() -> void:
	var image_path = "res://assets/cutscenes/opening/%02d.png" % current_slide
	story_image.texture = load(image_path)

	subtitle_controller.show_subtitle(current_slide)
	update_navigation()


func update_navigation() -> void:
	$BackButton.visible = current_slide > 1
	# $NextButton.visible = current_slide < TOTAL_SLIDES


func next_slide() -> void:
	if current_slide < TOTAL_SLIDES:
		current_slide += 1
		show_slide()
	else:
		finished_cutscene()


func back_slide() -> void:
	if current_slide > 1:
		current_slide -= 1
		show_slide()


func finished_cutscene() -> void:
	print("Cutscene Finished!")
	get_tree().change_scene_to_file("res://world/grid/grid.tscn")


func _on_next_button_pressed() -> void:
	AudioManager.button_sfx()
	next_slide()


func _on_back_button_pressed() -> void:
	AudioManager.button_sfx()
	back_slide()


func _on_skip_button_pressed() -> void:
	AudioManager.button_sfx()
	finished_cutscene()


func _on_settings_button_pressed() -> void:
	AudioManager.button_sfx()
	$SettingsButton.hide()
	$NextButton.hide()
	$SkipButton.hide()
	$BackButton.hide()
	subtitle_controller.hide()
	settings.show()
	print("Settings Opened!")


func _on_settings_closed() -> void:
	$SettingsButton.show()
	$SkipButton.show()
	subtitle_controller.show()
	update_navigation()
