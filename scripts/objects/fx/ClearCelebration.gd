extends Control
class_name ClearCelebration
## View: ăn mừng khi dọn hàng (mockup FX-4 A): pháo giấy nổ từ giữa và chữ CLEAR! bật ra. Tự huỷ khi xong.
##
## Scene contract
## Exports:  (none)
## Emits:    finished
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal finished

@onready var _anim: ClearCelebrationAnimationController = %AnimationController

func play() -> void:
	_anim.play_celebrate()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_celebrate(animation_name):
		finished.emit()
		queue_free()
