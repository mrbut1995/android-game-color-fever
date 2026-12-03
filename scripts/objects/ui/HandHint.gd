extends Control
class_name HandHint
## View: bàn tay hướng dẫn (mockup HAND-V2). Đặt tại tâm một Slot, xoay theo cạnh của Slot; bàn tay luôn đứng thẳng.
## Chạm Slot trống / vuốt xoay thanh / vuốt bắn: mỗi loại một animation lặp. Hệ toạ độ chuẩn là Slot dưới (vuốt vào board = hướng lên).
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Góc xoay của hệ toạ độ chuẩn cho từng cạnh (TOP, RIGHT, BOTTOM, LEFT): hướng "vào board" của cạnh đó ứng với hướng lên của chuẩn.
const SIDE_ROTATION: Array[float] = [PI, -PI / 2.0, 0.0, PI / 2.0]
## Viền sáng quanh Slot rộng hơn Slot bấy nhiêu (px mỗi chiều).
const RING_PADDING: Vector2 = Vector2(8.0, 8.0)
const HALF: float = 0.5

@onready var _anim: HandHintAnimationController = %AnimationController
@onready var _ring: Panel = %Ring
@onready var _tap_hand: Control = %TapHand
@onready var _swipe_hand: Control = %SwipeHand

func _ready() -> void:
	visible = false

## Hiện hint `kind` tại Slot `side`. `slot_center` theo toạ độ của node cha, `slot_size` là kích thước Slot trên màn.
func show_hint(kind: int, side: int, slot_center: Vector2, slot_size: Vector2) -> void:
	position = slot_center
	rotation = SIDE_ROTATION[side]
	_tap_hand.rotation = -rotation
	_swipe_hand.rotation = -rotation
	var ring_size: Vector2 = Vector2(maxf(slot_size.x, slot_size.y), minf(slot_size.x, slot_size.y)) + RING_PADDING
	_ring.size = ring_size
	_ring.position = -ring_size * HALF
	_ring.pivot_offset = ring_size * HALF
	visible = true
	match kind:
		HintPick.Kind.PARK:
			_anim.play_tap()
		HintPick.Kind.ROTATE:
			_anim.play_swipe_rotate()
		HintPick.Kind.FIRE:
			_anim.play_swipe_fire()

func hide_hint() -> void:
	_anim.stop()
	visible = false

func is_showing() -> bool:
	return visible
