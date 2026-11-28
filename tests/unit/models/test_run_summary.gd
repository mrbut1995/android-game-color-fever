extends TestCase

func _state(score: int, streak_best: int, turns: int) -> GameState:
	var state: GameState = GameState.new(GameConfig.new())
	state.set_progress(score, 0, turns + 1)
	state.best_streak = streak_best
	state.lines_cleared = 2
	return state

func test_build_copies_run_stats() -> void:
	var summary: RunSummary = RunSummary.build(_state(2480, 4, 8), "Time's Up!", 3920)
	assert_eq(summary.score, 2480)
	assert_eq(summary.best, 3920)
	assert_eq(summary.turns, 8)
	assert_eq(summary.lines, 2)
	assert_almost_eq(summary.best_multiplier, 1.6)
	assert_eq(summary.title, "Time's Up!")
	assert_false(summary.is_new_best)

func test_gap_to_best_counts_points_needed_to_beat() -> void:
	var summary: RunSummary = RunSummary.build(_state(2480, 0, 1), "x", 3920)
	assert_eq(summary.gap_to_best(), 1440)

func test_new_best_raises_best_and_has_no_gap() -> void:
	var summary: RunSummary = RunSummary.build(_state(5000, 0, 1), "x", 3920)
	assert_true(summary.is_new_best)
	assert_eq(summary.best, 5000)
	assert_eq(summary.gap_to_best(), 0)

func test_share_text_mentions_score_and_turns() -> void:
	var summary: RunSummary = RunSummary.build(_state(120, 0, 3), "x", 0)
	assert_eq(summary.share_text(), "Block Color: I scored 120 in 3 turns!")
