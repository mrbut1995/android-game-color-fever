extends Control
class_name TimeSegment
## View: một đoạn của thanh đếm ngược. Đoạn còn thời gian có màu `fill_color` (`urgent_color` khi sắp hết giờ), đoạn đã hết có màu `empty_color`.
## Đoạn vừa cạn phồng lên rồi xẹp (animation `drain`); đoạn cuối khi sắp hết giờ đập nhịp (animation `warn`).
##
## Scene contract
## Exports:  fill_color, empty_color, urgent_color
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

const HALF: float = 0.5

@export var fill_color: Color = Color.WHITE
@export var empty_color: Color = Color(0.95, 0.85, 0.9, 1.0)
@export var urgent_color: Color = Color(0.8784, 0.2706, 0.4824, 1.0)

@onready var _fill: TextureRect = %Fill
@onready var _anim: TimeSegmentAnimationController = %AnimationController

var _filled: bool = true
var _pulsing: bool = false

func _ready() -> void:
	set_filled(true)

## `urgent`: tô màu cảnh báo; `pulse`: đoạn này đập nhịp.
func set_filled(filled: bool, urgent: bool = false, pulse: bool = false) -> void:
	_fill.pivot_offset = _fill.size * HALF
	if filled:
		_fill.modulate = urgent_color if urgent else fill_color
	else:
		_fill.modulate = empty_color
	if _filled and not filled:
		_anim.play_drain()
	elif filled and pulse and not _pulsing:
		_anim.play_warn()
	elif _pulsing and not (filled and pulse):
		_anim.reset_pose()
	_pulsing = filled and pulse
	_filled = filled
