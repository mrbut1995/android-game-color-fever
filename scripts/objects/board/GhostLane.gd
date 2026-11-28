extends Control
class_name GhostLane
## View: đường bắn của Ghost Preview (mockup NA). Một dải bo tròn cao bằng khối, đậm dần về phía đích, nhuộm theo màu khối bắn,
## có vệt sáng quét nhẹ dọc làn. Dải luôn nằm theo trục +X cục bộ; CrossArena xoay node theo hướng bắn.
## `reveal` và `sweep` do AnimationPlayer điều khiển (xem ghost_lane.tscn).
##
## Scene contract
## Exports:  sweep_width, reveal, sweep
## Emits:    (none)
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5
## Độ nhanh hiện alpha so với tiến độ `reveal`.
const REVEAL_ALPHA_GAIN: float = 2.0

## Bề rộng vệt sáng (dp).
@export var sweep_width: float = 40.0
## 0 = chưa hiện, 1 = đã mọc đủ chiều dài từ phía Slot.
@export var reveal: float = 0.0:
	set(value):
		reveal = value
		_apply_reveal()
## 0..1: vị trí vệt sáng dọc làn.
@export var sweep: float = 0.0:
	set(value):
		sweep = value
		_apply_sweep()

@onready var _body: Control = %Body
@onready var _sweep_rect: Control = %Sweep
@onready var _anim: GhostLaneAnimationController = %AnimationController

var _delay_left: float = 0.0

func _ready() -> void:
	set_process(false)
	_apply_reveal()

## Đặt kích thước dải (dài x dày) và màu. Gọi trước `play`.
func setup(length: float, thickness: float, tint: Color) -> void:
	size = Vector2(length, thickness)
	pivot_offset = Vector2(0.0, thickness * HALF)
	_body.modulate = tint
	_sweep_rect.size = Vector2(sweep_width, thickness)
	reveal = 0.0
	sweep = 0.0

## Mọc ra sau `delay` giây, xong thì vệt sáng chạy lặp.
func play(delay: float) -> void:
	_delay_left = delay
	if delay <= 0.0:
		_anim.play_show()
	else:
		set_process(true)

func _process(delta: float) -> void:
	_delay_left -= delta
	if _delay_left <= 0.0:
		set_process(false)
		_anim.play_show()

func _apply_reveal() -> void:
	if not is_node_ready():
		return
	scale = Vector2(reveal, 1.0)
	modulate.a = minf(1.0, reveal * REVEAL_ALPHA_GAIN)

func _apply_sweep() -> void:
	if not is_node_ready():
		return
	_sweep_rect.position.x = lerpf(0.0, maxf(0.0, size.x - sweep_width), sweep)

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_show(animation_name):
		_anim.play_idle()
