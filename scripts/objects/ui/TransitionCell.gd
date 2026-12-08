extends Control
class_name TransitionCell
## Một ô của hiệu ứng chuyển cảnh: dùng đúng khối (BlockCell) như trong game, mặt vui.
##
## Scene contract
## Exports:  code
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Mã màu khối (BlockCodes), giống khối trong game.
@export_range(1, 8) var code: int = BlockCodes.RED

@onready var _block: BlockCell = %Block

func _ready() -> void:
	_block.set_code(code)
	_block.set_mood(BlockCell.Mood.HAPPY)

func shown_code() -> int:
	return _block.get_code()
