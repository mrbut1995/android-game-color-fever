extends Control
class_name ChartBar
## View: một cột của biểu đồ 7 ngày. Chiều cao theo tỉ lệ so với ngày cao nhất; ngày cao nhất tô vàng.
##
## Scene contract
## Exports:  max_height
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Cột thấp nhất còn nhìn thấy được (px) khi ngày có điểm.
const MIN_VISIBLE: float = 6.0

@export var max_height: float = 92.0

@onready var _bar: Panel = %Bar
@onready var _best_bar: Panel = %BestBar
@onready var _day_label: Label = %DayLabel

## `ratio` 0..1 so với ngày cao nhất; 0 = chưa chơi (cột ẩn).
func set_value(ratio: float, day_letter: String, is_best: bool) -> void:
	_day_label.text = day_letter
	var height: float = 0.0 if ratio <= 0.0 else maxf(MIN_VISIBLE, max_height * clampf(ratio, 0.0, 1.0))
	for bar in [_bar, _best_bar]:
		bar.offset_top = bar.offset_bottom - height
	_bar.visible = height > 0.0 and not is_best
	_best_bar.visible = height > 0.0 and is_best
