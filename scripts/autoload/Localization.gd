extends Node
## Nạp bản dịch vào TranslationServer. Khoá = câu tiếng Anh gốc (Label/Button tự dịch khi text trùng khoá);
## chuỗi có định dạng thì viết tr("Top %d%%") % n. Thiếu bản dịch -> hiện tiếng Anh.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

const TRANSLATIONS_DIR: String = "res://data/translations/"
const REGION_SEPARATOR: String = "_"
const TRADITIONAL_REGIONS: PackedStringArray = ["TW", "HK", "MO"]
const TRADITIONAL_SCRIPT: String = "Hant"
## Mã hệ thống khác mã của game.
const ALIASES: Dictionary = {"tl": "fil", "in": "id", "pt": "pt_BR", "nb": "sv", "zh": "zh_CN"}

func _ready() -> void:
	for code in LanguageCatalog.NAMES.keys():
		if code != LanguageCatalog.SOURCE:
			_load_language(str(code))

func _load_language(code: String) -> void:
	var file: FileAccess = FileAccess.open(TRANSLATIONS_DIR + code + ".json", FileAccess.READ)
	if file == null:
		push_warning("Localization: thiếu bản dịch %s" % code)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_warning("Localization: file dịch %s không hợp lệ" % code)
		return
	var translation: Translation = Translation.new()  # EXCEPTION(R2): bảng dịch dựng từ JSON lúc chạy
	translation.locale = code
	for key in (parsed as Dictionary).keys():
		translation.add_message(StringName(str(key)), StringName(str(parsed[key])))
	TranslationServer.add_translation(translation)

## Chọn ngôn ngữ của game gần nhất với locale hệ thống (vd "vi_VN", "zh_Hant_TW", "pt-PT"); không có -> "en".
func match_locale(system_locale: String) -> String:
	var normalized: String = system_locale.replace("-", REGION_SEPARATOR)
	var parts: PackedStringArray = normalized.split(REGION_SEPARATOR)
	if parts.is_empty() or parts[0].is_empty():
		return LanguageCatalog.SOURCE
	var language: String = parts[0].to_lower()
	if language == "zh":
		for part in parts:
			if part == TRADITIONAL_SCRIPT or TRADITIONAL_REGIONS.has(part.to_upper()):
				return "zh_TW"
		return "zh_CN"
	if ALIASES.has(language):
		language = str(ALIASES[language])
	if LanguageCatalog.NAMES.has(language):
		return language
	return LanguageCatalog.SOURCE
