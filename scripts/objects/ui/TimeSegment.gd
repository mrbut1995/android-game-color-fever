extends Control
class_name TimeSegment
## View: một đoạn của thanh đếm ngược. Đoạn còn thời gian có màu `fill_color`, đoạn đã hết có màu `empty_color`.
##
## Scene contract
## Exports:  fill_color, empty_color
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@export var fill_color: Color = Color.WHITE
@export var empty_color: Color = Color(0.95, 0.85, 0.9, 1.0)

@onready var _fill: TextureRect = %Fill

func _ready() -> void:
	set_filled(true)

func set_filled(filled: bool) -> void:
	_fill.modulate = fill_color if filled else empty_color
