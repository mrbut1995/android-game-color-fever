extends TestCase

const CELL_SCENE: PackedScene = preload("res://scenes/objects/board/block_cell.tscn")
const FX_SCENE: PackedScene = preload("res://scenes/objects/board/fire_lane_fx.tscn")

func _make_cell() -> BlockCell:
	var cell: BlockCell = CELL_SCENE.instantiate() as BlockCell
	add_child(cell)
	return cell

func _player(cell: BlockCell) -> AnimationPlayer:
	return cell.get_node("%AnimationPlayer") as AnimationPlayer

func test_block_shows_eyes_and_plays_idle() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	assert_true((cell.get_node("%EyeRig") as Control).visible)
	assert_eq(_player(cell).current_animation, "idle")
	assert_true(_player(cell).is_playing())
	cell.queue_free()

func test_empty_and_missing_cells_hide_eyes_and_stop_idle() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.BLUE)
	cell.set_code(BlockCodes.EMPTY)
	var rig: Control = cell.get_node("%EyeRig") as Control
	assert_false(rig.visible)
	cell.set_code(BlockCodes.GREEN)
	cell.set_missing()
	assert_false(rig.visible)
	cell.queue_free()

func test_lean_blink_hop_drive_art_and_eyes() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.YELLOW)
	cell.blink = 0.1
	cell.hop = 4.0
	var art: TextureRect = cell.get_node("%Art") as TextureRect
	var eyes: TextureRect = cell.get_node("%Eyes") as TextureRect
	assert_eq(eyes.scale, Vector2(1.0, 0.1))
	assert_eq(art.position, Vector2(0.0, -4.0))
	cell.lean = 0.04
	var mat: ShaderMaterial = art.material as ShaderMaterial
	assert_eq(mat.get_shader_parameter("lean"), 0.04)
	cell.queue_free()

func test_idle_is_lean_breathe_glance_and_slow_blink_only() -> void:
	var player: AnimationPlayer = _player(_make_cell())
	var idle: Animation = player.get_animation("idle")
	var allowed: Array[String] = [":lean", ":blink", ":breathe", ":glance"]
	for i in idle.get_track_count():
		var path: String = str(idle.track_get_path(i))
		var ok: bool = false
		for suffix in allowed:
			ok = ok or path.ends_with(suffix)
		assert_true(ok, "idle track %s" % path)
	assert_true(idle.length >= 15.0, "idle events must be sparse")

func test_breathe_and_glance_drive_body_and_eyes() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.GREEN)
	cell.size = Vector2(44, 44)
	cell.breathe = 1.025
	cell.glance = -0.059
	var art: TextureRect = cell.get_node("%Art") as TextureRect
	var eyes: TextureRect = cell.get_node("%Eyes") as TextureRect
	assert_almost_eq(art.scale.y, 1.025, 0.001)
	assert_almost_eq(eyes.position.x, -0.059 * 44.0, 0.01)
	cell.queue_free()

func test_mood_changes_eyes_and_animation() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	var face: TextureRect = cell.get_node("%Face") as TextureRect
	var eyes: TextureRect = cell.get_node("%Eyes") as TextureRect
	assert_eq(face.texture, cell.palette.face_texture_for(BlockCodes.RED))
	assert_true(eyes.visible)
	cell.set_mood(BlockCell.Mood.HAPPY)
	assert_eq(face.texture, cell.palette.happy_face_texture_for(BlockCodes.RED))
	assert_false(eyes.visible, "mặt vui đã có mắt cười")
	assert_eq(_player(cell).current_animation, "happy")
	cell.set_mood(BlockCell.Mood.SCARED)
	assert_eq(face.texture, cell.palette.scared_face_texture_for(BlockCodes.RED))
	assert_false(eyes.visible)
	assert_eq(_player(cell).current_animation, "scared")
	cell.set_mood(BlockCell.Mood.NORMAL)
	assert_eq(face.texture, cell.palette.face_texture_for(BlockCodes.RED))
	assert_eq(eyes.texture, cell.palette.eyes_texture_for(BlockCodes.RED))
	assert_true(eyes.visible)
	assert_eq(_player(cell).current_animation, "idle")
	cell.queue_free()

