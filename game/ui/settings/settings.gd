extends Control

signal closed

@onready var master_slider: HSlider = $SettingsContainer/VBoxContainer/MasterVolumeSlider
@onready var music_slider: HSlider = $SettingsContainer/VBoxContainer/MusicSlider
@onready var sfx_slider: HSlider = $SettingsContainer/VBoxContainer/SFXSlider


func _ready() -> void:
	master_slider.set_value_no_signal(AudioManager.get_volume("Master"))
	music_slider.set_value_no_signal(AudioManager.get_volume("Music"))
	sfx_slider.set_value_no_signal(AudioManager.get_volume("SFX"))


func _on_master_volume_slider_value_changed(value: float) -> void:
	print("Master Volume: ", value)
	AudioManager.set_volume("Master", value)


func _on_music_slider_value_changed(value: float) -> void:
	print("Music Volume: ", value)
	AudioManager.set_volume("Music", value)


func _on_sfx_slider_value_changed(value: float) -> void:
	print("SFX Volume: ", value)
	AudioManager.set_volume("SFX", value)


func _on_close_settings_button_pressed() -> void:
	AudioManager.button_sfx()
	AudioManager.save_settings()
	hide()
	closed.emit()
