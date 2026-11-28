extends Node2D
class_name ActorView
## View: chỉ hiển thị actor. Không chứa logic game; mọi animation đi qua ActorAnimationController.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _info: ActorInfoView = %Info
@onready var _vfx: WorldVFX = %Vfx
@onready var _animation: ActorAnimationController = %AnimationController

func set_sprite_frames(frames: SpriteFrames) -> void:
	_animation.set_sprite_frames(frames)

func set_display_name(display_name: String) -> void:
	_info.set_display_name(display_name)

func set_health(current: int, maximum: int) -> void:
	_info.set_health(current, maximum)

func face(direction: Vector2) -> void:
	_animation.face(direction)

func play_idle() -> void:
	_animation.play_idle()

func play_hit() -> void:
	_animation.play_hit()
	_vfx.play_effect()

func play_attack() -> void:
	_animation.play_attack()

func play_death() -> void:
	_animation.play_death()
