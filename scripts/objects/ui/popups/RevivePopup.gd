extends BasePopup
class_name RevivePopup
## Popup Revive (mockup AH): lý do thua, điểm, Best, Turns, nút Revive (xem Ad) và No Thanks.
## Dùng qua PopupManager.show_revive().
##
## Scene contract
## Exports:  close_on_click_outside (inherited)
## Emits:    result, closed (inherited)
## Handlers wired in scene: _on_revive_button_pressed, _on_no_thanks_button_pressed
## Subscribes in code (EventBus/Model): (none)

signal result(revived: bool)

var _answered: bool = false

@onready var _title_label: Label = %TitleLabel
@onready var _digits: DigitRow = %Digits
@onready var _best_tile: StatTile = %BestTile
@onready var _turns_tile: StatTile = %TurnsTile

func setup(summary: RunSummary) -> void:
	_title_label.text = summary.title
	_digits.set_value(summary.score)
	_best_tile.set_values("BEST", NumberFormat.with_commas(summary.best), true)
	_turns_tile.set_values("TURNS", str(summary.turns))

## Đóng bằng ui_cancel = No Thanks.
func _on_close() -> void:
	if not _answered:
		result.emit(false)

func _on_revive_button_pressed() -> void:
	_answer(true)

func _on_no_thanks_button_pressed() -> void:
	_answer(false)

func _answer(revived: bool) -> void:
	_answered = true
	result.emit(revived)
	close()
