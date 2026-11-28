extends Node2D
class_name WorldVFX
## View: hiệu ứng hình ảnh trong world; mọi animation do WorldVfxAnimationController điều khiển.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _animation: WorldVfxAnimationController = %AnimationController

func play_effect() -> void:
	_animation.play_effect()
