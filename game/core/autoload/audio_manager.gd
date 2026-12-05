extends Node

const BUTTON_CLICK: AudioStream = preload("res://assets/audio/sfx/button_click.mp3")
const SETTINGS_PATH: String = "user://settings.cfg"

var playback_id: int = 0
var sfx_player: AudioStreamPlayer


func _ready() -> void:
	load_settings()

	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "SFX"
	add_child(sfx_player)


func set_volume(bus_name: String, value: float) -> void:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_linear(bus_index, value)


func get_volume(bus_name: String) -> float:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	return AudioServer.get_bus_volume_linear(bus_index)


func save_settings() -> void:
	var config: ConfigFile = ConfigFile.new()

	config.set_value("audio", "master", get_volume("Master"))
	config.set_value("audio", "music", get_volume("Music"))
	config.set_value("audio", "sfx", get_volume("SFX"))

	var error: Error = config.save(SETTINGS_PATH)

	if error != OK:
		push_error("Failed to save audio settings.")


func load_settings() -> void:
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(SETTINGS_PATH)

	if error != OK:
		set_volume("Master", Globals.DEFAULT_VOLUME)
		set_volume("Music", Globals.DEFAULT_VOLUME)
		set_volume("SFX", Globals.DEFAULT_VOLUME)
		return

	set_volume("Master", config.get_value("audio", "master", Globals.DEFAULT_VOLUME))
	set_volume("Music", config.get_value("audio", "music", Globals.DEFAULT_VOLUME))
	set_volume("SFX", config.get_value("audio", "sfx", Globals.DEFAULT_VOLUME))


func play_sfx(sound: AudioStream, from_position: float = 0.0, duration: float = 0.0) -> void:
	playback_id += 1
	var current_id: int = playback_id

	sfx_player.stream = sound
	sfx_player.play(from_position)

	if duration > 0.0:
		await get_tree().create_timer(duration).timeout

		if current_id == playback_id:
			sfx_player.stop()


func button_sfx() -> void:
	play_sfx(BUTTON_CLICK, 0.3, 0.35)
