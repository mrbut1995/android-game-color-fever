extends Control
class_name LogoLetter
## View: một chữ cái của logo "COLOR FEVER" = thân khối màu (từ BlockPalette) + chữ in lên mặt khối.
##
## Scene contract
## Exports:  palette (BlockPalette), letter, code (mã màu khối 1..8)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Chữ đậm hơn màu khối bấy nhiêu (0 = cùng màu khối, 1 = đen).
const INK_DARKEN: float = 0.62
@export var palette: BlockPalette
@export var letter: String = "A"
@export_range(1, 8) var code: int = 1

@onready var _art: TextureRect = %Art
@onready var _label: Label = %Letter

func _ready() -> void:
	_art.texture = palette.body_texture_for(code)
	_label.text = letter
	_label.self_modulate = palette.block_colors[code - 1].darkened(INK_DARKEN)
