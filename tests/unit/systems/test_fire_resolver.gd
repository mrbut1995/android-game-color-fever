extends TestCase

func _empty_board() -> PackedInt32Array:
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	return board

func test_block_on_empty_lane_lands_at_far_edge() -> void:
	var result: FireResult = FireResolver.resolve(GameConfig.new(), _empty_board(), BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	assert_false(result.rejected)
	assert_eq(result.board[20], BlockCodes.RED)
	assert_eq(result.hits, 0)
	assert_eq(result.color_blocks, 1)
	assert_false(result.is_perfect())

func test_same_color_destroys_and_scores() -> void:
	var board: PackedInt32Array = _empty_board()
	board[11] = BlockCodes.RED
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	assert_eq(result.board[11], BlockCodes.EMPTY)
	assert_eq(result.hit_score, 20)
	assert_true(result.is_perfect())

func test_strip_layer_scores_25() -> void:
	var board: PackedInt32Array = _empty_board()
	board[11] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	assert_eq(result.board[11], BlockCodes.BLUE)
	assert_eq(result.hit_score, 25)

func test_blocked_block_stops_before_obstacle() -> void:
	var board: PackedInt32Array = _empty_board()
	board[11] = BlockCodes.BLUE
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	assert_eq(result.board[6], BlockCodes.RED)
	assert_eq(result.board[11], BlockCodes.BLUE)
	assert_eq(result.hits, 0)

func test_blocked_at_gate_rejects_and_keeps_board() -> void:
	var board: PackedInt32Array = _empty_board()
	board[1] = BlockCodes.BLUE
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	assert_true(result.rejected)
	assert_eq(result.board, board)
	assert_eq(result.hit_score, 0)

func test_black_block_is_not_a_color_block() -> void:
	var result: FireResult = FireResolver.resolve(GameConfig.new(), _empty_board(), BoardSpec.LEFT, PackedInt32Array([8, 0, 0, 0, 0]))
	assert_eq(result.color_blocks, 0)
	assert_false(result.is_perfect())

func test_fire_from_right_uses_mirrored_depth() -> void:
	var board: PackedInt32Array = _empty_board()
	board[14] = BlockCodes.YELLOW
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.RIGHT, PackedInt32Array([0, 0, 4, 0, 0]))
	assert_eq(result.board[14], BlockCodes.EMPTY)
	assert_eq(result.hits, 1)

func test_lane_fx_land_on_empty_lane() -> void:
	var result: FireResult = FireResolver.resolve(GameConfig.new(), _empty_board(), BoardSpec.TOP, PackedInt32Array([1, 0, 0, 0, 0]))
	assert_eq(result.lanes.size(), 1)
	var fx: LaneFx = result.lanes[0]
	assert_eq(fx.kind, LaneFx.Kind.LAND)
	assert_eq(fx.stop_depth, BoardSpec.GRID_SIZE - 1)
	assert_eq(fx.target_depth, -1)

func test_lane_fx_same_color_is_destroy() -> void:
	var board: PackedInt32Array = _empty_board()
	board[11] = BlockCodes.RED
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, 1, 0, 0, 0]))
	var fx: LaneFx = result.lanes[0]
	assert_eq(fx.kind, LaneFx.Kind.DESTROY)
	assert_eq(fx.stop_depth, 2)
	assert_eq(fx.target_depth, 2)
	assert_eq(fx.result_code, BlockCodes.EMPTY)

func test_lane_fx_strip_keeps_remainder_color() -> void:
	var board: PackedInt32Array = _empty_board()
	board[11] = BlockCodes.make_stack(BlockCodes.BLUE, BlockCodes.YELLOW)
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, 2, 0, 0, 0]))
	var fx: LaneFx = result.lanes[0]
	assert_eq(fx.kind, LaneFx.Kind.STRIP)
	assert_eq(fx.target_code, BlockCodes.make_stack(BlockCodes.BLUE, BlockCodes.YELLOW))
	assert_eq(fx.result_code, BlockCodes.YELLOW)

func test_lane_fx_blocked_stops_one_cell_before_target() -> void:
	var board: PackedInt32Array = _empty_board()
	board[11] = BlockCodes.RED
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, 4, 0, 0, 0]))
	var fx: LaneFx = result.lanes[0]
	assert_eq(fx.kind, LaneFx.Kind.BLOCKED)
	assert_eq(fx.stop_depth, 1)
	assert_eq(fx.target_depth, 2)
	assert_eq(fx.result_code, BlockCodes.RED)

func test_lane_fx_empty_when_rejected() -> void:
	var board: PackedInt32Array = _empty_board()
	board[1] = BlockCodes.RED
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, 4, 0, 0, 0]))
	assert_true(result.rejected)
	assert_true(result.lanes.is_empty())

func test_split_keeps_target_residual_and_puts_shot_residual_in_front() -> void:
	var board: PackedInt32Array = _empty_board()
	board[11] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	var shot: int = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, shot, 0, 0, 0]))
	assert_false(result.rejected)
	assert_eq(result.board[11], BlockCodes.YELLOW)
	assert_eq(result.board[6], BlockCodes.BLUE)
	assert_eq(result.hit_score, 25)
	assert_eq(result.destroyed, 0)
	assert_eq(result.hits, 1)
	var fx: LaneFx = result.lanes[0]
	assert_eq(fx.kind, LaneFx.Kind.STRIP)
	assert_eq(fx.residual_code, BlockCodes.BLUE)
	assert_eq(fx.result_code, BlockCodes.YELLOW)

func test_split_at_the_outer_row_rejects_the_shot() -> void:
	var board: PackedInt32Array = _empty_board()
	board[1] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	var shot: int = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, shot, 0, 0, 0]))
	assert_true(result.rejected)
	assert_eq(result.board, board)

func test_stack_shot_into_a_matching_basic_leaves_its_remainder_in_the_cell() -> void:
	var board: PackedInt32Array = _empty_board()
	board[11] = BlockCodes.YELLOW
	var shot: int = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, shot, 0, 0, 0]))
	assert_eq(result.board[11], BlockCodes.RED)
	assert_eq(result.hit_score, 25)

func test_identical_stacks_destroy_for_40() -> void:
	var board: PackedInt32Array = _empty_board()
	var stack: int = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	board[11] = stack
	var result: FireResult = FireResolver.resolve(GameConfig.new(), board, BoardSpec.TOP, PackedInt32Array([0, stack, 0, 0, 0]))
	assert_eq(result.board[11], BlockCodes.EMPTY)
	assert_eq(result.hit_score, 40)
	assert_eq(result.destroyed, 1)
