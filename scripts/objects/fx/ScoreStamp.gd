extends Control
class_name ScoreStamp
## View: điểm "+N" đóng dấu xuống giữa board kèm rung màn hình nhẹ (mockup FX-2 C). Tự huỷ khi animation xong.
## `shake` do AnimationPlayer điều khiển; script phát `shaken(offset)` để màn chơi dời board theo.
##
## Scene contract
## Exports:  shake (AnimationPlayer điều khiển)
## Emits:    shaken, finished
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal shaken(offset: Vector2)
signal finished

## Độ lệch ngang (px) của cú rung.
@export var shake: float = 0.0:
	set(value):
		shake = value
		shaken.emit(Vector2(shake, -shake * 0.6))

@onready var _text: Label = %Text
@onready var _anim: ScoreStampAnimationController = %AnimationController

## Hiện "+gained" rồi đóng dấu.
func show_score(gained: int) -> void:
	_text.text = "+%d" % gained
	_anim.play_stamp()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_stamp(animation_name):
		shaken.emit(Vector2.ZERO)
		finished.emit()
		queue_free()
