extends PanelContainer
class_name ScoreDigit
## View: một ô chữ số của điểm.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _label: Label = %Label

func set_digit(digit: int) -> void:
	_label.text = str(digit)
