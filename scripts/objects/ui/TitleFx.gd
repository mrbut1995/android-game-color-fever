extends Control
class_name TitleFx
## Hiệu ứng phía trên logo: biểu tượng ba vòng màu đỏ–vàng–lam chồng nhau (chồng ra cam, lục, tím) + ngôi sao lấp lánh.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _anim: TitleFxAnimationController = %AnimationController

func _ready() -> void:
	_anim.play_idle()
