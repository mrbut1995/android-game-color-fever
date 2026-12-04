extends VBoxContainer
class_name StatColumn
## View: một cột chỉ số (biểu tượng, giá trị lớn, nhãn nhỏ) dùng ở popup Game Over.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _icon: TextureRect = %Icon
@onready var _value: Label = %Value
@onready var _caption: Label = %Caption

func set_values(caption: String, value: String, icon: Texture2D) -> void:
	_caption.text = caption
	_value.text = value
	_icon.texture = icon
