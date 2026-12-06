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
## Màn Settings: nhạc nền / hiệu ứng tắt bật riêng, hint tay, ngôn ngữ (mã locale), theme (id trong ThemeCatalog).
var music_enabled: bool = true
var sfx_enabled: bool = true
var hints_enabled: bool = true
var language: String = "en"
var theme_id: String = "candy"

func to_dict() -> Dictionary:
	return {
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"fullscreen": fullscreen,
		"sound_enabled": sound_enabled,
		"haptic_enabled": haptic_enabled,
		"music_enabled": music_enabled,
		"sfx_enabled": sfx_enabled,
		"hints_enabled": hints_enabled,
		"language": language,
		"theme_id": theme_id,
	}

func from_dict(data: Dictionary) -> void:
	master_volume = float(data.get("master_volume", master_volume))
	music_volume = float(data.get("music_volume", music_volume))
	sfx_volume = float(data.get("sfx_volume", sfx_volume))
	fullscreen = bool(data.get("fullscreen", fullscreen))
	sound_enabled = bool(data.get("sound_enabled", sound_enabled))
	haptic_enabled = bool(data.get("haptic_enabled", haptic_enabled))
	music_enabled = bool(data.get("music_enabled", music_enabled))
	sfx_enabled = bool(data.get("sfx_enabled", sfx_enabled))
	hints_enabled = bool(data.get("hints_enabled", hints_enabled))
	language = str(data.get("language", language))
	theme_id = str(data.get("theme_id", theme_id))
