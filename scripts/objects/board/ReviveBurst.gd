extends Control
class_name ReviveBurst
## View: quầng sáng vàng loé ở tâm board khi Revive (mockup R4). `glow_scale`/`glow_alpha` do AnimationPlayer điều khiển.
##
## Scene contract
## Exports:  glow_size, glow_scale, glow_alpha (AnimationPlayer điều khiển)
## Emits:    finished
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal finished

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5

## Đường kính quầng sáng (px) khi glow_scale = 1.
@export var glow_size: float = 120.0
@export_group("Animated (do AnimationPlayer điều khiển)")
@export var glow_scale: float = 0.2:
	set(value):
		glow_scale = value
		_apply()
@export var glow_alpha: float = 0.0:
	set(value):
		glow_alpha = value
		_apply()

@onready var _glow: TextureRect = %Glow
@onready var _anim: ReviveBurstAnimationController = %AnimationController

func _ready() -> void:
	_glow.size = Vector2(glow_size, glow_size)
	_glow.pivot_offset = _glow.size * HALF
	_glow.position = -_glow.size * HALF
	_apply()

func play() -> void:
	_anim.play_burst()

func _apply() -> void:
	if not is_node_ready():
		return
	_glow.scale = Vector2(glow_scale, glow_scale)
	_glow.modulate.a = glow_alpha

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_burst(animation_name):
		finished.emit()
