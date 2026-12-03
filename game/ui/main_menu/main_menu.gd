extends Control

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings/settings.tscn")

var settings: Control


func _ready() -> void:
	$BackgroundMusic.play()
	$CenterContainer/VBoxContainer/HBoxContainer/LoadGameButton.disabled = true
	settings = SETTINGS_SCENE.instantiate()
	add_child(settings)

	settings.hide()
	settings.closed.connect(_on_settings_closed)


func _on_start_button_pressed() -> void:
	AudioManager.button_sfx()
	print("Game Started!")
	get_tree().change_scene_to_file("res://cutscenes/opening/opening_cutscene.tscn")


func _on_settings_button_pressed() -> void:
	AudioManager.button_sfx()
	$CenterContainer.hide()
	settings.show()
	print("Settings Opened!")


func _on_settings_closed() -> void:
	$CenterContainer.show()


func _on_quit_button_pressed() -> void:
	AudioManager.button_sfx()
	get_tree().quit()
