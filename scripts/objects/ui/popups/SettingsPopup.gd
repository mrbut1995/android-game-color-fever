extends BasePopup
class_name SettingsPopup
## Popup Settings (mockup SG): hộp thoại giữa màn, mascot ló lên trên. Bốn nút tròn bật/tắt (Music, Effects, Vibrate, Hints),
## ô Language (bấm để đổi), ô Theme + hàng chọn nhanh theme, thẻ Remove Ads, Credits và Restore purchases.
## `close()` chạy animation tắt rồi mới đóng thật; mọi thay đổi lưu khi đóng.
##
## Scene contract
## Exports:  close_on_click_outside (inherited)
## Emits:    closed (inherited)
## Handlers wired in scene: _on_music_button_toggled, _on_sfx_button_toggled, _on_vibration_button_toggled, _on_hints_button_toggled, _on_language_button_pressed, _on_theme_button_pressed, _on_ads_button_pressed, _on_credits_button_pressed, _on_restore_button_pressed, _on_close_button_pressed, _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): Billing.purchase_succeeded / purchase_failed / restore_finished

const DEFAULT_VERSION: String = "0.1.0"
const TEXT_ON: String = "ON"
const TEXT_OFF: String = "OFF"
const COLOR_STATE_ON: Color = Color(0.1843, 0.6588, 0.4, 1)
const COLOR_STATE_OFF: Color = Color(0.7255, 0.6392, 0.6902, 1)
const COLOR_NAME_ON: Color = Color(0.8784, 0.2706, 0.4824, 1)
const COLOR_NAME_OFF: Color = Color(0.7255, 0.6392, 0.6902, 1)
const TEXT_ADS_TITLE: String = "Remove Ads"
const TEXT_ADS_SUB: String = "One-time purchase"
const TEXT_ADS_DONE_TITLE: String = "Ads removed"
const TEXT_ADS_DONE_SUB: String = "Thank you!"
const TEXT_ADS_OWNED: String = "OWNED"
const TEXT_STORE_UNAVAILABLE: String = "Store isn't available yet"
const TEXT_RESTORED: String = "Purchases restored"
const TEXT_NOTHING_TO_RESTORE: String = "Nothing to restore"
const MASCOT_CODE: int = BlockCodes.YELLOW

var _shown: bool = false
var _hiding: bool = false
var _hide_done: bool = false

@onready var _music_button: Button = %MusicButton
@onready var _sfx_button: Button = %SfxButton
@onready var _vibration_button: Button = %VibrationButton
@onready var _hints_button: Button = %HintsButton
@onready var _music_name: Label = %MusicName
@onready var _music_state: Label = %MusicState
@onready var _sfx_name: Label = %SfxName
@onready var _sfx_state: Label = %SfxState
@onready var _vibration_name: Label = %VibrationName
@onready var _vibration_state: Label = %VibrationState
@onready var _hints_name: Label = %HintsName
@onready var _hints_state: Label = %HintsState
@onready var _language_value: Label = %LanguageValue
@onready var _theme_value: Label = %ThemeValue
@onready var _theme_buttons: Control = %ThemeRow
@onready var _ads_button: Button = %AdsButton
@onready var _ads_title: Label = %AdsTitle
@onready var _ads_sub: Label = %AdsSub
@onready var _ads_price: Label = %AdsPrice
@onready var _status_label: Label = %StatusLabel
@onready var _version_label: Label = %VersionLabel
@onready var _mascot: BlockCell = %Mascot
@onready var _anim: SettingsPopupAnimationController = %AnimationController

func _on_popup_ready() -> void:
	var data: SettingsData = SettingsManager.data
	_music_button.set_pressed_no_signal(data.music_enabled)
	_sfx_button.set_pressed_no_signal(data.sfx_enabled)
	_vibration_button.set_pressed_no_signal(data.haptic_enabled)
	_hints_button.set_pressed_no_signal(data.hints_enabled)
	_refresh_toggle_labels()
	_refresh_language()
	_refresh_theme()
	_refresh_ads()
	_status_label.text = ""
	var version: String = str(ProjectSettings.get_setting("application/config/version", DEFAULT_VERSION))
	_version_label.text = "v%s" % (version if not version.is_empty() else DEFAULT_VERSION)
	_mascot.set_code(MASCOT_CODE)
	_mascot.set_mood(BlockCell.Mood.HAPPY)
	Billing.purchase_succeeded.connect(_on_billing_purchase_succeeded)  # code-connect: model
	Billing.purchase_failed.connect(_on_billing_purchase_failed)  # code-connect: model
	Billing.restore_finished.connect(_on_billing_restore_finished)  # code-connect: model
	_set_buttons_locked(true)
	_anim.play_show()

