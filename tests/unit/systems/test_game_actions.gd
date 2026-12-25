extends TestCase

var _fire_started_count: int = 0
var _board_before_seen: PackedInt32Array = PackedInt32Array()
var _park_started_count: int = 0
var _park_bar_seen: PackedInt32Array = PackedInt32Array()
var _slot_during_park: bool = true
var _parked_actions: GameActions
var _denied_count: int = 0
var _spawned_count: int = 0
## Ô góc luôn có một khối vàng để các test bắn phá khối không vô tình xoá sạch board.
const ANCHOR_CELL: int = 24

func _on_rotate_denied(_side: int) -> void:
	_denied_count += 1

func _on_spawned(_cells: PackedInt32Array, _codes: PackedInt32Array, _line: LineClearResult, _gained: int) -> void:
	_spawned_count += 1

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
	board[ANCHOR_CELL] = BlockCodes.YELLOW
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
	board[ANCHOR_CELL] = BlockCodes.YELLOW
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

func test_border_sweep_reports_the_swept_blocks() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	board.fill(BlockCodes.BLUE)
	actions.state.set_board(board)
	for side in 3:
		actions.state.set_slot(side, PackedInt32Array([1, 1, 1, 1, 1]))
	actions.state.set_dock(PackedInt32Array([1, 1, 1, 1, 1]))
	actions.park(BoardSpec.LEFT)
	actions.border_swept.connect(_on_border_swept)
	assert_true(actions.revive())
	assert_eq(_swept_cells.size(), 16, "16 ô viền bị quét")
	assert_eq(_swept_codes.size(), 16)
	assert_eq(_swept_codes[0], BlockCodes.BLUE)

var _swept_cells: PackedInt32Array = PackedInt32Array()
var _swept_codes: PackedInt32Array = PackedInt32Array()

func _on_border_swept(cells: PackedInt32Array, codes: PackedInt32Array) -> void:
	_swept_cells = cells
	_swept_codes = codes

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
	board[ANCHOR_CELL] = BlockCodes.YELLOW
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

func test_rotate_costs_one_segment_per_step() -> void:
	var actions: GameActions = _make()
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	assert_eq(actions.state.rotation_left, 10)
	assert_eq(actions.rotate(BoardSpec.TOP, 2), 2)
	assert_eq(actions.state.rotation_left, 8)
	assert_eq(actions.rotate(BoardSpec.TOP, -1), -1)
	assert_eq(actions.state.rotation_left, 7)

func test_rotate_is_denied_without_segments() -> void:
	var actions: GameActions = _make()
	_denied_count = 0
	actions.rotate_denied.connect(_on_rotate_denied)
	var bar: PackedInt32Array = PackedInt32Array([1, 0, 0, 0, 0])
	actions.state.set_slot(BoardSpec.TOP, bar)
	actions.state.spend_rotation(10)
	assert_eq(actions.rotate(BoardSpec.TOP, 1), 0)
	assert_eq(actions.state.slots[BoardSpec.TOP], bar, "bar unchanged")
	assert_eq(actions.state.rotation_left, 0, "denied rotation costs nothing")
	assert_eq(_denied_count, 1)

func test_lock_cannot_wrap_over_the_edge() -> void:
	var actions: GameActions = _make()
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([BlockCodes.LOCK, 1, 0, 0, 0]))
	assert_eq(actions.rotate(BoardSpec.TOP, -1), 0)
	assert_eq(actions.state.rotation_left, 10)
	assert_eq(actions.rotate(BoardSpec.TOP, 1), 1)
	assert_eq(actions.state.slots[BoardSpec.TOP], PackedInt32Array([0, BlockCodes.LOCK, 1, 0, 0]))
	assert_eq(actions.state.rotation_left, 9)

func test_lock_lane_does_not_fire_or_count_as_colour() -> void:
	var actions: GameActions = _make()
	actions.state.set_board(_blank_board())
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([BlockCodes.LOCK, 1, 0, 0, 0]))
	var result: FireResult = FireResolver.resolve(actions.state.config, actions.state.board, BoardSpec.TOP, actions.state.slots[BoardSpec.TOP])
	assert_eq(result.color_blocks, 1)
	assert_eq(result.board[LaneRules.board_index(BoardSpec.TOP, 0, 4)], BlockCodes.EMPTY)

## Bắn một thanh [1,...] vào board có sẵn `blocks` khối cùng màu đỏ ở đầu các làn (mỗi làn bị phá một khối).
func _destroy_shot(actions: GameActions, destroyed: int, spend: int) -> void:
	var board: PackedInt32Array = _blank_board()
	var bar: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0])
	for lane in destroyed:
		board[LaneRules.board_index(BoardSpec.TOP, lane, 4)] = BlockCodes.RED
		bar[lane] = BlockCodes.RED
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, bar)
	actions.state.spend_rotation(spend)

func test_destroying_blocks_refills_one_segment_each() -> void:
	var actions: GameActions = _make()
	_destroy_shot(actions, 2, 6)
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.rotation_left, 6, "10 - 6 + 2 destroyed")

func test_refill_is_capped_per_shot() -> void:
	var actions: GameActions = _make()
	_destroy_shot(actions, 5, 8)
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.rotation_left, 5, "10 - 8 + cap of 3")

func test_landing_without_destroying_does_not_refill() -> void:
	var actions: GameActions = _make()
	actions.state.set_board(_blank_board())
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	actions.state.spend_rotation(4)
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.rotation_left, 6, "no destroyed block, no refill")

