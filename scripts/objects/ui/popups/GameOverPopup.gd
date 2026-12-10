extends BasePopup
class_name GameOverPopup
## Popup Game Over (mockup GB): màn hồng che bàn cờ, mascot, điểm bằng thẻ khối, 3 cột chỉ số, Play Again / Share / Home.
## Phá kỷ lục: mascot vui yellow đội vương miện, ruy-băng NEW BEST!, pháo giấy, "+N so với kỷ lục cũ", chỉ số TURNS/COMBO/PREV BEST.
## Không phá kỷ lục: mascot chóng mặt (màu ngẫu nhiên), chip "N to beat your best", chỉ số BEST/TURNS/COMBO.
## Hiện bằng animation TB (iris mở từ giữa bàn cờ, các hàng trượt vào luân phiên, điểm chạy số, pháo giấy); tắt bằng iris khép.
## Dùng qua PopupManager.show_game_over().
##
## Scene contract
## Exports:  close_on_click_outside (inherited), star_icon, turns_icon, combo_icon
## Emits:    chosen, closed (inherited)
## Handlers wired in scene: _on_play_again_button_pressed, _on_home_button_pressed, _on_share_button_pressed, _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal chosen(action: StringName)

const ACTION_PLAY_AGAIN: StringName = &"play_again"
const ACTION_HOME: StringName = &"home"
## Màu khối mascot ngẫu nhiên trong dải màu thường (không gồm trắng/đen).
const MASCOT_FIRST_CODE: int = BlockCodes.RED
const MASCOT_LAST_CODE: int = BlockCodes.GREEN

@export var star_icon: Texture2D
@export var turns_icon: Texture2D
@export var combo_icon: Texture2D

var _answered: bool = false
var _share_text: String = ""
var _score: int = 0
## Đã hiện xong (bấm được) / đang chạy animation tắt / animation tắt đã xong.
var _shown: bool = false
var _hiding: bool = false
var _hide_done: bool = false
## Tiến độ chạy số điểm 0..1 (do animation điều khiển).
var roll_progress: float = 1.0:
	set = set_roll_progress

@onready var _digits: DigitRow = %Digits
@onready var _mascot: BlockCell = %Mascot
@onready var _crown: TextureRect = %Crown
@onready var _ribbon: PanelContainer = %Ribbon
@onready var _hint_chip: PanelContainer = %HintChip
@onready var _hint_label: Label = %HintLabel
@onready var _gain_label: Label = %GainLabel
@onready var _stat_a: StatColumn = %StatA
@onready var _stat_b: StatColumn = %StatB
@onready var _stat_c: StatColumn = %StatC
@onready var _confetti: CPUParticles2D = %Confetti
@onready var _anim: GameOverPopupAnimationController = %AnimationController
@onready var _buttons: Array[Button] = [%PlayAgainButton, %ShareButton, %HomeButton]

func _on_popup_ready() -> void:
	_set_buttons_disabled(true)
	_anim.play_show()

func set_roll_progress(value: float) -> void:
	roll_progress = clampf(value, 0.0, 1.0)
	if is_node_ready():
		_digits.set_value(roundi(_score * roll_progress))

## Phát pháo giấy (animation gọi đúng lúc ruy-băng đã vào); chỉ khi phá kỷ lục.
func _emit_confetti() -> void:
	if _ribbon.visible:
		_confetti.restart()
		_confetti.emitting = true

## Tắt có animation; nếu chưa hiện xong thì đóng ngay không animation.
func close() -> void:
	if _hide_done or not _shown:
		super.close()
		return
	if _hiding:
		return
	_hiding = true
	_set_buttons_disabled(true)
	_anim.play_hide()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_show(animation_name):
		_shown = true
		_set_buttons_disabled(false)
	elif _anim.is_hide(animation_name):
		_hide_done = true
		close()

func _set_buttons_disabled(disabled: bool) -> void:
	for button in _buttons:
		lock_button(button, disabled)

func setup(summary: RunSummary) -> void:
	_score = summary.score
	_digits.set_value(roundi(_score * roll_progress))
	var new_best: bool = summary.is_new_best
	_crown.visible = new_best
	_ribbon.visible = new_best
	_gain_label.visible = new_best
	_hint_chip.visible = not new_best
	var combo_text: String = "×%.1f" % summary.best_multiplier
	if new_best:
		_mascot.set_code(BlockCodes.YELLOW)
		_mascot.set_mood(BlockCell.Mood.HAPPY)
		_gain_label.text = tr("+%s over your old best") % NumberFormat.with_commas(summary.gain_over_previous())
		_stat_a.set_values("TURNS", str(summary.turns), turns_icon)
		_stat_b.set_values("COMBO", combo_text, combo_icon)
		_stat_c.set_values("PREV BEST", NumberFormat.with_commas(summary.previous_best), star_icon)
	else:
		_mascot.set_code(randi_range(MASCOT_FIRST_CODE, MASCOT_LAST_CODE))
		_mascot.set_mood(BlockCell.Mood.DIZZY)
		_hint_label.text = tr("%s to beat your best") % NumberFormat.with_commas(summary.gap_to_best())
		_stat_a.set_values("BEST", NumberFormat.with_commas(summary.best), star_icon)
		_stat_b.set_values("TURNS", str(summary.turns), turns_icon)
		_stat_c.set_values("COMBO", combo_text, combo_icon)
	_share_text = summary.share_text()

## Đóng bằng ui_cancel = về Home.
func _on_close() -> void:
	if not _answered:
		chosen.emit(ACTION_HOME)

func _on_play_again_button_pressed() -> void:
	_choose(ACTION_PLAY_AGAIN)

func _on_home_button_pressed() -> void:
	_choose(ACTION_HOME)

## Chép câu khoe điểm vào clipboard (chưa có SDK chia sẻ).
func _on_share_button_pressed() -> void:
	DisplayServer.clipboard_set(_share_text)

func _choose(action: StringName) -> void:
	_answered = true
	chosen.emit(action)
	close()