func test_ghost_destroy_makes_target_scared_and_clears_after() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.BLUE)
	cell.set_ghost(GhostMap.Kind.DESTROY, BlockCodes.BLUE)
	assert_eq(cell.get_mood(), BlockCell.Mood.SCARED)
	assert_false((cell.get_node("%Ghost") as TextureRect).visible)
	cell.set_ghost(GhostMap.Kind.NONE, BlockCodes.EMPTY)
	assert_eq(cell.get_mood(), BlockCell.Mood.NORMAL)
	cell.queue_free()

func test_ghost_destroy_on_empty_cell_does_not_scare() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.EMPTY)
	cell.set_ghost(GhostMap.Kind.DESTROY, BlockCodes.RED)
	assert_eq(cell.get_mood(), BlockCell.Mood.NORMAL)
	cell.queue_free()

func test_fire_lane_fx_shows_damaged_target_only_after_impact() -> void:
	var fx: FireLaneFx = FX_SCENE.instantiate() as FireLaneFx
	add_child(fx)
	var lane_fx: LaneFx = LaneFx.new()
	lane_fx.kind = LaneFx.Kind.DESTROY
	lane_fx.code = BlockCodes.RED
	lane_fx.target_code = BlockCodes.RED
	fx.setup(lane_fx, Vector2.ZERO, Vector2(100, 0), Vector2(100, 0), Vector2(44, 44))
	var target: TextureRect = fx.get_node("%Target") as TextureRect
	assert_eq(target.texture, fx.palette.texture_for(BlockCodes.RED))
	fx.hurt = 1.0
	assert_eq(target.texture, fx.palette.damaged_texture_for(BlockCodes.RED))
	fx.hurt = 0.0
	assert_eq(target.texture, fx.palette.texture_for(BlockCodes.RED))
	fx.queue_free()

func test_happy_plays_three_waves_once_and_does_not_restart_on_redraw() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	cell.set_mood(BlockCell.Mood.HAPPY)
	var player: AnimationPlayer = _player(cell)
	var happy: Animation = player.get_animation("happy")
	assert_eq(happy.loop_mode, Animation.LOOP_NONE)
	assert_eq(player.current_animation, "happy")
	player.seek(happy.length, true)
	player.stop()
	cell.set_code(BlockCodes.RED)
	assert_false(player.is_playing(), "redraw must not replay the happy waves")
	cell.queue_free()

func test_body_offset_follows_the_palette_and_empty_cells_have_none() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	var art: TextureRect = cell.get_node("%Art") as TextureRect
	assert_almost_eq(art.offset_top, -cell.palette.body_extra_height, 0.001)
	cell.set_code(BlockCodes.EMPTY)
	assert_almost_eq(art.offset_top, 0.0, 0.001)
	cell.queue_free()

func test_leaving_happy_midway_resets_hop_and_squash() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	cell.set_mood(BlockCell.Mood.HAPPY)
	_player(cell).seek(0.3, true)
	assert_almost_eq(cell.hop, 10.0, 0.01)
	cell.set_mood(BlockCell.Mood.NORMAL)
	assert_almost_eq(cell.hop, 0.0, 0.001)
	assert_almost_eq(cell.squash, 1.0, 0.001)
	assert_eq(_player(cell).current_animation, "idle")
	cell.queue_free()

func test_happy_hop_stays_within_a_sane_range() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	cell.set_mood(BlockCell.Mood.HAPPY)
	var player: AnimationPlayer = _player(cell)
	var t: float = 0.0
	while t < player.current_animation_length:
		player.seek(t, true)
		assert_true(cell.hop >= -0.01 and cell.hop <= 10.01, "hop out of range at %.2f" % t)
		assert_true(cell.squash >= 0.85 and cell.squash <= 1.1, "squash out of range at %.2f" % t)
		t += 0.05
	cell.queue_free()

