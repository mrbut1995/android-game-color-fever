extends BasePopup
class_name GameOverPopup
## Popup Game Over (mockup AL): cúp, điểm, khoảng cách tới Best, 3 chỉ số, Play Again, Home, Share.
## Dùng qua PopupManager.show_game_over().
##
## Scene contract
## Exports:  close_on_click_outside (inherited)
## Emits:    chosen, closed (inherited)
## Handlers wired in scene: _on_play_again_button_pressed, _on_home_button_pressed, _on_share_button_pressed
## Subscribes in code (EventBus/Model): (none)

signal chosen(action: StringName)

const ACTION_PLAY_AGAIN: StringName = &"play_again"
const ACTION_HOME: StringName = &"home"

var _answered: bool = false
var _share_text: String = ""

@onready var _digits: DigitRow = %Digits
@onready var _hint_label: Label = %HintLabel
@onready var _best_tile: StatTile = %BestTile
@onready var _turns_tile: StatTile = %TurnsTile
@onready var _combo_tile: StatTile = %ComboTile

func setup(summary: RunSummary) -> void:
	_digits.set_value(summary.score)
	if summary.is_new_best:
		_hint_label.text = "New best!"
	else:
		_hint_label.text = "%s to beat your best" % NumberFormat.with_commas(summary.gap_to_best())
	_best_tile.set_values("BEST", NumberFormat.with_commas(summary.best), true)
	_turns_tile.set_values("TURNS", str(summary.turns))
	_combo_tile.set_values("COMBO", "×%.1f" % summary.best_multiplier)
	_share_text = summary.share_text()

## Đóng bằng ui_cancel = về Home.
func _on_close() -> void:
	if not _answered:
		chosen.emit(ACTION_HOME)

func _on_play_again_button_pressed() -> void:
	_choose(ACTION_PLAY_AGAIN)

func _on_home_button_pressed() -> void:
	_choose(ACTION_HOME)

## Chép câu khoe điểm vào clipboard (chưa có SDK chia sẻ).
func _on_share_button_pressed() -> void:
	DisplayServer.clipboard_set(_share_text)

func _choose(action: StringName) -> void:
	_answered = true
	chosen.emit(action)
	close()
