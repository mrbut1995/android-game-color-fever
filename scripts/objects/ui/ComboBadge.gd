extends Control
class_name ComboBadge
## View: sticker combo ×N (mockup CA). `show_value` đổi chữ, `reset` về trạng thái đầu; `pop` đổi chữ rồi chạy animation bật + sóng + hạt sao + COMBO!.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _label: Label = %ComboLabel
@onready var _anim: ComboBadgeAnimationController = %AnimationController

## Đặt chữ ngay, không animation (ván mới, combo giảm/giữ nguyên).
func show_value(text: String) -> void:
	_label.text = text

## Combo bị ngắt: về chữ mới và trạng thái ban đầu (màu, độ nghiêng).
func reset(text: String) -> void:
	_label.text = text
	_anim.reset_pose()

## Combo vừa tăng.
func pop(text: String) -> void:
	_label.text = text
	_anim.play_pop()
