extends TestCase

func _board() -> PackedInt32Array:
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	return board

func _stage(color_count: int) -> StageDefinition:
	var stage: StageDefinition = StageDefinition.new()
	stage.color_count = color_count
	return stage

func test_empty_board_is_clear() -> void:
	assert_true(BoardClear.is_clear(_board()))

func test_only_black_blocks_still_counts_as_clear() -> void:
	var board: PackedInt32Array = _board()
	board[3] = BlockCodes.BLACK
	board[20] = BlockCodes.BLACK
	assert_true(BoardClear.is_clear(board))

func test_any_other_block_stops_the_clear() -> void:
	for code in [BlockCodes.RED, BlockCodes.WHITE, BlockCodes.LOCK, BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)]:
		var board: PackedInt32Array = _board()
		board[12] = code
		assert_false(BoardClear.is_clear(board))

func test_plan_fills_the_four_middle_cells_first() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1
	var plan: SpawnPlan = BoardClear.plan(GameConfig.new(), _stage(3), _board(), rng)
	assert_eq(plan.cells.size(), GameConfig.new().board_clear_count)
	for cell in [7, 11, 13, 17]:
		assert_true(plan.has_cell(cell))

func test_plan_uses_only_stage_basic_colors_and_skips_occupied_cells() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2
	var board: PackedInt32Array = _board()
	board[7] = BlockCodes.BLACK
	var plan: SpawnPlan = BoardClear.plan(GameConfig.new(), _stage(3), board, rng)
	assert_false(plan.has_cell(7))
	var allowed: Array[int] = BarGenerator.stage_colors(_stage(3))
	for code in plan.codes:
		assert_true(allowed.has(code))

func test_place_writes_the_plan_on_a_copy() -> void:
	var plan: SpawnPlan = SpawnPlan.new()
	plan.add(12, BlockCodes.BLUE)
	var board: PackedInt32Array = _board()
	var placed: PackedInt32Array = BoardClear.place(board, plan)
	assert_eq(placed[12], BlockCodes.BLUE)
	assert_eq(board[12], BlockCodes.EMPTY)
