extends TestCase

var _fire_started_count: int = 0
var _board_before_seen: PackedInt32Array = PackedInt32Array()
var _park_started_count: int = 0
var _park_bar_seen: PackedInt32Array = PackedInt32Array()
var _slot_during_park: bool = true
var _parked_actions: GameActions

func _on_park_started(_side: int, bar: PackedInt32Array) -> void:
	_park_started_count += 1
	_park_bar_seen = bar
	_slot_during_park = _parked_actions.state.has_bar(_side)

func _on_fire_started(_side: int, _bar: PackedInt32Array, board_before: PackedInt32Array, _result: FireResult) -> void:
	_fire_started_count += 1
	_board_before_seen = board_before

func _make() -> GameActions:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	var state: GameState = GameStateFactory.new_run(GameConfig.new(), rng)
	return GameActions.new(state, rng)

func _blank_board() -> PackedInt32Array:
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	return board

func test_new_run_has_center_cluster_and_idle_clock() -> void:
	var actions: GameActions = _make()
	var filled: int = 0
	for code in actions.state.board:
		if code != BlockCodes.EMPTY:
			filled += 1
	assert_eq(filled, 4)
	assert_false(actions.state.clock_running)
	assert_false(actions.state.dock.is_empty())

func test_first_park_starts_clock_and_selects_slot() -> void:
	var actions: GameActions = _make()
	var dock_before: PackedInt32Array = actions.state.dock.duplicate()
	assert_true(actions.park(BoardSpec.BOTTOM))
	assert_eq(actions.state.slots[BoardSpec.BOTTOM], dock_before)
	assert_eq(actions.state.selected_slot, BoardSpec.BOTTOM)
	assert_true(actions.state.clock_running)

func test_park_on_occupied_slot_fails() -> void:
	var actions: GameActions = _make()
	actions.park(BoardSpec.TOP)
	assert_false(actions.park(BoardSpec.TOP))

func test_second_park_does_not_refill_timer() -> void:
	var actions: GameActions = _make()
	actions.park(BoardSpec.TOP)
	actions.tick(2.0)
	var left: float = actions.state.time_left
	actions.park(BoardSpec.RIGHT)
	assert_almost_eq(actions.state.time_left, left)

func test_toggle_select_switches_and_clears() -> void:
	var actions: GameActions = _make()
	actions.park(BoardSpec.TOP)
	actions.park(BoardSpec.LEFT)
	assert_eq(actions.state.selected_slot, BoardSpec.LEFT)
	actions.toggle_select(BoardSpec.TOP)
	assert_eq(actions.state.selected_slot, BoardSpec.TOP)
	actions.toggle_select(BoardSpec.TOP)
	assert_eq(actions.state.selected_slot, -1)

func test_rotate_changes_slot_bar_only() -> void:
	var actions: GameActions = _make()
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	var turn: int = actions.state.fire_turn
	actions.rotate(BoardSpec.TOP, 2)
	assert_eq(actions.state.slots[BoardSpec.TOP], PackedInt32Array([0, 0, 1, 0, 0]))
	assert_eq(actions.state.fire_turn, turn)

func test_rotate_selects_the_rotated_slot() -> void:
	var actions: GameActions = _make()
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	actions.state.set_slot(BoardSpec.LEFT, PackedInt32Array([2, 0, 0, 0, 0]))
	actions.state.select_slot(BoardSpec.LEFT)
	actions.rotate(BoardSpec.TOP, 1)
	assert_eq(actions.state.selected_slot, BoardSpec.TOP)

func test_successful_fire_scores_with_perfect_bonus_and_streak() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[11] = BlockCodes.RED
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	actions.state.set_progress(0, 3, 5)
	actions.state.start_clock()
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.score, 80, "(20 hit + 30 perfect) x 1.6")
	assert_eq(actions.state.streak, 4)
	assert_eq(actions.state.fire_turn, 6)
	assert_false(actions.state.has_bar(BoardSpec.TOP))
	assert_eq(actions.state.board[11], BlockCodes.EMPTY)

func test_fire_without_hit_resets_streak() -> void:
	var actions: GameActions = _make()
	actions.state.set_board(_blank_board())
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	actions.state.set_progress(100, 5, 3)
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.streak, 0)
	assert_eq(actions.state.score, 100)

func test_line_clear_after_fire_awards_bonus() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	for i in 3:
		board[i] = BlockCodes.BLUE
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.BOTTOM, PackedInt32Array([0, 0, 0, 2, 0]))
	actions.state.start_clock()
	assert_true(actions.fire(BoardSpec.BOTTOM))
	assert_eq(actions.state.board[3], BlockCodes.EMPTY)
	assert_true(actions.state.score >= 250)

func test_reject_keeps_state_and_bar() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[1] = BlockCodes.BLUE
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	assert_false(actions.fire(BoardSpec.TOP))
	assert_true(actions.state.has_bar(BoardSpec.TOP))
	assert_eq(actions.state.selected_slot, BoardSpec.TOP)
	assert_eq(actions.state.board, board)
	assert_eq(actions.state.fire_turn, 1)
	assert_false(actions.is_over)

func test_time_runout_is_game_over() -> void:
	var actions: GameActions = _make()
	actions.park(BoardSpec.TOP)
	actions.tick(actions.state.time_left + 0.1)
	assert_true(actions.is_over)
	assert_eq(actions.last_reason, GameActions.Reason.TIME_UP)
	assert_false(actions.park(BoardSpec.RIGHT), "input ignored after game over")

func test_clock_does_not_run_before_first_park() -> void:
	var actions: GameActions = _make()
	actions.tick(100.0)
	assert_false(actions.is_over)

