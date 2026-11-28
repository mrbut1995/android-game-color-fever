extends PanelContainer
class_name StatTile
## View: ô chỉ số nhỏ (nhãn nhỏ phía trên, giá trị lớn phía dưới, có thể kèm ngôi sao).
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _caption: Label = %Caption
@onready var _value: Label = %Value
@onready var _star: TextureRect = %Star

func set_values(caption: String, value: String, show_star: bool = false) -> void:
	_caption.text = caption
	_value.text = value
	_star.visible = show_star
