extends TestCase

var _ran_out_count: int = 0
var _board_changed_count: int = 0
var _last_ratio: float = -1.0

func _bar(code: int) -> PackedInt32Array:
	var bar: PackedInt32Array = PackedInt32Array()
	bar.resize(BoardSpec.BAR_SIZE)
	bar[0] = code
	return bar

func _on_ran_out() -> void:
	_ran_out_count += 1

func _on_board_changed() -> void:
	_board_changed_count += 1

func _on_time_changed(ratio: float) -> void:
	_last_ratio = ratio

func test_new_state_has_full_clock_that_is_not_running() -> void:
	var state: GameState = GameState.new(GameConfig.new())
	assert_almost_eq(state.time_left, TurnTimer.turn_time(state.config, 1))
	assert_almost_eq(state.time_ratio(), 1.0)
	state.advance_time(5.0)
	assert_almost_eq(state.time_ratio(), 1.0, 0.001, "clock must wait for the first bar")

func test_advance_time_drains_clock_after_start() -> void:
	var state: GameState = GameState.new(GameConfig.new())
	state.start_clock()
	var before: float = state.time_left
	state.advance_time(1.0)
	assert_almost_eq(state.time_left, before - 1.0)
	assert_almost_eq(state.time_ratio(), (before - 1.0) / state.time_total)

func test_time_ran_out_fires_once_and_stops_clock() -> void:
	var state: GameState = GameState.new(GameConfig.new())
	state.time_ran_out.connect(_on_ran_out)
	state.start_clock()
	state.advance_time(state.time_total + 1.0)
	state.advance_time(1.0)
	assert_eq(_ran_out_count, 1)
	assert_false(state.clock_running)
	assert_almost_eq(state.time_ratio(), 0.0)

func test_refill_time_restores_clock_and_emits_ratio() -> void:
	var state: GameState = GameState.new(GameConfig.new())
	state.time_changed.connect(_on_time_changed)
	state.start_clock()
	state.advance_time(3.0)
	state.refill_time(0.0)
	assert_almost_eq(state.time_ratio(), 1.0)
	assert_almost_eq(_last_ratio, 1.0)

func test_multiplier_follows_streak_and_cap() -> void:
	var state: GameState = GameState.new(GameConfig.new())
	assert_almost_eq(state.multiplier(), 1.0)
	state.set_progress(0, 4, 1)
	assert_almost_eq(state.multiplier(), 1.6)
	state.set_progress(0, 99, 1)
	assert_almost_eq(state.multiplier(), 2.5)

func test_select_slot_requires_a_bar() -> void:
	var state: GameState = GameState.new(GameConfig.new())
	state.select_slot(BoardSpec.RIGHT)
	assert_eq(state.selected_slot, -1)
	state.set_slot(BoardSpec.RIGHT, _bar(BlockCodes.RED))
	state.select_slot(BoardSpec.RIGHT)
	assert_eq(state.selected_slot, BoardSpec.RIGHT)
	state.clear_slot(BoardSpec.RIGHT)
	assert_eq(state.selected_slot, -1)

func test_all_slots_full_only_when_every_side_has_a_bar() -> void:
	var state: GameState = GameState.new(GameConfig.new())
	for side in BoardSpec.SLOT_COUNT:
		assert_false(state.all_slots_full())
		state.set_slot(side, _bar(BlockCodes.BLUE))
	assert_true(state.all_slots_full())
	state.clear_slot(BoardSpec.BOTTOM)
	assert_false(state.all_slots_full())

func test_set_board_copies_cells_and_emits() -> void:
	var state: GameState = GameState.new(GameConfig.new())
	state.board_changed.connect(_on_board_changed)
	var cells: PackedInt32Array = PackedInt32Array()
	cells.resize(BoardSpec.CELL_COUNT)
	cells[7] = BlockCodes.GREEN
	state.set_board(cells)
	cells[7] = BlockCodes.RED
	assert_eq(state.board[7], BlockCodes.GREEN)
	assert_eq(_board_changed_count, 1)
