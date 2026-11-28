extends PanelContainer
class_name ScoreDigit
## View: một ô chữ số của điểm. Đổi chữ số thì nảy lên (animation `pop`).
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Chưa hiện chữ số nào.
const NO_DIGIT: int = -1
const HALF: float = 0.5

@onready var _label: Label = %Label
@onready var _anim: ScoreDigitAnimationController = %AnimationController

var _digit: int = NO_DIGIT

func set_digit(digit: int) -> void:
	if digit == _digit:
		return
	var first_time: bool = _digit == NO_DIGIT
	_digit = digit
	_label.text = str(digit)
	_label.pivot_offset = _label.size * HALF
	if not first_time:
		_anim.play_pop()
