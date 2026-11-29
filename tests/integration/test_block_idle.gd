extends TestCase

const CELL_SCENE: PackedScene = preload("res://scenes/objects/board/block_cell.tscn")

func _make_cell() -> BlockCell:
	var cell: BlockCell = CELL_SCENE.instantiate() as BlockCell
	add_child(cell)
	return cell

func test_block_shows_eyes_and_plays_idle() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	var rig: Control = cell.get_node("%EyeRig") as Control
	var player: AnimationPlayer = cell.get_node("%AnimationPlayer") as AnimationPlayer
	assert_true(rig.visible)
	assert_eq(player.current_animation, "idle")
	assert_true(player.is_playing())
	cell.queue_free()

func test_empty_and_missing_cells_hide_eyes_and_stop_idle() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.BLUE)
	cell.set_code(BlockCodes.EMPTY)
	var rig: Control = cell.get_node("%EyeRig") as Control
	var player: AnimationPlayer = cell.get_node("%AnimationPlayer") as AnimationPlayer
	assert_false(rig.visible)
	assert_false(player.is_playing())
	cell.set_code(BlockCodes.GREEN)
	cell.set_missing()
	assert_false(rig.visible)
	cell.queue_free()

func test_idle_jig_and_blink_drive_art_and_eyes() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.YELLOW)
	cell.jig_x = 1.1
	cell.jig_y = 0.9
	cell.blink = 0.1
	var art: TextureRect = cell.get_node("%Art") as TextureRect
	var eyes: TextureRect = cell.get_node("%Eyes") as TextureRect
	assert_eq(art.scale, Vector2(1.1, 0.9))
	assert_eq(eyes.scale, Vector2(1.0, 0.1))
	cell.queue_free()

func test_fire_lane_fx_shows_damaged_target_only_after_impact() -> void:
	var fx: FireLaneFx = preload("res://scenes/objects/board/fire_lane_fx.tscn").instantiate() as FireLaneFx
	add_child(fx)
	var lane_fx: LaneFx = LaneFx.new()
	lane_fx.kind = LaneFx.Kind.DESTROY
	lane_fx.code = BlockCodes.RED
	lane_fx.target_code = BlockCodes.RED
	fx.setup(lane_fx, Vector2.ZERO, Vector2(100, 0), Vector2(100, 0), Vector2(44, 44))
	var target: TextureRect = fx.get_node("%Target") as TextureRect
	var palette: BlockPalette = fx.palette
	assert_eq(target.texture, palette.texture_for(BlockCodes.RED))
	fx.hurt = 1.0
	assert_eq(target.texture, palette.damaged_texture_for(BlockCodes.RED))
	fx.hurt = 0.0
	assert_eq(target.texture, palette.texture_for(BlockCodes.RED))
	fx.queue_free()
