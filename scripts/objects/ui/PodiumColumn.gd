extends Control
class_name PodiumColumn
## View: một cột bục podium (hạng 1/2/3): bậc màu, số hạng, tên, điểm và mascot đứng trên bậc.
##
## Scene contract
## Exports:  step_height, mascot_size
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Mascot chồng xuống bậc chừng này để trông như đứng trên bậc.
const MASCOT_OVERLAP: float = 4.0
const HALF: float = 0.5

@export var step_height: float = 100.0
@export var mascot_size: float = 60.0

@onready var _step: Panel = %Step
@onready var _rank_label: Label = %RankLabel
@onready var _name_label: Label = %NameLabel
@onready var _score_label: Label = %ScoreLabel
@onready var _mascot: BlockCell = %Mascot

func _ready() -> void:
	_step.offset_top = -step_height
	_mascot.size = Vector2(mascot_size, mascot_size)
	_mascot.position = Vector2((size.x - mascot_size) * HALF, size.y - step_height - mascot_size + MASCOT_OVERLAP)

func set_entry(entry: Dictionary) -> void:
	_rank_label.text = str(int(entry.rank))
	_name_label.text = str(entry.name)
	_score_label.text = NumberFormat.with_commas(int(entry.score))
	_mascot.set_code(int(entry.code))
	_mascot.set_mood(BlockCell.Mood.HAPPY if int(entry.rank) == 1 else BlockCell.Mood.NORMAL)
