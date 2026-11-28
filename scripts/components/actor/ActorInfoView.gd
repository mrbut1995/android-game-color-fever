extends Control
class_name ActorInfoView
## View: tên + thanh máu nhỏ phía trên actor.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _name_label: Label = %NameLabel
@onready var _health_bar: ProgressBar = %HealthBar

func set_display_name(display_name: String) -> void:
	_name_label.text = display_name

func set_health(current: int, maximum: int) -> void:
	_health_bar.max_value = maximum
	_health_bar.value = current