## Tắt có animation: bỏ qua khi chưa hiện xong hoặc đang tắt; xong animation thì đóng thật.
func close() -> void:
	if _hide_done:
		super.close()
		return
	if not _shown or _hiding:
		return
	_hiding = true
	_set_buttons_locked(true)
	_anim.play_hide()

func _on_close() -> void:
	SettingsManager.save_settings()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_show(animation_name):
		_shown = true
		_set_buttons_locked(false)
		_anim.play_idle()
	elif _anim.is_hide(animation_name):
		_hide_done = true
		close()

func _set_buttons_locked(locked: bool) -> void:
	for button in find_children("*", "Button", true, false):
		lock_button(button as Button, locked)

func _commit() -> void:
	SettingsManager.apply()
	_refresh_toggle_labels()

func _on_music_button_toggled(pressed: bool) -> void:
	SettingsManager.data.music_enabled = pressed
	_commit()

func _on_sfx_button_toggled(pressed: bool) -> void:
	SettingsManager.data.sfx_enabled = pressed
	_commit()

func _on_vibration_button_toggled(pressed: bool) -> void:
	SettingsManager.data.haptic_enabled = pressed
	_commit()
	SettingsManager.vibrate()

func _on_hints_button_toggled(pressed: bool) -> void:
	SettingsManager.data.hints_enabled = pressed
	_commit()

## Mỗi nút tròn có nhãn tên (đổi màu) và nhãn ON/OFF bên dưới.
func _refresh_toggle_labels() -> void:
	_paint_toggle(_music_button.button_pressed, _music_name, _music_state)
	_paint_toggle(_sfx_button.button_pressed, _sfx_name, _sfx_state)
	_paint_toggle(_vibration_button.button_pressed, _vibration_name, _vibration_state)
	_paint_toggle(_hints_button.button_pressed, _hints_name, _hints_state)

func _paint_toggle(on: bool, name_label: Label, state_label: Label) -> void:
	name_label.self_modulate = ThemeCatalog.current(COLOR_NAME_ON) if on else COLOR_NAME_OFF
	state_label.text = TEXT_ON if on else TEXT_OFF
	state_label.self_modulate = COLOR_STATE_ON if on else COLOR_STATE_OFF

func _on_language_button_pressed() -> void:
	var popup: LanguagePopup = PopupManager.open(PopupIds.LANGUAGE) as LanguagePopup
	if popup != null:
		popup.closed.connect(_refresh_language)  # code-connect: runtime

func _refresh_language() -> void:
	_language_value.text = str(LanguageCatalog.NAMES.get(SettingsManager.data.language, SettingsManager.data.language))

func _on_theme_button_pressed(theme_id: StringName) -> void:
	SettingsManager.data.theme_id = String(theme_id)
	SettingsManager.apply()
	_refresh_theme()

func _refresh_theme() -> void:
	var id: StringName = StringName(SettingsManager.data.theme_id)
	_theme_value.text = ThemeCatalog.display_name(id)
	for button in _theme_buttons.get_children():
		(button as Button).set_pressed_no_signal(StringName(button.name.trim_prefix("Theme").to_lower()) == id)

func _on_ads_button_pressed() -> void:
	if Billing.is_ads_removed():
		return
	_status_label.text = ""
	Billing.request_remove_ads()

func _refresh_ads() -> void:
	var owned: bool = Billing.is_ads_removed()
	_ads_title.text = TEXT_ADS_DONE_TITLE if owned else TEXT_ADS_TITLE
	_ads_sub.text = TEXT_ADS_DONE_SUB if owned else TEXT_ADS_SUB
	_ads_price.text = TEXT_ADS_OWNED if owned else Billing.PRICE_TEXT

func _on_billing_purchase_succeeded() -> void:
	_refresh_ads()

func _on_billing_purchase_failed(_reason: StringName) -> void:
	_status_label.text = TEXT_STORE_UNAVAILABLE

func _on_restore_button_pressed() -> void:
	_status_label.text = ""
	Billing.restore()

func _on_billing_restore_finished(found: bool) -> void:
	_refresh_ads()
	_status_label.text = TEXT_RESTORED if found else TEXT_NOTHING_TO_RESTORE

## Credits là màn riêng: lưu rồi chuyển luôn (popup bị gỡ cùng scene cũ).
func _on_credits_button_pressed() -> void:
	SettingsManager.save_settings()
	SceneManager.change_scene(SceneIds.CREDITS)

func _on_close_button_pressed() -> void:
	close()
