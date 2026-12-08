extends Control
class_name StatRow
## View: một dòng thống kê (icon, tên, giá trị) trong thẻ thống kê của màn Player.
##
## Scene contract
## Exports:  caption, icon
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@export var caption: String = ""
@export var icon: Texture2D

@onready var _name_label: Label = %NameLabel
@onready var _icon: TextureRect = %Icon
@onready var _value_label: Label = %ValueLabel

func _ready() -> void:
	_name_label.text = caption
	_icon.texture = icon

func set_value(text: String) -> void:
	_value_label.text = text
