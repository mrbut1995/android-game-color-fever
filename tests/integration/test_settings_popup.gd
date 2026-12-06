extends TestCase
## Popup Settings (SG): các nút tròn ghi vào SettingsData, đổi ngôn ngữ/theme, mua Remove Ads, tắt có animation.

const SHOW_ADVANCE: float = 0.6
const HIDE_ADVANCE: float = 0.5

var _saved: Dictionary = {}
var _saved_ads: bool = false

func before_each() -> void:
	_saved = SettingsManager.data.to_dict()
	_saved_ads = SaveManager.profile.ads_removed

func after_each() -> void:
	SettingsManager.data.from_dict(_saved)
	SettingsManager.apply()
	SaveManager.profile.ads_removed = _saved_ads

func _spawn() -> SettingsPopup:
	var node: Node = instantiate_scene("res://scenes/objects/ui/popups/settings_popup.tscn")
	add_to_tree(node)
	await await_frames(1)
	return node as SettingsPopup

func _player(popup: SettingsPopup) -> AnimationPlayer:
	return popup.get_node("%AnimationPlayer") as AnimationPlayer

func _finish_show(popup: SettingsPopup) -> void:
	_player(popup).advance(SHOW_ADVANCE)
	await await_frames(1)

func test_toggles_start_from_settings_and_write_back() -> void:
	SettingsManager.data.music_enabled = false
	var popup: SettingsPopup = await _spawn()
	await _finish_show(popup)
	var music: Button = popup.get_node("%MusicButton") as Button
	assert_false(music.button_pressed)
	music.button_pressed = true
	assert_true(SettingsManager.data.music_enabled)
	(popup.get_node("%SfxButton") as Button).button_pressed = false
	assert_false(SettingsManager.data.sfx_enabled)
	(popup.get_node("%VibrationButton") as Button).button_pressed = false
	assert_false(SettingsManager.data.haptic_enabled)
	(popup.get_node("%HintsButton") as Button).button_pressed = false
	assert_false(SettingsManager.data.hints_enabled)
	assert_eq((popup.get_node("%HintsState") as Label).text, SettingsPopup.TEXT_OFF)
	popup.free()

func test_language_button_cycles_through_languages() -> void:
	SettingsManager.data.language = "en"
	var popup: SettingsPopup = await _spawn()
	await _finish_show(popup)
	(popup.get_node("%LanguageButton") as Button).pressed.emit()
	assert_eq(SettingsManager.data.language, "vi")
	assert_eq((popup.get_node("%LanguageValue") as Label).text, "Tiếng Việt")
	(popup.get_node("%LanguageButton") as Button).pressed.emit()
	assert_eq(SettingsManager.data.language, "en")
	popup.free()

func test_theme_button_sets_theme() -> void:
	var popup: SettingsPopup = await _spawn()
	await _finish_show(popup)
	(popup.get_node("%ThemeRow/ThemeNight") as Button).pressed.emit()
	assert_eq(SettingsManager.data.theme_id, "night")
	assert_eq((popup.get_node("%ThemeValue") as Label).text, "Night")
	popup.free()

func test_remove_ads_purchase_in_debug_marks_owned() -> void:
	SaveManager.profile.ads_removed = false
	var popup: SettingsPopup = await _spawn()
	await _finish_show(popup)
	(popup.get_node("%AdsButton") as Button).pressed.emit()
	if OS.is_debug_build():
		assert_true(SaveManager.profile.ads_removed)
		assert_eq((popup.get_node("%AdsTitle") as Label).text, SettingsPopup.TEXT_ADS_DONE_TITLE)
	else:
		assert_eq((popup.get_node("%StatusLabel") as Label).text, SettingsPopup.TEXT_STORE_UNAVAILABLE)
	popup.free()

func test_buttons_locked_until_shown_and_close_waits_for_hide() -> void:
	var popup: SettingsPopup = await _spawn()
	assert_true(BasePopup.is_button_locked(popup.get_node("%MusicButton") as Button))
	popup.close()
	assert_true(is_instance_valid(popup))
	await _finish_show(popup)
	assert_false(BasePopup.is_button_locked(popup.get_node("%MusicButton") as Button))
	popup.close()
	_player(popup).advance(HIDE_ADVANCE)
	await await_frames(2)
	assert_false(is_instance_valid(popup))
