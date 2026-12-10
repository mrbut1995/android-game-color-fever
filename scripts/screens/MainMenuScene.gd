extends BaseScene
class_name MainMenuScene
## Màn hình chính (mockup MD): logo khối chữ, khối lơ lửng, nút Play tròn, BEST, âm thanh, cài đặt.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_play_button_pressed, _on_sound_button_pressed, _on_settings_button_pressed, _on_best_button_pressed, _on_best_button_down, _on_best_button_up
## Subscribes in code (EventBus/Model): EventBus.settings_changed

## Mã màu của 10 khối lơ lửng, theo thứ tự node Floater0..9.
const FLOATER_CODES: PackedInt32Array = [1, 2, 4, 6, 3, 5, 2, 1, 4, 6]
## Mỗi nhóm chữ số dài bấy nhiêu khi in điểm BEST (3,120).
const DIGIT_GROUP: int = 3
## Ô BEST khi đang nhấn: nhỏ lại và tối hơn một chút, thả ra thì bật về.
const BEST_PRESS_SCALE: float = 0.94
const BEST_PRESS_TINT: Color = Color(0.9, 0.82, 0.88, 1.0)

@export var sound_on_icon: Texture2D
@export var sound_off_icon: Texture2D

@onready var _floaters: Control = %Floaters
@onready var _best_value: Label = %BestValue
@onready var _best_pill: Panel = %BestPill
@onready var _sound_button: Button = %SoundButton
@onready var _anim: MainMenuAnimationController = %AnimationController

func _on_scene_ready() -> void:
	SaveManager.load_profile()
	var index: int = 0
	for floater in _floaters.get_children():
		(floater as BlockCell).set_code(FLOATER_CODES[index % FLOATER_CODES.size()])
		index += 1
	_best_value.text = format_score(SaveManager.profile.best_score)
	EventBus.settings_changed.connect(_refresh_sound_icon)  # code-connect: EventBus
	_refresh_sound_icon()
	_anim.play_idle()

## 3120 -> "3,120".
static func format_score(value: int) -> String:
	var digits: String = str(maxi(value, 0))
	var out: String = ""
	var count: int = 0
	for i in range(digits.length() - 1, -1, -1):
		if count > 0 and count % DIGIT_GROUP == 0:
			out = "," + out
		out = digits[i] + out
		count += 1
	return out

func _refresh_sound_icon() -> void:
	_sound_button.icon = sound_on_icon if SettingsManager.data.sound_enabled else sound_off_icon

func _on_play_button_pressed() -> void:
	SceneManager.change_scene(SceneIds.BLOCK_GAME)

func _on_sound_button_pressed() -> void:
	SettingsManager.data.sound_enabled = not SettingsManager.data.sound_enabled
	SettingsManager.apply()
	SettingsManager.save_settings()

func _on_settings_button_pressed() -> void:
	PopupManager.open(PopupIds.SETTINGS)

## Chạm vào ô BEST: mở màn Ranking.
func _on_best_button_pressed() -> void:
	SceneManager.change_scene(SceneIds.RANKING)

func _on_best_button_down() -> void:
	_animate_best_pill(Vector2.ONE * BEST_PRESS_SCALE, BEST_PRESS_TINT)

func _on_best_button_up() -> void:
	_animate_best_pill(Vector2.ONE, Color.WHITE)

func _animate_best_pill(target_scale: Vector2, target_tint: Color) -> void:
	_best_pill.scale = target_scale
	_best_pill.modulate = target_tint
