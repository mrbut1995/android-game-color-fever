extends Node2D
class_name ItemView
## View: hiển thị item trong world (texture lấy từ ItemDefinition.icon).
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _sprite: Sprite2D = %Sprite

func apply(definition: ItemDefinition) -> void:
	_sprite.texture = definition.icon
