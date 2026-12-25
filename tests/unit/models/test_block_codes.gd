extends TestCase

func test_mixed_blocks_stack_two_basic_colors_bottom_then_top() -> void:
	assert_eq(BlockCodes.stack_bottom(BlockCodes.PURPLE), BlockCodes.RED)
	assert_eq(BlockCodes.stack_top(BlockCodes.PURPLE), BlockCodes.BLUE)
	assert_eq(BlockCodes.stack_bottom(BlockCodes.ORANGE), BlockCodes.RED)
	assert_eq(BlockCodes.stack_top(BlockCodes.ORANGE), BlockCodes.YELLOW)
	assert_eq(BlockCodes.stack_bottom(BlockCodes.GREEN), BlockCodes.BLUE)
	assert_eq(BlockCodes.stack_top(BlockCodes.GREEN), BlockCodes.YELLOW)

func test_stack_parts_recombine_into_the_mixed_code() -> void:
	for code in [BlockCodes.PURPLE, BlockCodes.ORANGE, BlockCodes.GREEN]:
		assert_eq(BlockCodes.stack_bottom(code) | BlockCodes.stack_top(code), code)
		assert_true(BlockCodes.is_basic(BlockCodes.stack_bottom(code)))
		assert_true(BlockCodes.is_basic(BlockCodes.stack_top(code)))

func test_non_mixed_blocks_are_their_own_stack() -> void:
	for code in [BlockCodes.EMPTY, BlockCodes.RED, BlockCodes.WHITE, BlockCodes.BLACK, BlockCodes.LOCK]:
		assert_eq(BlockCodes.stack_bottom(code), code)
		assert_eq(BlockCodes.stack_top(code), code)

func test_stack_art_shows_two_layers_only_for_mixed_blocks() -> void:
	var palette: BlockPalette = load("res://data/config/block_palette.tres") as BlockPalette
	var bottom: TextureRect = TextureRect.new()
	var top: TextureRect = TextureRect.new()
	StackArt.show_code(bottom, top, palette, BlockCodes.ORANGE)
	assert_true(top.visible)
	assert_eq(bottom.texture, palette.texture_for(BlockCodes.RED))
	assert_eq(top.texture, palette.texture_for(BlockCodes.YELLOW))
	assert_eq(top.offset_top, -palette.stack_offset)
	StackArt.show_code(bottom, top, palette, BlockCodes.BLUE)
	assert_false(top.visible)
	assert_eq(bottom.texture, palette.texture_for(BlockCodes.BLUE))
	bottom.free()
	top.free()