func test_cell_emptied_while_happy_returns_to_the_neutral_pose() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.BLUE)
	cell.set_mood(BlockCell.Mood.HAPPY)
	_player(cell).seek(0.6, true)
	cell.set_code(BlockCodes.EMPTY)
	assert_almost_eq(cell.squash, 1.0, 0.001)
	assert_almost_eq(cell.hop, 0.0, 0.001)
	var art: TextureRect = cell.get_node("%Art") as TextureRect
	assert_eq(art.scale, Vector2.ONE)
	assert_eq(art.position, Vector2.ZERO)
	cell.queue_free()

func test_repeated_same_mood_is_ignored_and_pending_delay_is_kept() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	cell.set_mood(BlockCell.Mood.HAPPY, 0.5)
	var timer: Timer = cell.get_node("%MoodTimer") as Timer
	var left: float = timer.time_left
	cell.set_mood(BlockCell.Mood.HAPPY, 0.5)
	assert_true(timer.time_left <= left)
	cell.set_mood(BlockCell.Mood.HAPPY)
	cell.set_mood(BlockCell.Mood.HAPPY)
	assert_eq(_player(cell).current_animation, "happy")
	cell.queue_free()

func test_happy_eyes_show_when_a_bar_is_filled_into_a_selected_slot() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.EMPTY)
	cell.set_mood(BlockCell.Mood.HAPPY)
	cell.set_code(BlockCodes.GREEN)
	var face: TextureRect = cell.get_node("%Face") as TextureRect
	assert_eq(face.texture, cell.palette.happy_face_texture_for(BlockCodes.GREEN))
	cell.queue_free()

func test_replay_happy_restarts_the_hop_after_it_finished() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	cell.set_mood(BlockCell.Mood.HAPPY)
	var player: AnimationPlayer = _player(cell)
	player.stop()
	cell.replay_happy()
	assert_eq(player.current_animation, "happy")
	cell.queue_free()

func test_replay_happy_does_nothing_when_not_happy() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	cell.replay_happy()
	assert_eq(_player(cell).current_animation, "idle")
	cell.queue_free()

func test_pose_clamps_out_of_range_squash_and_hop() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	_player(cell).stop()
	cell.squash = 0.05
	cell.hop = 80.0
	var art: Control = cell.get_node("%Art") as Control
	assert_true(art.scale.y >= BlockCell.DISTORT_MIN - 0.001)
	assert_true(art.position.y >= -BlockCell.HOP_MAX - 0.001)
	cell.queue_free()

func test_rapid_selection_toggles_leave_cell_in_sane_pose() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.BLUE)
	for i in 40:
		cell.set_mood(BlockCell.Mood.HAPPY, 0.1 + 0.05 * float(i % 4))
		cell.set_mood(BlockCell.Mood.NORMAL)
	await await_frames(2)
	var art: Control = cell.get_node("%Art") as Control
	assert_true(art.scale.y > 0.85 and art.scale.y < 1.15)
	cell.queue_free()

func test_art_height_stays_constant_while_hopping_and_toggling() -> void:
	var cell: BlockCell = _make_cell()
	cell.set_code(BlockCodes.RED)
	var art: Control = cell.get_node("%Art") as Control
	var rig: Control = cell.get_node("%EyeRig") as Control
	var height: float = art.size.y
	for i in 30:
		cell.hop = float(i % 11)
		cell.set_code(BlockCodes.RED)
		cell.set_mood(BlockCell.Mood.HAPPY if i % 2 == 0 else BlockCell.Mood.NORMAL)
		assert_almost_eq(art.size.y, height)
		assert_almost_eq(rig.size.y, height)
	cell.queue_free()