func test_strip_does_not_refill() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[LaneRules.board_index(BoardSpec.TOP, 0, 4)] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([BlockCodes.RED, 0, 0, 0, 0]))
	actions.state.spend_rotation(5)
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.rotation_left, 5, "peeling a layer is not destroying")

func test_rotation_floor_after_an_accepted_shot() -> void:
	var actions: GameActions = _make()
	actions.state.set_board(_blank_board())
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	actions.state.spend_rotation(10)
	assert_eq(actions.state.rotation_left, 0)
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.rotation_left, 1, "floor of one segment")
	actions.state.refill_rotation(99)
	assert_eq(actions.state.rotation_left, 10, "never above the max")

func test_rejected_shot_does_not_refill() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[LaneRules.board_index(BoardSpec.TOP, 0, 0)] = BlockCodes.BLACK
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	actions.state.spend_rotation(5)
	assert_false(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.rotation_left, 5)

func test_deadlock_counts_only_reachable_rotations() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	for lane in BoardSpec.BAR_SIZE:
		board[LaneRules.board_index(BoardSpec.TOP, lane, 0)] = BlockCodes.BLACK
	board[LaneRules.board_index(BoardSpec.TOP, 4, 0)] = BlockCodes.EMPTY
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	assert_true(actions.has_valid_shot(BoardSpec.TOP), "one step back reaches the open lane")
	actions.state.spend_rotation(1)
	assert_true(actions.has_valid_shot(BoardSpec.TOP), "still reachable with segments left")
	actions.state.spend_rotation(9)
	assert_false(actions.has_valid_shot(BoardSpec.TOP), "no segments left: only the current state counts")

func test_spawn_is_previewed_then_placed() -> void:
	var config: GameConfig = GameConfig.new()
	var stage: StageDefinition = StageDefinition.new()
	stage.max_turn = -1
	stage.spawn_every_n = 2
	config.stages.append(stage)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 21
	var actions: GameActions = GameActions.new(GameStateFactory.new_run(config, rng), rng)
	_spawned_count = 0
	actions.spawned.connect(_on_spawned)
	actions.state.set_board(_blank_board())
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	assert_true(actions.fire(BoardSpec.TOP))
	assert_false(actions.state.spawn_preview.is_empty(), "preview appears one turn before spawn")
	var cell: int = actions.state.spawn_preview.cells[0]
	var code: int = actions.state.spawn_preview.codes[0]
	var lane: int = 1 if cell != 21 else 2
	var bar: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0])
	bar[lane] = 2
	actions.state.set_slot(BoardSpec.TOP, bar)
	assert_true(actions.fire(BoardSpec.TOP))
	assert_true(actions.state.spawn_preview.is_empty())
	assert_eq(_spawned_count, 1)
	assert_eq(actions.state.board[cell], code)

func test_revive_refills_rotation_and_clears_preview() -> void:
	var actions: GameActions = _make()
	var plan: SpawnPlan = SpawnPlan.new()
	plan.add(0, BlockCodes.RED)
	actions.state.set_spawn_preview(plan)
	actions.park(BoardSpec.TOP)
	actions.state.spend_rotation(8)
	actions.tick(actions.state.time_left + 0.1)
	assert_true(actions.revive())
	assert_eq(actions.state.rotation_left, 10)
	assert_true(actions.state.spawn_preview.is_empty())


func test_clearing_the_board_gives_bonus_streak_and_four_new_blocks() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[11] = BlockCodes.RED
	board[ANCHOR_CELL] = BlockCodes.BLACK
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	actions.state.set_progress(0, 0, 5)
	actions.state.start_clock()
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.streak, 3, "1 for the hit + 2 for clearing the board")
	assert_eq(actions.state.score, roundi(float(20 + 30 + 400) * actions.state.multiplier()))
	var colored: int = 0
	for code in actions.state.board:
		if BlockCodes.is_basic(code):
			colored += 1
	assert_eq(colored, 4, "four fresh basic blocks")
	assert_eq(actions.state.board[ANCHOR_CELL], BlockCodes.BLACK, "black stays")
	assert_true(actions.stats.board_cleared)

func test_board_cleared_signal_reports_the_new_blocks() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[11] = BlockCodes.RED
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	actions.board_cleared.connect(_on_board_cleared)
	_cleared_cells = PackedInt32Array()
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(_cleared_cells.size(), 4)

var _cleared_cells: PackedInt32Array = PackedInt32Array()

func _on_board_cleared(cells: PackedInt32Array, _codes: PackedInt32Array) -> void:
	_cleared_cells = cells

func test_stack_split_places_the_shot_residual_in_front() -> void:
	var actions: GameActions = _make()
	var board: PackedInt32Array = _blank_board()
	board[LaneRules.board_index(BoardSpec.TOP, 0, 3)] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	board[ANCHOR_CELL] = BlockCodes.GREEN
	actions.state.set_board(board)
	actions.state.set_slot(BoardSpec.TOP, PackedInt32Array([BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE), 0, 0, 0, 0]))
	assert_true(actions.fire(BoardSpec.TOP))
	assert_eq(actions.state.board[LaneRules.board_index(BoardSpec.TOP, 0, 3)], BlockCodes.YELLOW)
	assert_eq(actions.state.board[LaneRules.board_index(BoardSpec.TOP, 0, 2)], BlockCodes.BLUE)
