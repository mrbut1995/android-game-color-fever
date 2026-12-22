extends Control
class_name ReviveWave
## View: làn sáng vàng quét từ trên xuống qua board khi Revive hết giờ (mockup V1). `sweep`/`alpha` do AnimationPlayer điều khiển.
##
## Scene contract
## Exports:  band_height, sweep, alpha (AnimationPlayer điều khiển)
## Emits:    finished
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal finished

## Bề dày dải sáng (px).
@export var band_height: float = 30.0
@export_group("Animated (do AnimationPlayer điều khiển)")
## 0 = dải ở ngay trên mép board, 1 = dải đã ra khỏi mép dưới.
@export var sweep: float = 0.0:
	set(value):
		sweep = value
		_apply()
@export var alpha: float = 0.0:
	set(value):
		alpha = value
		_apply()

@onready var _band: TextureRect = %Band
@onready var _anim: ReviveWaveAnimationController = %AnimationController

func _ready() -> void:
	clip_contents = true
	_apply()

## Phủ đúng khung board rồi chạy.
func play(area: Rect2) -> void:
	position = area.position
	size = area.size
	_apply()
	_anim.play_sweep()

func _apply() -> void:
	if not is_node_ready():
		return
	_band.size = Vector2(size.x, band_height)
	_band.position = Vector2(0.0, lerpf(-band_height, size.y, sweep))
	_band.modulate.a = alpha

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_sweep(animation_name):
		finished.emit()
		queue_free()
