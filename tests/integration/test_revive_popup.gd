extends TestCase
## Popup Revive (mockup RB): mascot buồn, vòng đếm ngược, bấm Revive thì mascot vui rồi mới trả kết quả, hết giờ = No Thanks.

var _results: Array[bool] = []

func _on_result(revived: bool) -> void:
	_results.append(revived)

func _spawn(finish_show: bool = true) -> RevivePopup:
	_results.clear()
	var popup: RevivePopup = instantiate_scene("res://scenes/objects/ui/popups/revive_popup.tscn") as RevivePopup
	add_to_tree(popup)
	popup.result.connect(_on_result)
	var summary: RunSummary = RunSummary.new()
	summary.title = "Time's Up!"
	summary.score = 2480
	summary.best = 3120
	summary.turns = 12
	popup.setup(summary)
	await await_frames(1)
	if finish_show:
		(popup.get_node("%AnimationController/AnimationPlayer") as AnimationPlayer).advance(10.0)
		await await_frames(2)
	return popup

func test_mascot_starts_sad_and_ring_is_full() -> void:
	var popup: RevivePopup = await _spawn()
	var mascot: BlockCell = popup.get_node("%Mascot") as BlockCell
	assert_eq(mascot.get_mood(), BlockCell.Mood.SAD)
	assert_true(mascot.get_code() >= RevivePopup.MASCOT_FIRST_CODE and mascot.get_code() <= RevivePopup.MASCOT_LAST_CODE)
	var ring: CountdownRing = popup.get_node("%Ring") as CountdownRing
	assert_true(ring.progress > 0.9)
	popup.free()

func test_revive_makes_mascot_happy_then_answers_true() -> void:
	var popup: RevivePopup = await _spawn()
	(popup.get_node("%ReviveButton") as Button).pressed.emit()
	assert_eq((popup.get_node("%Mascot") as BlockCell).get_mood(), BlockCell.Mood.HAPPY)
	assert_true(_results.is_empty(), "chưa trả kết quả ngay: mascot vui trước")
	(popup.get_node("%ReviveTimer") as Timer).timeout.emit()
	assert_eq(_results.size(), 1)
	assert_true(_results[0])

func test_no_thanks_answers_false_immediately() -> void:
	var popup: RevivePopup = await _spawn()
	(popup.get_node("%NoThanksButton") as Button).pressed.emit()
	assert_eq(_results.size(), 1)
	assert_false(_results[0])

func test_running_out_the_ring_counts_as_no_thanks() -> void:
	var popup: RevivePopup = await _spawn()
	(popup.get_node("%DecisionTimer") as Timer).timeout.emit()
	assert_eq(_results.size(), 1)
	assert_false(_results[0])

func test_decision_timer_does_not_override_a_revive_in_progress() -> void:
	var popup: RevivePopup = await _spawn()
	(popup.get_node("%ReviveButton") as Button).pressed.emit()
	(popup.get_node("%DecisionTimer") as Timer).timeout.emit()
	assert_true(_results.is_empty())
	popup.free()

func test_buttons_locked_and_timer_idle_while_showing() -> void:
	var popup: RevivePopup = await _spawn(false)
	assert_true(BasePopup.is_button_locked(popup.get_node("%ReviveButton") as Button))
	assert_true((popup.get_node("%DecisionTimer") as Timer).is_stopped())
	popup.free()

func test_countdown_starts_after_show_finishes() -> void:
	var popup: RevivePopup = await _spawn()
	assert_false(BasePopup.is_button_locked(popup.get_node("%ReviveButton") as Button))
	assert_false((popup.get_node("%DecisionTimer") as Timer).is_stopped())
	popup.free()
