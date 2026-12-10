extends TestCase
## Đa ngôn ngữ: danh mục >= 24 ngôn ngữ, mỗi ngôn ngữ có file dịch đủ khoá, chọn ngôn ngữ theo locale hệ thống, popup chọn ngôn ngữ.

const MIN_LANGUAGES: int = 24
const TRANSLATIONS_DIR: String = "res://data/translations/"
const SAMPLE_KEY: String = "Back"

var _saved_locale: String = ""

func before_each() -> void:
	_saved_locale = TranslationServer.get_locale()

func after_each() -> void:
	TranslationServer.set_locale(_saved_locale)

func test_catalog_has_at_least_24_languages_including_required_ones() -> void:
	assert_true(LanguageCatalog.NAMES.size() >= MIN_LANGUAGES)
	for code in ["en", "vi", "ja", "ko", "zh_CN", "zh_TW", "th", "id", "fil", "fr", "de"]:
		assert_true(LanguageCatalog.NAMES.has(code), "thiếu ngôn ngữ %s" % code)

func test_every_language_file_has_the_same_keys_as_vietnamese() -> void:
	var reference: Dictionary = _read(LanguageCatalog.NAMES.keys()[1])
	assert_true(reference.size() > 0)
	for code in LanguageCatalog.NAMES.keys():
		if code == LanguageCatalog.SOURCE:
			continue
		var table: Dictionary = _read(str(code))
		for key in reference.keys():
			assert_true(table.has(key) and not str(table[key]).is_empty(), "%s thiếu khoá '%s'" % [code, key])

func test_locale_switch_translates_labels_and_formats() -> void:
	TranslationServer.set_locale("de")
	assert_eq(tr(SAMPLE_KEY), "Zurück")
	assert_eq(tr("TAP TO PLAY"), "TIPPEN ZUM SPIELEN")
	TranslationServer.set_locale("ja")
	assert_eq(tr(SAMPLE_KEY), "戻る")
	assert_eq(tr("Lv %d") % 3, "Lv 3")
	TranslationServer.set_locale("en")
	assert_eq(tr(SAMPLE_KEY), SAMPLE_KEY)

func test_match_locale_maps_system_locales() -> void:
	assert_eq(Localization.match_locale("vi_VN"), "vi")
	assert_eq(Localization.match_locale("zh_TW"), "zh_TW")
	assert_eq(Localization.match_locale("zh-Hant-HK"), "zh_TW")
	assert_eq(Localization.match_locale("zh_CN"), "zh_CN")
	assert_eq(Localization.match_locale("pt_PT"), "pt_BR")
	assert_eq(Localization.match_locale("tl_PH"), "fil")
	assert_eq(Localization.match_locale("fr_CA"), "fr")
	assert_eq(Localization.match_locale("xx_YY"), "en")
	assert_eq(Localization.match_locale(""), "en")

func test_language_wheel_lists_every_language_and_confirm_applies_choice() -> void:
	var popup: LanguagePopup = instantiate_scene("res://scenes/objects/ui/popups/language_popup.tscn") as LanguagePopup
	add_to_tree(popup)
	await await_frames(3)
	var rows: int = 0
	for child in popup.get_node("%List").get_children():
		if child is Button:
			rows += 1
	assert_eq(rows, LanguageCatalog.NAMES.size())
	var saved: String = SettingsManager.data.language
	popup._on_language_row_pressed("fr")
	popup._on_confirm_button_pressed()
	assert_eq(SettingsManager.data.language, "fr")
	assert_eq(TranslationServer.get_locale(), "fr")
	SettingsManager.data.language = saved
	SettingsManager.apply()

func _read(code: String) -> Dictionary:
	var file: FileAccess = FileAccess.open(TRANSLATIONS_DIR + code + ".json", FileAccess.READ)
	assert_not_null(file)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed as Dictionary if parsed is Dictionary else {}
