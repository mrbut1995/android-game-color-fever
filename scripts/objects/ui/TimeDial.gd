extends Control
class_name TimeDial
## View: đồng hồ lượt ở góc phải trên HUD (mockup T1): đĩa trắng, vòng cạn dần, số giây ở giữa.
## Còn ít giây thì vòng và số chuyển đỏ, đĩa rung và đập nhịp (AnimationPlayer).
##
## Scene contract
## Exports:  urgent_label_tint, refill_ratio (AnimationPlayer điều khiển)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Nhân vào màu chữ gốc (tím đậm) để ra màu đỏ khi sắp hết giờ (modulate cho phép giá trị > 1).
@export var urgent_label_tint: Color = Color(3.1, 2.0, 1.14, 1.0)

## Phần vòng đang hiện lúc nạp lại sau Revive (0 → 1), do AnimationPlayer điều khiển.
@export var refill_ratio: float = 0.0:
	set(value):
		refill_ratio = value
		if _refilling and _ring != null:
			_ring.ratio = value

@onready var _ring: TimeRing = %Ring
@onready var _label: Label = %TimeLabel
@onready var _anim: TimeDialAnimationController = %AnimationController

var _urgent: bool = false
var _refilling: bool = false
var _last_ratio: float = 1.0

## `seconds`: số giây hiển thị; `ratio`: phần thời gian còn lại 0..1; `urgent`: sắp hết giờ.
func show_time(seconds: int, ratio: float, urgent: bool) -> void:
	_label.text = str(seconds)
	_last_ratio = ratio
	if not _refilling:
		_ring.ratio = ratio
	_ring.urgent = urgent
	_label.modulate = urgent_label_tint if urgent else Color.WHITE
	if urgent == _urgent:
		return
	_urgent = urgent
	if urgent:
		_anim.play_urgent()
	else:
		_anim.stop_urgent()

## Revive sau hết giờ (mockup V1): vòng nạp từ 0 lên đầy rồi toé vòng sáng quanh đồng hồ.
func play_refill() -> void:
	_refilling = true
	_ring.ratio = 0.0
	_anim.play_refill()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_refill(animation_name):
		_refilling = false
		_ring.ratio = _last_ratio
