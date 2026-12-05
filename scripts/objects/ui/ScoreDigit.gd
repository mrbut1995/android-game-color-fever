extends PanelContainer
class_name ScoreDigit
## View: một ô chữ số của điểm. Đổi chữ số thì cuộn lên như tay quay đồng hồ cơ và ô nảy bẹp (animation `roll`, mockup SA).
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

## Chưa hiện chữ số nào.
const NO_DIGIT: int = -1
const HALF: float = 0.5

@onready var _label: Label = %Label
@onready var _incoming: Label = %Incoming
@onready var _anim: ScoreDigitAnimationController = %AnimationController

var _digit: int = NO_DIGIT
var _rolling: bool = false

func set_digit(digit: int) -> void:
	if digit == _digit:
		return
	var first_time: bool = _digit == NO_DIGIT
	if _rolling:
		# Đổi tiếp khi còn đang cuộn: chốt ngay chữ số đang đến rồi cuộn tiếp.
		_label.text = str(_digit)
		_anim.reset_pose()
	_digit = digit
	if first_time:
		_label.text = str(digit)
		return
	_incoming.text = str(digit)
	pivot_offset = size * HALF
	_rolling = true
	_anim.play_roll()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_roll(animation_name) and _rolling:
		_rolling = false
		_label.text = str(_digit)
		_anim.reset_pose()
