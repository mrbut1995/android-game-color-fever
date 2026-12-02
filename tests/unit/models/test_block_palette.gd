extends TestCase

const PALETTE_PATH: String = "res://data/config/block_palette.tres"

func test_palette_resource_has_texture_and_color_for_every_block() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	assert_not_null(palette)
	for code in range(BlockCodes.RED, BlockCodes.BLACK + 1):
		assert_not_null(palette.texture_for(code), "texture for code %d" % code)
	assert_eq(palette.block_colors.size(), 8)

func test_palette_returns_null_texture_for_empty_code() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	assert_null(palette.texture_for(BlockCodes.EMPTY))
	assert_eq(palette.color_for(BlockCodes.EMPTY), Color.WHITE)

func test_palette_has_a_texture_for_every_ghost_layer() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	for kind in [GhostMap.Kind.BEAM, GhostMap.Kind.LANDING, GhostMap.Kind.SHIFT, GhostMap.Kind.DESTROY, GhostMap.Kind.WARN]:
		assert_not_null(palette.ghost_texture(kind), "ghost kind %d" % kind)
	assert_null(palette.ghost_texture(GhostMap.Kind.NONE))

func test_palette_has_path_color_for_every_block() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	assert_eq(palette.path_colors.size(), 8)
	for code in range(BlockCodes.RED, BlockCodes.BLACK + 1):
		assert_ne(palette.path_color_for(code), Color.WHITE, "path color for code %d" % code)
	assert_eq(palette.path_color_for(BlockCodes.EMPTY), Color.WHITE)

func test_white_and_black_paths_are_not_their_block_colors() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	assert_ne(palette.path_color_for(BlockCodes.WHITE), palette.color_for(BlockCodes.WHITE))
	assert_ne(palette.path_color_for(BlockCodes.BLACK), palette.color_for(BlockCodes.BLACK))

func test_palette_has_blocked_texture() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	assert_not_null(palette.ghost_blocked)

func test_palette_has_damaged_texture_for_every_block() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	for code in range(BlockCodes.RED, BlockCodes.BLACK + 1):
		assert_not_null(palette.damaged_texture_for(code), "damaged texture for code %d" % code)
	assert_null(palette.damaged_texture_for(BlockCodes.EMPTY))


func test_palette_has_body_and_eyes_for_every_block() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	for code in range(BlockCodes.RED, BlockCodes.BLACK + 1):
		assert_not_null(palette.body_texture_for(code), "body texture for code %d" % code)
		assert_not_null(palette.eyes_texture_for(code), "eyes texture for code %d" % code)
	assert_null(palette.body_texture_for(BlockCodes.EMPTY))
	assert_null(palette.eyes_texture_for(BlockCodes.EMPTY))

func test_palette_has_face_layers_for_every_block() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	for code in range(BlockCodes.RED, BlockCodes.BLACK + 1):
		assert_not_null(palette.face_texture_for(code), "face for code %d" % code)
		assert_not_null(palette.happy_face_texture_for(code), "happy face for code %d" % code)
		assert_not_null(palette.scared_face_texture_for(code), "scared face for code %d" % code)
	assert_null(palette.face_texture_for(BlockCodes.EMPTY))
	assert_null(palette.happy_face_texture_for(BlockCodes.EMPTY))
	assert_null(palette.scared_face_texture_for(BlockCodes.EMPTY))

func test_block_layers_share_one_square_viewbox() -> void:
	var palette: BlockPalette = load(PALETTE_PATH) as BlockPalette
	var size: Vector2 = palette.texture_for(BlockCodes.RED).get_size()
	assert_eq(size.x, size.y, "block texture must be square to fit the cell")
	for code in range(BlockCodes.RED, BlockCodes.BLACK + 1):
		assert_eq(palette.body_texture_for(code).get_size(), size)
		assert_eq(palette.face_texture_for(code).get_size(), size)
		assert_eq(palette.happy_face_texture_for(code).get_size(), size)
		assert_eq(palette.scared_face_texture_for(code).get_size(), size)
		assert_eq(palette.eyes_texture_for(code).get_size(), size)
		assert_eq(palette.damaged_texture_for(code).get_size(), size)
