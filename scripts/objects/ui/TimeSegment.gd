extends Control
class_name TimeSegment
## View: một đoạn của thanh đếm ngược. Đoạn còn thời gian có màu `fill_color` (`urgent_color` khi sắp hết giờ), đoạn đã hết có màu `empty_color`.
## Đoạn vừa cạn phồng lên, nghiêng rồi bật bay đi để lại ô trống mờ, 3 mảnh vụn rơi xuống (animation `drain`, mockup TA); đoạn cuối khi sắp hết giờ đập nhịp (animation `warn`).
##
## Scene contract
## Exports:  fill_color, empty_color, urgent_color, fly_right
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

const HALF: float = 0.5

@export var fill_color: Color = Color.WHITE
@export var empty_color: Color = Color(0.95, 0.85, 0.9, 1.0)
@export var urgent_color: Color = Color(0.8784, 0.2706, 0.4824, 1.0)
## Hướng bay khi cạn (xen kẽ giữa các đoạn cho tự nhiên).
@export var fly_right: bool = false

@onready var _fill: TextureRect = %Fill
@onready var _slot: TextureRect = %Slot
@onready var _crumbs: CPUParticles2D = %Crumbs
@onready var _anim: TimeSegmentAnimationController = %AnimationController

var _filled: bool = true
var _pulsing: bool = false

func _ready() -> void:
	_slot.modulate = empty_color
	set_filled(true)

## `urgent`: tô màu cảnh báo; `pulse`: đoạn này đập nhịp.
func set_filled(filled: bool, urgent: bool = false, pulse: bool = false) -> void:
	_fill.pivot_offset = _fill.size * HALF
	if filled:
		if not _filled:
			_anim.reset_pose()  # đầy lại (hồi sinh): mảnh bay đi quay về chỗ cũ
		_fill.modulate = urgent_color if urgent else fill_color
	if _filled and not filled:
		_crumbs.color = _fill.modulate
		_crumbs.restart()
		_crumbs.emitting = true
		_anim.play_drain(fly_right)
	elif filled and pulse and not _pulsing:
		_anim.play_warn()
	elif _pulsing and not (filled and pulse):
		_anim.reset_pose()
	_pulsing = filled and pulse
	_filled = filled
