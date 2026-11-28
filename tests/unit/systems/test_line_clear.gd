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

func test_different_mixed_colors_do_not_join() -> void:
	var board: PackedInt32Array = PackedInt32Array([3, 3, 5, 5, 0])
	board.resize(BoardSpec.CELL_COUNT)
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
