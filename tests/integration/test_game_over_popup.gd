extends TestCase
## Popup Game Over (mockup GB): New Best có vương miện/ruy-băng/mascot vui, ngược lại mascot chóng mặt + chip khoảng cách.

var _actions: Array[StringName] = []

func _on_chosen(action: StringName) -> void:
	_actions.append(action)

func _spawn(score: int, previous_best: int) -> GameOverPopup:
	_actions.clear()
	var popup: GameOverPopup = instantiate_scene("res://scenes/objects/ui/popups/game_over_popup.tscn") as GameOverPopup
	add_to_tree(popup)
	popup.chosen.connect(_on_chosen)
	var summary: RunSummary = RunSummary.new()
	summary.score = score
	summary.previous_best = previous_best
	summary.is_new_best = score > previous_best
	summary.best = maxi(score, previous_best)
	summary.turns = 12
	summary.best_multiplier = 2.5
	popup.setup(summary)
	await await_frames(2)
	return popup

func test_new_best_shows_crown_ribbon_and_happy_mascot() -> void:
	var popup: GameOverPopup = await _spawn(2480, 2220)
	assert_true((popup.get_node("%Crown") as Control).visible)
	assert_true((popup.get_node("%Ribbon") as Control).visible)
	assert_false((popup.get_node("%HintChip") as Control).visible)
	assert_eq((popup.get_node("%Mascot") as BlockCell).get_mood(), BlockCell.Mood.HAPPY)
	assert_eq((popup.get_node("%GainLabel") as Label).text, "+260 over your old best")
	popup.free()

func test_not_best_shows_dizzy_mascot_and_gap_chip() -> void:
	var popup: GameOverPopup = await _spawn(2480, 2740)
	assert_false((popup.get_node("%Crown") as Control).visible)
	assert_false((popup.get_node("%Ribbon") as Control).visible)
	assert_true((popup.get_node("%HintChip") as Control).visible)
	assert_eq((popup.get_node("%Mascot") as BlockCell).get_mood(), BlockCell.Mood.DIZZY)
	assert_eq((popup.get_node("%HintLabel") as Label).text, "260 to beat your best")
	popup.free()

func test_buttons_choose_actions() -> void:
	var popup: GameOverPopup = await _spawn(100, 500)
	(popup.get_node("%PlayAgainButton") as Button).pressed.emit()
	assert_eq(_actions.size(), 1)
	assert_eq(_actions[0], GameOverPopup.ACTION_PLAY_AGAIN)

func test_home_button_chooses_home() -> void:
	var popup: GameOverPopup = await _spawn(100, 500)
	(popup.get_node("%HomeButton") as Button).pressed.emit()
	assert_eq(_actions[0], GameOverPopup.ACTION_HOME)

func test_run_summary_gain() -> void:
	var summary: RunSummary = RunSummary.new()
	summary.score = 900
	summary.previous_best = 400
	summary.is_new_best = true
	assert_eq(summary.gain_over_previous(), 500)

func test_buttons_locked_until_show_finishes() -> void:
	var popup: GameOverPopup = await _spawn(2480, 2220)
	assert_true(BasePopup.is_button_locked(popup.get_node("%PlayAgainButton") as Button))
	(popup.get_node("%AnimationController/AnimationPlayer") as AnimationPlayer).advance(10.0)
	await await_frames(2)
	assert_false(BasePopup.is_button_locked(popup.get_node("%PlayAgainButton") as Button))
	assert_true(is_equal_approx(popup.roll_progress, 1.0))
	popup.free()
