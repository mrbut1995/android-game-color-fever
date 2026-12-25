extends TestCase

func test_each_color_has_its_own_basic_code() -> void:
	for color in BlockCodes.COLOR_ORDER:
		assert_true(BlockCodes.is_basic(color))
		assert_false(BlockCodes.is_stack(color))
		assert_eq(BlockCodes.colors_of(color), [color])
	for special in [BlockCodes.EMPTY, BlockCodes.WHITE, BlockCodes.BLACK, BlockCodes.LOCK]:
		assert_false(BlockCodes.is_color(special))
		assert_eq(BlockCodes.colors_of(special).size(), 0)

func test_stack_holds_two_different_colors_whatever_the_order() -> void:
	var stack: int = BlockCodes.make_stack(BlockCodes.YELLOW, BlockCodes.ORANGE)
	assert_eq(stack, BlockCodes.make_stack(BlockCodes.ORANGE, BlockCodes.YELLOW))
	assert_true(BlockCodes.is_stack(stack))
	assert_true(BlockCodes.is_color(stack))
	assert_false(BlockCodes.is_basic(stack))
	assert_eq(BlockCodes.stack_bottom(stack), BlockCodes.YELLOW)
	assert_eq(BlockCodes.stack_top(stack), BlockCodes.ORANGE)
	assert_eq(BlockCodes.colors_of(stack).size(), 2)

func test_every_stack_code_is_unique_and_never_a_special_code() -> void:
	var seen: Dictionary = {}
	for first in BlockCodes.COLOR_ORDER:
		for second in BlockCodes.COLOR_ORDER:
			if first == second:
				continue
			var stack: int = BlockCodes.make_stack(first, second)
			assert_true(stack > BlockCodes.LOCK)
			seen[stack] = true
	assert_eq(seen.size(), 15, "C(6,2) stacks")

func test_non_stack_blocks_are_their_own_bottom_and_top() -> void:
	for code in [BlockCodes.EMPTY, BlockCodes.RED, BlockCodes.WHITE, BlockCodes.BLACK, BlockCodes.LOCK]:
		assert_eq(BlockCodes.stack_bottom(code), code)
		assert_eq(BlockCodes.stack_top(code), code)

func test_without_color_peels_one_layer() -> void:
	var stack: int = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	assert_eq(BlockCodes.without_color(stack, BlockCodes.RED), BlockCodes.YELLOW)
	assert_eq(BlockCodes.without_color(stack, BlockCodes.YELLOW), BlockCodes.RED)
	assert_eq(BlockCodes.without_color(stack, BlockCodes.BLUE), stack, "not in the stack: unchanged")
	assert_eq(BlockCodes.without_color(BlockCodes.RED, BlockCodes.RED), BlockCodes.EMPTY)

func test_shared_colors_of_two_blocks() -> void:
	var red_blue: int = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.BLUE)
	var red_yellow: int = BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW)
	assert_eq(BlockCodes.shared_colors(red_blue, red_yellow), [BlockCodes.RED])
	assert_eq(BlockCodes.shared_colors(red_blue, BlockCodes.YELLOW).size(), 0)

func test_stack_art_shows_two_layers_only_for_stacks() -> void:
	var palette: BlockPalette = load("res://data/config/block_palette.tres") as BlockPalette
	var bottom: TextureRect = TextureRect.new()
	var top: TextureRect = TextureRect.new()
	StackArt.show_code(bottom, top, palette, BlockCodes.make_stack(BlockCodes.RED, BlockCodes.YELLOW))
	assert_true(top.visible)
	assert_eq(bottom.texture, palette.texture_for(BlockCodes.RED))
	assert_eq(top.texture, palette.texture_for(BlockCodes.YELLOW))
	assert_eq(top.offset_top, -palette.stack_offset)
	StackArt.show_code(bottom, top, palette, BlockCodes.ORANGE)
	assert_false(top.visible)
	assert_eq(bottom.texture, palette.texture_for(BlockCodes.ORANGE))
	bottom.free()
	top.free()
