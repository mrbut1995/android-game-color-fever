extends TestCase

const CENTER: int = 12

func _empty_board() -> PackedInt32Array:
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	return board

## Thanh có đúng một khối `code` ở làn 2.
func _bar_lane2(code: int) -> PackedInt32Array:
	var bar: PackedInt32Array = PackedInt32Array()
	bar.resize(BoardSpec.BAR_SIZE)
	bar[2] = code
	return bar

func test_blocked_lane_top_lands_before_obstacle() -> void:
	var board: PackedInt32Array = _empty_board()
	board[CENTER] = BlockCodes.BLUE
	var map: GhostMap = GhostPreview.build(board, BoardSpec.TOP, _bar_lane2(BlockCodes.RED))
	assert_eq(map.kinds[2], GhostMap.Kind.BEAM)
	assert_eq(map.kinds[7], GhostMap.Kind.LANDING)
	assert_eq(map.colors[7], BlockCodes.RED)
	assert_eq(map.kinds[CENTER], GhostMap.Kind.NONE)
	assert_false(map.overflow)

func test_blocked_lane_bottom_lands_before_obstacle() -> void:
	var board: PackedInt32Array = _empty_board()
	board[CENTER] = BlockCodes.BLUE
	var map: GhostMap = GhostPreview.build(board, BoardSpec.BOTTOM, _bar_lane2(BlockCodes.RED))
	assert_eq(map.kinds[22], GhostMap.Kind.BEAM)
	assert_eq(map.kinds[17], GhostMap.Kind.LANDING)
	assert_false(map.overflow)

func test_blocked_lane_left_lands_before_obstacle() -> void:
	var board: PackedInt32Array = _empty_board()
	board[CENTER] = BlockCodes.BLUE
	var map: GhostMap = GhostPreview.build(board, BoardSpec.LEFT, _bar_lane2(BlockCodes.RED))
	assert_eq(map.kinds[10], GhostMap.Kind.BEAM)
	assert_eq(map.kinds[11], GhostMap.Kind.LANDING)
	assert_false(map.overflow)

func test_blocked_lane_right_lands_before_obstacle() -> void:
	var board: PackedInt32Array = _empty_board()
	board[CENTER] = BlockCodes.BLUE
	var map: GhostMap = GhostPreview.build(board, BoardSpec.RIGHT, _bar_lane2(BlockCodes.RED))
	assert_eq(map.kinds[14], GhostMap.Kind.BEAM)
	assert_eq(map.kinds[13], GhostMap.Kind.LANDING)
	assert_false(map.overflow)

func test_empty_lane_lands_at_far_edge_for_every_side() -> void:
	var expected_landing: Array[int] = [22, 10, 2, 14]
	for side in BoardSpec.SLOT_COUNT:
		var map: GhostMap = GhostPreview.build(_empty_board(), side, _bar_lane2(BlockCodes.WHITE))
		assert_eq(map.kinds[expected_landing[side]], GhostMap.Kind.LANDING, "side %d" % side)
		assert_eq(map.colors[expected_landing[side]], BlockCodes.WHITE)

func test_same_color_marks_destroy_with_target_color() -> void:
	var board: PackedInt32Array = _empty_board()
	board[CENTER] = BlockCodes.RED
	var map: GhostMap = GhostPreview.build(board, BoardSpec.TOP, _bar_lane2(BlockCodes.RED))
	assert_eq(map.kinds[CENTER], GhostMap.Kind.DESTROY)
	assert_eq(map.colors[CENTER], BlockCodes.RED)
	assert_false(map.overflow)

func test_strip_marks_shift_with_resulting_color() -> void:
	var board: PackedInt32Array = _empty_board()
	board[CENTER] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)
	var map: GhostMap = GhostPreview.build(board, BoardSpec.TOP, _bar_lane2(BlockCodes.RED))
	assert_eq(map.kinds[CENTER], GhostMap.Kind.SHIFT)
	assert_eq(map.colors[CENTER], BlockCodes.BLUE)

func test_blocked_at_entry_marks_warn_and_overflow() -> void:
	var board: PackedInt32Array = _empty_board()
	board[2] = BlockCodes.BLACK
	var map: GhostMap = GhostPreview.build(board, BoardSpec.TOP, _bar_lane2(BlockCodes.RED))
	assert_eq(map.kinds[2], GhostMap.Kind.WARN)
	assert_true(map.overflow)

func test_destroy_at_entry_is_not_overflow() -> void:
	var board: PackedInt32Array = _empty_board()
	board[2] = BlockCodes.RED
	var map: GhostMap = GhostPreview.build(board, BoardSpec.TOP, _bar_lane2(BlockCodes.RED))
	assert_eq(map.kinds[2], GhostMap.Kind.DESTROY)
	assert_false(map.overflow)

func test_empty_bar_marks_nothing() -> void:
	var board: PackedInt32Array = _empty_board()
	board[CENTER] = BlockCodes.RED
	var map: GhostMap = GhostPreview.build(board, BoardSpec.LEFT, _bar_lane2(BlockCodes.EMPTY))
	for kind in map.kinds:
		assert_eq(kind, GhostMap.Kind.NONE)

func test_ghost_map_keeps_higher_priority_layer() -> void:
	var map: GhostMap = GhostMap.new()
	map.apply(5, GhostMap.Kind.BEAM, BlockCodes.RED)
	map.apply(5, GhostMap.Kind.WARN, BlockCodes.BLUE)
	map.apply(5, GhostMap.Kind.LANDING, BlockCodes.YELLOW)
	assert_eq(map.kinds[5], GhostMap.Kind.WARN)
	assert_eq(map.colors[5], BlockCodes.BLUE)

func test_split_marks_the_remainder_and_the_landing_in_front() -> void:
	var board: PackedInt32Array = _empty_board()
	board[CENTER] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	var map: GhostMap = GhostPreview.build(board, BoardSpec.TOP, _bar_lane2(BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)))
	assert_eq(map.kinds[CENTER], GhostMap.Kind.SHIFT)
	assert_eq(map.colors[CENTER], BlockCodes.YELLOW)
	assert_eq(map.kinds[CENTER - BoardSpec.GRID_SIZE], GhostMap.Kind.LANDING)
	assert_eq(map.colors[CENTER - BoardSpec.GRID_SIZE], BlockCodes.BLUE)

func test_split_at_the_outer_row_is_overflow() -> void:
	var board: PackedInt32Array = _empty_board()
	board[2] = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	var map: GhostMap = GhostPreview.build(board, BoardSpec.TOP, _bar_lane2(BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)))
	assert_eq(map.kinds[2], GhostMap.Kind.WARN)
	assert_true(map.overflow)
