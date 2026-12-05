extends Control
class_name ScoreStamp
## View: điểm "+N" đóng dấu xuống giữa board kèm rung màn hình nhẹ (mockup FX-2 C), rồi bay vòng cung lên ô điểm HUD (mockup SA). Tự huỷ khi animation xong.
## `shake` và `fly` do AnimationPlayer điều khiển; script phát `shaken(offset)` để màn chơi dời board theo.
##
## Scene contract
## Exports:  shake, fly (AnimationPlayer điều khiển)
## Emits:    shaken, arrived, finished
## Handlers wired in scene: _on_animation_controller_animation_finished, _arrive (animation method track)
## Subscribes in code (EventBus/Model): (none)

signal shaken(offset: Vector2)
signal finished
## Chip đã bay tới ô điểm HUD (điểm bắt đầu được cộng).
signal arrived

## Nửa kích thước chữ (để đặt tâm chữ lên đường bay).
const TEXT_HALF: Vector2 = Vector2(80.0, 34.0)
## Độ cong của đường bay: lệch ngang (px) và tỉ lệ độ cao của điểm điều khiển so với đích.
const CURVE_OFFSET_X: float = -110.0
const CURVE_HEIGHT_RATIO: float = 0.6
## Hệ số 2(1-t)t của đường Bézier bậc hai.
const BEZIER_DOUBLE: float = 2.0

## Độ lệch ngang (px) của cú rung.
@export var shake: float = 0.0:
	set(value):
		shake = value
		shaken.emit(Vector2(shake, -shake * 0.6))

## Tiến độ bay 0..1 (do animation điều khiển); chữ đi theo đường cong Bézier tới đích.
@export var fly: float = 0.0:
	set(value):
		fly = value
		_place_text()

@onready var _text: Label = %Text
@onready var _anim: ScoreStampAnimationController = %AnimationController

## Đích bay (toạ độ so với chính stamp).
var _target: Vector2 = Vector2.ZERO

## Hiện "+gained" rồi đóng dấu, sau đó bay tới `target` (toạ độ cục bộ; ZERO = không bay đi đâu).
func show_score(gained: int, target: Vector2 = Vector2.ZERO) -> void:
	_target = target
	_text.text = "+%d" % gained
	_anim.play_stamp()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_stamp(animation_name):
		shaken.emit(Vector2.ZERO)
		finished.emit()
		queue_free()

func _place_text() -> void:
	if not is_node_ready():
		return
	var control: Vector2 = Vector2(CURVE_OFFSET_X, _target.y * CURVE_HEIGHT_RATIO)
	var inv: float = 1.0 - fly
	var point: Vector2 = control * (BEZIER_DOUBLE * inv * fly) + _target * (fly * fly)
	_text.position = point - TEXT_HALF

## Animation gọi khi chip tới nơi.
func _arrive() -> void:
	arrived.emit()
