extends Control
class_name StartCountdown
## View: đếm ngược xuất phát (mockup CE): màn phủ hồng, bảng đèn trắng rơi xuống, ba đèn tròn sáng dần mỗi giây kèm số 3-2-1, tới GO! cả ba chuyển xanh lá và chữ GO! bung ra.
## Phủ kín màn hình và chặn chạm cho tới lúc GO; BlockGameScene giữ đồng hồ và cử chỉ đứng yên tới khi `finished`.
##
## Scene contract
## Exports:  (none)
## Emits:    finished
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

## Phát khi đèn chuyển xanh (GO!): người chơi được chơi ngay, phần animation còn lại chỉ là hiệu ứng tan.
signal finished

@onready var _anim: StartCountdownAnimationController = %AnimationController

func _ready() -> void:
	visible = false

func is_playing() -> bool:
	return visible

## Hiện và chạy đếm ngược.
func play() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = true
	_anim.play_count()

## Dừng ngay (ví dụ chơi lại giữa chừng) và ẩn đi, không phát `finished`.
func cancel() -> void:
	_anim.stop()
	visible = false

## Animation gọi đúng lúc GO!: trả cảm ứng cho game rồi báo xong.
func go_reached() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	finished.emit()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_count(animation_name):
		visible = false
