extends TestCase

func _empty_board() -> PackedInt32Array:
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	return board

func test_four_in_a_row_clears_with_250_bonus() -> void:
	var board: PackedInt32Array = _empty_board()
	for i in 4:
		board[i] = BlockCodes.RED
	var result: LineClearResult = LineClear.scan(GameConfig.new(), board)
	assert_eq(result.cleared, PackedInt32Array([0, 1, 2, 3]))
	assert_eq(result.bonus, 250)
	assert_eq(result.lines, 1)

func test_full_column_gives_400() -> void:
	var board: PackedInt32Array = _empty_board()
	for row in 5:
		board[row * 5 + 2] = BlockCodes.GREEN
	var result: LineClearResult = LineClear.scan(GameConfig.new(), board)
	assert_eq(result.bonus, 400)
	assert_eq(result.cleared.size(), 5)

func test_three_in_a_row_does_nothing() -> void:
	var board: PackedInt32Array = _empty_board()
	for i in 3:
		board[i] = BlockCodes.BLUE
	assert_eq(LineClear.scan(GameConfig.new(), board).lines, 0)

func test_white_and_black_never_form_lines() -> void:
	var board: PackedInt32Array = _empty_board()
	for i in 5:
		board[i] = BlockCodes.WHITE
		board[5 + i] = BlockCodes.BLACK
	assert_eq(LineClear.scan(GameConfig.new(), board).lines, 0)

func test_different_colors_do_not_join() -> void:
	var board: PackedInt32Array = PackedInt32Array([BlockCodes.RED, BlockCodes.RED, BlockCodes.ORANGE, BlockCodes.ORANGE, BlockCodes.RED])
	board.resize(BoardSpec.CELL_COUNT)
	assert_eq(LineClear.scan(GameConfig.new(), board).lines, 0)

func test_stacks_with_a_shared_color_form_a_line_and_lose_that_layer() -> void:
	var board: PackedInt32Array = _empty_board()
	board[0] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)
	board[1] = BlockCodes.RED
	board[2] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	board[3] = BlockCodes.make_stack(BlockCodes.BLUE, BlockCodes.RED)
	var config: GameConfig = GameConfig.new()
	var result: LineClearResult = LineClear.scan(config, board)
	assert_eq(result.lines, 1)
	assert_eq(result.bonus, 250)
	var after: PackedInt32Array = LineClear.apply(board, result)
	assert_eq(after[0], BlockCodes.BLUE)
	assert_eq(after[1], BlockCodes.EMPTY)
	assert_eq(after[2], BlockCodes.YELLOW)
	assert_eq(after[3], BlockCodes.BLUE)
	assert_eq(board[0], BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE), "apply works on a copy")

func test_four_identical_stacks_make_two_lines_and_vanish() -> void:
	var board: PackedInt32Array = _empty_board()
	var stack: int = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	for i in 4:
		board[i] = stack
	var result: LineClearResult = LineClear.scan(GameConfig.new(), board)
	assert_eq(result.lines, 2)
	assert_eq(result.bonus, 500)
	var after: PackedInt32Array = LineClear.apply(board, result)
	for i in 4:
		assert_eq(after[i], BlockCodes.EMPTY)

func test_a_white_block_interrupts_the_run() -> void:
	var board: PackedInt32Array = _empty_board()
	board[0] = BlockCodes.RED
	board[1] = BlockCodes.RED
	board[2] = BlockCodes.WHITE
	board[3] = BlockCodes.RED
	board[4] = BlockCodes.RED
	assert_eq(LineClear.scan(GameConfig.new(), board).lines, 0)

func test_crossing_lines_share_the_intersection() -> void:
	var board: PackedInt32Array = _empty_board()
	for i in 4:
		board[10 + i] = BlockCodes.RED
		board[i * 5] = BlockCodes.RED
	var result: LineClearResult = LineClear.scan(GameConfig.new(), board)
	assert_eq(result.lines, 2)
	assert_eq(result.bonus, 500)
	assert_eq(result.cleared.size(), 7)
