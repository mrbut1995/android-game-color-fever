extends Resource
class_name SettingsData
## Dữ liệu cài đặt người chơi (âm lượng dạng tuyến tính 0..1).

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0
var fullscreen: bool = false
## Công tắc nhanh trong popup Pause: tắt/bật toàn bộ âm thanh, bật/tắt rung.
var sound_enabled: bool = true
var haptic_enabled: bool = true

func to_dict() -> Dictionary:
	return {
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"fullscreen": fullscreen,
		"sound_enabled": sound_enabled,
		"haptic_enabled": haptic_enabled,
	}

func from_dict(data: Dictionary) -> void:
	master_volume = float(data.get("master_volume", master_volume))
	music_volume = float(data.get("music_volume", music_volume))
	sfx_volume = float(data.get("sfx_volume", sfx_volume))
	fullscreen = bool(data.get("fullscreen", fullscreen))
	sound_enabled = bool(data.get("sound_enabled", sound_enabled))
	haptic_enabled = bool(data.get("haptic_enabled", haptic_enabled))