func test_coyote_time_allows_release_after_timeout() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[11] = BlockCodes.RED
	actions.state.set_board(board)
	actions.park(BoardSpec.TOP)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	actions.set_aiming(true)
	actions.tick(actions.state.time_left + 0.1)
	assert_false(actions.is_over, "inside the 0.4s grace window")
	assert_true(actions.fire(BoardSpec.TOP))
	actions.tick(0.5)
	assert_false(actions.is_over, "firing refilled the clock")

func test_coyote_expires_and_cancel_loses() -> void:
	var actions: GameActions = _make()
	actions.park(BoardSpec.TOP)
	actions.set_aiming(true)
	actions.tick(actions.state.time_left + 0.1)
	actions.tick(0.5)
	assert_true(actions.is_over)
	var second: GameActions = _make()
	second.park(BoardSpec.TOP)
	second.set_aiming(true)
	second.tick(second.state.time_left + 0.1)
	second.cancel_aim()
	assert_true(second.is_over)

func test_deadlock_when_all_slots_blocked() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	board.fill(BlockCodes.BLACK)
	actions.state.set_board(board)
	for side in 3:
		actions.state.set_slot(side, PackedInt32Array([1, 1, 1, 1, 1]))
	actions.state.set_dock(PackedInt32Array([1, 1, 1, 1, 1]))
	actions.park(BoardSpec.LEFT)
	assert_true(actions.is_over)
	assert_eq(actions.last_reason, GameActions.Reason.DEADLOCK)

func test_revive_after_time_up_keeps_score_and_counts_down() -> void:
	var actions: GameActions = _make()
	actions.state.set_progress(500, 6, 4)
	actions.park(BoardSpec.TOP)
	actions.tick(actions.state.time_left + 0.1)
	assert_true(actions.can_revive())
	assert_true(actions.revive())
	assert_false(actions.is_over)
	assert_eq(actions.state.score, 500)
	assert_eq(actions.state.streak, 0)
	assert_false(actions.state.clock_running)
	actions.tick(actions.state.config.revive_countdown_sec + 0.1)
	assert_true(actions.state.clock_running)
	actions.tick(actions.state.time_left + 0.1)
	assert_true(actions.is_over)
	assert_false(actions.can_revive(), "one revive per run")

func test_revive_after_deadlock_sweeps_border() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	board.fill(BlockCodes.BLACK)
	actions.state.set_board(board)
	for side in 3:
		actions.state.set_slot(side, PackedInt32Array([1, 1, 1, 1, 1]))
	actions.state.set_dock(PackedInt32Array([1, 1, 1, 1, 1]))
	actions.park(BoardSpec.LEFT)
	assert_true(actions.revive())
	var blacks: int = 0
	for code in actions.state.board:
		if code == BlockCodes.BLACK:
			blacks += 1
	assert_eq(actions.state.board[0], BlockCodes.EMPTY)
	assert_eq(actions.state.board[24], BlockCodes.EMPTY)
	assert_eq(blacks, 1)
	assert_true(actions.state.all_slots_full(), "bars stay on the slots")
	assert_false(actions.is_deadlocked())

func test_run_stats_track_best_streak_and_lines() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	for i in 3:
		board[i] = BlockCodes.BLUE
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.BOTTOM, PackedInt32Array([0, 0, 0, 2, 0]))
	actions.state.start_clock()
	actions.fire(BoardSpec.BOTTOM)
	assert_eq(actions.state.lines_cleared, 1)
	assert_eq(actions.state.best_streak, 1)
	assert_eq(actions.state.turns_played(), 1)

func test_fire_started_gives_old_board_before_state_changes() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[11] = BlockCodes.RED
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	_fire_started_count = 0
	actions.fire_started.connect(_on_fire_started)
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(_fire_started_count, 1)
	assert_eq(_board_before_seen[11], BlockCodes.RED)
	assert_eq(actions.state.board[11], BlockCodes.EMPTY)

func test_rejected_fire_does_not_emit_fire_started() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[1] = BlockCodes.RED
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([0, 4, 0, 0, 0]))
	_fire_started_count = 0
	actions.fire_started.connect(_on_fire_started)
	assert_false(actions.fire(BoardSpec.TOP))
	assert_eq(_fire_started_count, 0)

func test_park_started_gives_old_dock_before_state_changes() -> void:
	var actions: GameActions = _make()
	_parked_actions = actions
	var dock_before: PackedInt32Array = actions.state.dock.duplicate()
	_park_started_count = 0
	actions.park_started.connect(_on_park_started)
	assert_true(actions.park(BoardSpec.RIGHT))
	assert_eq(_park_started_count, 1)
	assert_eq(_park_bar_seen, dock_before)
	assert_false(_slot_during_park)
	assert_true(actions.state.has_bar(BoardSpec.RIGHT))

func test_failed_park_does_not_emit_park_started() -> void:
	var actions: GameActions = _make()
	_parked_actions = actions
	actions.park(BoardSpec.TOP)
	_park_started_count = 0
	actions.park_started.connect(_on_park_started)
	assert_false(actions.park(BoardSpec.TOP))
	assert_eq(_park_started_count, 0)

var _rotated_sides: Array[int] = []

func _on_rotated(side: int, _steps: int) -> void:
	_rotated_sides.append(side)

func test_rotate_emits_rotated_signal() -> void:
	var actions: GameActions = _make()
	actions.rotated.connect(_on_rotated)
	actions.park(BoardSpec.BOTTOM)
	actions.rotate(BoardSpec.BOTTOM, 1)
	assert_eq(_rotated_sides.size(), 1)
	assert_eq(_rotated_sides[0], BoardSpec.BOTTOM)
