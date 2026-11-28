extends TestCase

func test_resolve_white_destroys_anything() -> void:
	assert_eq(LaneRules.resolve(BlockCodes.WHITE, BlockCodes.BLACK), LaneRules.Outcome.DESTROY)
	assert_eq(LaneRules.resolve(BlockCodes.RED, BlockCodes.WHITE), LaneRules.Outcome.DESTROY)
	assert_eq(LaneRules.resolve(BlockCodes.WHITE, BlockCodes.WHITE), LaneRules.Outcome.DESTROY)

func test_resolve_black_blocks_colors() -> void:
	assert_eq(LaneRules.resolve(BlockCodes.RED, BlockCodes.BLACK), LaneRules.Outcome.BLOCKED)
	assert_eq(LaneRules.resolve(BlockCodes.BLACK, BlockCodes.PURPLE), LaneRules.Outcome.BLOCKED)

func test_resolve_same_color_destroys() -> void:
	assert_eq(LaneRules.resolve(BlockCodes.BLUE, BlockCodes.BLUE), LaneRules.Outcome.DESTROY)
	assert_eq(LaneRules.resolve(BlockCodes.ORANGE, BlockCodes.ORANGE), LaneRules.Outcome.DESTROY)

func test_resolve_basic_vs_mixed_strips_only_when_component() -> void:
	assert_eq(LaneRules.resolve(BlockCodes.RED, BlockCodes.PURPLE), LaneRules.Outcome.STRIP)
	assert_eq(LaneRules.resolve(BlockCodes.PURPLE, BlockCodes.BLUE), LaneRules.Outcome.STRIP)
	assert_eq(LaneRules.resolve(BlockCodes.YELLOW, BlockCodes.PURPLE), LaneRules.Outcome.BLOCKED)

func test_resolve_other_pairs_block() -> void:
	assert_eq(LaneRules.resolve(BlockCodes.RED, BlockCodes.BLUE), LaneRules.Outcome.BLOCKED)
	assert_eq(LaneRules.resolve(BlockCodes.PURPLE, BlockCodes.ORANGE), LaneRules.Outcome.BLOCKED)

func test_value_after_strip_destroy_blocked() -> void:
	assert_eq(LaneRules.value_after(BlockCodes.RED, BlockCodes.PURPLE, LaneRules.Outcome.STRIP), BlockCodes.BLUE)
	assert_eq(LaneRules.value_after(BlockCodes.ORANGE, BlockCodes.YELLOW, LaneRules.Outcome.STRIP), BlockCodes.RED)
	assert_eq(LaneRules.value_after(BlockCodes.RED, BlockCodes.RED, LaneRules.Outcome.DESTROY), BlockCodes.EMPTY)
	assert_eq(LaneRules.value_after(BlockCodes.RED, BlockCodes.BLUE, LaneRules.Outcome.BLOCKED), BlockCodes.BLUE)

func test_board_index_top_runs_down_the_column() -> void:
	assert_eq(LaneRules.board_index(BoardSpec.TOP, 2, 0), 2)
	assert_eq(LaneRules.board_index(BoardSpec.TOP, 2, 4), 22)

func test_board_index_bottom_runs_up_the_column() -> void:
	assert_eq(LaneRules.board_index(BoardSpec.BOTTOM, 2, 0), 22)
	assert_eq(LaneRules.board_index(BoardSpec.BOTTOM, 2, 4), 2)

func test_board_index_left_runs_right_along_the_row() -> void:
	assert_eq(LaneRules.board_index(BoardSpec.LEFT, 2, 0), 10)
	assert_eq(LaneRules.board_index(BoardSpec.LEFT, 2, 4), 14)

func test_board_index_right_runs_left_along_the_row() -> void:
	assert_eq(LaneRules.board_index(BoardSpec.RIGHT, 2, 0), 14)
	assert_eq(LaneRules.board_index(BoardSpec.RIGHT, 2, 4), 10)

func test_first_block_depth_each_side_and_empty_lane() -> void:
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	for side in BoardSpec.SLOT_COUNT:
		assert_eq(LaneRules.first_block_depth(board, side, 2), -1)
	board[12] = BlockCodes.RED
	for side in BoardSpec.SLOT_COUNT:
		assert_eq(LaneRules.first_block_depth(board, side, 2), 2)

func test_rotate_bar_wraps_around() -> void:
	var bar: PackedInt32Array = PackedInt32Array([1, 2, 0, 0, 4])
	assert_eq(LaneRules.rotate_bar(bar, 1), PackedInt32Array([4, 1, 2, 0, 0]))
	assert_eq(LaneRules.rotate_bar(bar, -1), PackedInt32Array([2, 0, 0, 4, 1]))
	assert_eq(LaneRules.rotate_bar(bar, 5), bar)
