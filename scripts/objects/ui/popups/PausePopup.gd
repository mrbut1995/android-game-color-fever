extends BasePopup
class_name PausePopup
## Popup Pause (mockup PB + hiệu ứng SB): bàn cờ được che, khối mascot (màu ngẫu nhiên) ngủ, Resume tròn lớn, Home, Restart, công tắc Sound/Rung.
## Hiện bằng vòng tròn mở từ nút Pause; `close()` chạy animation tắt rồi mới đóng thật.
## Dùng qua PopupManager.show_pause(): trả về ACTION_RESUME, ACTION_RESTART hoặc ACTION_HOME.
##
## Scene contract
## Exports:  close_on_click_outside (inherited), sound_on_icon, sound_off_icon, haptic_on_icon, haptic_off_icon
## Emits:    chosen, closed (inherited)
## Handlers wired in scene: _on_resume_timer_timeout, _on_resume_button_pressed, _on_home_button_pressed, _on_restart_button_pressed, _on_sound_button_toggled, _on_haptic_button_toggled, _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal chosen(action: StringName)

const ACTION_RESUME: StringName = &"resume"
const ACTION_RESTART: StringName = &"restart"
const ACTION_HOME: StringName = &"home"
## Màu khối mascot được chọn ngẫu nhiên trong dải màu thường (không gồm trắng/đen).
const MASCOT_FIRST_CODE: int = BlockCodes.RED
const MASCOT_LAST_CODE: int = BlockCodes.GREEN

@export var sound_on_icon: Texture2D
@export var sound_off_icon: Texture2D
@export var haptic_on_icon: Texture2D
@export var haptic_off_icon: Texture2D

var _answered: bool = false
## Đã hiện xong (nút bấm được) / đang chạy animation tắt / animation tắt đã xong.
var _shown: bool = false
var _hiding: bool = false
var _hide_done: bool = false

@onready var _sound_button: Button = %SoundButton
@onready var _haptic_button: Button = %HapticButton
@onready var _resume_button: Button = %ResumeButton
@onready var _restart_button: Button = %RestartButton
@onready var _home_button: Button = %HomeButton
@onready var _anim: PausePopupAnimationController = %AnimationController
@onready var _mascot: BlockCell = %Mascot
@onready var _resume_timer: Timer = %ResumeTimer

func _on_popup_ready() -> void:
	App.set_paused(true)
	var data: SettingsData = SettingsManager.data
	_sound_button.set_pressed_no_signal(data.sound_enabled)
	_haptic_button.set_pressed_no_signal(data.haptic_enabled)
	_refresh_icons()
	_set_buttons_disabled(true)
	_mascot.set_code(randi_range(MASCOT_FIRST_CODE, MASCOT_LAST_CODE))
	_anim.play_show()

## Tắt có animation: bỏ qua khi chưa hiện xong hoặc đang tắt; xong animation thì đóng thật.
func close() -> void:
	if _hide_done:
		super.close()
		return
	if not _shown or _hiding:
		return
	_hiding = true
	_set_buttons_disabled(true)
	_anim.play_hide()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_show(animation_name):
		_shown = true
		_set_buttons_disabled(false)
		_anim.play_sleep()
	elif _anim.is_hide(animation_name):
		_hide_done = true
		close()

func _set_buttons_disabled(disabled: bool) -> void:
	for button in [_resume_button, _home_button, _restart_button, _sound_button, _haptic_button]:
		lock_button(button, disabled)

## Đóng bằng ui_cancel = Resume.
func _on_close() -> void:
	App.set_paused(false)
	SettingsManager.save_settings()
	if not _answered:
		chosen.emit(ACTION_RESUME)

## Resume: khối mascot vui lên trong chốc lát (0.5–1s, chỉnh ở wait_time của ResumeTimer) rồi mới về game.
func _on_resume_button_pressed() -> void:
	if _answered or _hiding:
		return
	_set_buttons_disabled(true)
	_mascot.set_mood(BlockCell.Mood.HAPPY)
	_resume_timer.start()

func _on_resume_timer_timeout() -> void:
	if _answered or _hiding:
		return
	_choose(ACTION_RESUME)

## Home: thả trạng thái pause ngay (scene sắp bị thay nên không chờ animation tắt).
func _on_home_button_pressed() -> void:
	if _answered or _hiding:
		return
	App.set_paused(false)
	_choose(ACTION_HOME)

func _on_restart_button_pressed() -> void:
	_choose(ACTION_RESTART)

func _on_sound_button_toggled(pressed: bool) -> void:
	SettingsManager.data.sound_enabled = pressed
	SettingsManager.apply()
	_refresh_icons()

func _on_haptic_button_toggled(pressed: bool) -> void:
	SettingsManager.data.haptic_enabled = pressed
	_refresh_icons()

func _refresh_icons() -> void:
	_sound_button.icon = sound_on_icon if _sound_button.button_pressed else sound_off_icon
	_haptic_button.icon = haptic_on_icon if _haptic_button.button_pressed else haptic_off_icon

func _choose(action: StringName) -> void:
	_answered = true
	chosen.emit(action)
	close()
