extends Control
class_name LogoLetter
## View: một chữ cái dày của logo "COLOR FEVER" = bóng đổ + viền trắng dày + thân tô màu (chữ in đậm).
##
## Scene contract
## Exports:  letter, fill (màu thân chữ), shade (màu bóng đổ)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@export var letter: String = "A"
@export var fill: Color = Color(1.0, 0.36, 0.54)
@export var shade: Color = Color(0.72, 0.19, 0.35)

@onready var _fill: Label = %Fill
@onready var _outline: Label = %Outline
@onready var _shadow: Label = %Shadow

func _ready() -> void:
	_fill.text = letter
	_outline.text = letter
	_shadow.text = letter
	_fill.self_modulate = fill
	_shadow.self_modulate = shade
