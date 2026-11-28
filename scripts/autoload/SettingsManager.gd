extends Node
## Đọc/ghi/áp dụng cài đặt người chơi.

const SETTINGS_PATH: String = "user://settings.cfg"
## Smallest linear volume passed to linear_to_db (avoids -inf).
const MIN_LINEAR_VOLUME: float = 0.0001

var data: SettingsData = SettingsData.new()

func _ready() -> void:
	load_settings()
	apply()

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	var values: Dictionary = data.to_dict()
	for k in values.keys():
		values[k] = cfg.get_value("settings", k, values[k])
	data.from_dict(values)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	var values: Dictionary = data.to_dict()
	for k in values.keys():
		cfg.set_value("settings", k, values[k])
	cfg.save(SETTINGS_PATH)

func apply() -> void:
	_set_bus_volume(&"Master", data.master_volume)
	var master_index: int = AudioServer.get_bus_index(&"Master")
	if master_index != -1:
		AudioServer.set_bus_mute(master_index, not data.sound_enabled)
	_set_bus_volume(&"Music", data.music_volume)
	_set_bus_volume(&"SFX", data.sfx_volume)
	if data.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	EventBus.settings_changed.emit()

func _set_bus_volume(bus_name: StringName, linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, MIN_LINEAR_VOLUME)))
