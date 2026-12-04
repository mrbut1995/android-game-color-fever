extends BasePopup
class_name RevivePopup
## Popup Revive (mockup RB): màn hồng che bàn cờ, khối mascot buồn, điểm bằng thẻ khối, BEST/TURNS, nút Revive tròn (xem Ad) có vòng đếm ngược;
## hết vòng hoặc bấm No Thanks = từ chối. Bấm Revive thì mascot vui lên một chút rồi mới trả kết quả.
## Hiện/tắt bằng animation RD1 (rơi & nảy); vòng đếm ngược chỉ chạy sau khi hiện xong. Dùng qua PopupManager.show_revive().
##
## Scene contract
## Exports:  close_on_click_outside (inherited), decision_seconds
## Emits:    result, closed (inherited)
## Handlers wired in scene: _on_revive_button_pressed, _on_no_thanks_button_pressed, _on_decision_timer_timeout, _on_revive_timer_timeout, _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal result(revived: bool)

## Màu khối mascot được chọn ngẫu nhiên trong dải màu thường (không gồm trắng/đen).
const MASCOT_FIRST_CODE: int = BlockCodes.RED
const MASCOT_LAST_CODE: int = BlockCodes.GREEN

## Thời gian người chơi được cân nhắc trước khi tự coi là No Thanks (giây).
@export var decision_seconds: float = 5.0

var _answered: bool = false
var _reviving: bool = false
## Đã hiện xong (bấm được) / đang chạy animation tắt / animation tắt đã xong.
var _shown: bool = false
var _hiding: bool = false
var _hide_done: bool = false

@onready var _title_label: Label = %TitleLabel
@onready var _digits: DigitRow = %Digits
@onready var _best_tile: StatTile = %BestTile
@onready var _turns_tile: StatTile = %TurnsTile
@onready var _mascot: BlockCell = %Mascot
@onready var _ring: CountdownRing = %Ring
@onready var _revive_button: Button = %ReviveButton
@onready var _no_thanks_button: Button = %NoThanksButton
@onready var _decision_timer: Timer = %DecisionTimer
@onready var _revive_timer: Timer = %ReviveTimer
@onready var _anim: RevivePopupAnimationController = %AnimationController

func _on_popup_ready() -> void:
	_mascot.set_code(randi_range(MASCOT_FIRST_CODE, MASCOT_LAST_CODE))
	_mascot.set_mood(BlockCell.Mood.SAD)
	_decision_timer.wait_time = decision_seconds
	_revive_button.disabled = true
	_no_thanks_button.disabled = true
	_anim.play_show()

## Tắt có animation; nếu chưa hiện xong thì đóng ngay không animation.
func close() -> void:
	if _hide_done or not _shown:
		super.close()
		return
	if _hiding:
		return
	_hiding = true
	_revive_button.disabled = true
	_no_thanks_button.disabled = true
	_anim.play_hide()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_show(animation_name):
		_shown = true
		_revive_button.disabled = false
		_no_thanks_button.disabled = false
		_decision_timer.start()
	elif _anim.is_hide(animation_name):
		_hide_done = true
		close()

func setup(summary: RunSummary) -> void:
	_title_label.text = summary.title
	_digits.set_value(summary.score)
	_best_tile.set_values("BEST", NumberFormat.with_commas(summary.best), true)
	_turns_tile.set_values("TURNS", str(summary.turns))

func _process(_delta: float) -> void:
	if _shown and not _decision_timer.is_stopped():
		_ring.progress = _decision_timer.time_left / _decision_timer.wait_time

## Đóng bằng ui_cancel = No Thanks.
func _on_close() -> void:
	if not _answered:
		result.emit(false)

func _on_revive_button_pressed() -> void:
	if _answered or _reviving:
		return
	_reviving = true
	_decision_timer.stop()
	_revive_button.disabled = true
	_no_thanks_button.disabled = true
	_mascot.set_mood(BlockCell.Mood.HAPPY)
	_revive_timer.start()

func _on_revive_timer_timeout() -> void:
	_answer(true)

func _on_no_thanks_button_pressed() -> void:
	if _reviving:
		return
	_answer(false)

func _on_decision_timer_timeout() -> void:
	if _reviving:
		return
	_answer(false)

func _answer(revived: bool) -> void:
	if _answered:
		return
	_answered = true
	_decision_timer.stop()
	result.emit(revived)
	close()
