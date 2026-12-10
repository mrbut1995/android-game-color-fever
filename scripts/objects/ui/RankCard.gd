extends Panel
class_name RankCard
## View: thẻ "hạng của tôi" cho một kỳ (Day/Week/Month): hạng, mũi tên lên/xuống, Top %.
##
## Scene contract
## Exports:  title, highlighted
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

const TEXT_NO_RANK: String = "#--"
const TEXT_PLAY_FIRST: String = "No score yet"

@export var title: String = "DAY"
@export var highlighted: bool = false

@onready var _header_hot: Panel = %HeaderHot
@onready var _title_label: Label = %TitleLabel
@onready var _title_hot_label: Label = %TitleHotLabel
@onready var _rank_label: Label = %RankLabel
@onready var _delta_up: Label = %DeltaUp
@onready var _delta_down: Label = %DeltaDown
@onready var _sub_label: Label = %SubLabel

func _ready() -> void:
	_title_label.text = title
	_title_hot_label.text = title
	_header_hot.visible = highlighted
	_title_label.visible = not highlighted

func set_board(board: RankingBoard) -> void:
	_delta_up.text = ""
	_delta_down.text = ""
	if board.you_rank <= 0:
		_rank_label.text = TEXT_NO_RANK
		_sub_label.text = TEXT_PLAY_FIRST
		return
	_rank_label.text = "#%d" % board.you_rank
	_sub_label.text = tr("Top %d%%") % board.top_percent()
	if board.you_delta > 0:
		_delta_up.text = "▲ %d" % board.you_delta
	elif board.you_delta < 0:
		_delta_down.text = "▼ %d" % absi(board.you_delta)
