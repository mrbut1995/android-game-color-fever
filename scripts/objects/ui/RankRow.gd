extends Panel
class_name RankRow
## View: một dòng bảng xếp hạng (số hạng, mascot, tên, điểm). Dòng của chính người chơi được tô hồng.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _you_bg: Panel = %YouBg
@onready var _rank_label: Label = %RankLabel
@onready var _mascot: BlockCell = %Mascot
@onready var _name_label: Label = %NameLabel
@onready var _score_label: Label = %ScoreLabel

func set_entry(rank: int, player_name: String, score: int, code: int, is_you: bool = false) -> void:
	_rank_label.text = str(rank) if rank > 0 else "-"
	_name_label.text = player_name
	_score_label.text = NumberFormat.with_commas(score)
	_mascot.set_code(code)
	_mascot.set_mood(BlockCell.Mood.HAPPY if is_you else BlockCell.Mood.NORMAL)
	_you_bg.visible = is_you
