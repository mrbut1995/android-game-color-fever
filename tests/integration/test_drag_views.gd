extends TestCase
## Views của kéo bar + Ghost Preview: GhostLane, bản sao trên BorderSlot, khối ma trên BlockCell.

const LANE_LENGTH: float = 100.0
const LANE_THICKNESS: float = 40.0
const SWEEP_WIDTH: float = 40.0
const BAR: Array[int] = [1, 0, 2, 0, 3]

func _spawn(path: String) -> Node:
	var node: Node = instantiate_scene(path)
	add_to_tree(node)
	await await_frames(1)
	return node

func test_ghost_lane_setup_sizes_the_strip_and_pivots_on_the_slot_side() -> void:
	var lane_node: Node = await _spawn("res://scenes/objects/board/ghost_lane.tscn")
	var lane: GhostLane = lane_node as GhostLane
	lane.setup(LANE_LENGTH, LANE_THICKNESS, Color.RED)
	assert_eq(lane.size, Vector2(LANE_LENGTH, LANE_THICKNESS))
	assert_eq(lane.pivot_offset, Vector2(0.0, LANE_THICKNESS * 0.5))
	assert_almost_eq(lane.reveal, 0.0)
	lane.free()

func test_ghost_lane_reveal_grows_from_the_slot_side() -> void:
	var lane_node: Node = await _spawn("res://scenes/objects/board/ghost_lane.tscn")
	var lane: GhostLane = lane_node as GhostLane
	lane.setup(LANE_LENGTH, LANE_THICKNESS, Color.RED)
	lane.reveal = 0.5
	assert_almost_eq(lane.scale.x, 0.5)
	assert_almost_eq(lane.modulate.a, 1.0)
	lane.reveal = 1.0
	assert_almost_eq(lane.scale.x, 1.0)
	lane.free()

func test_ghost_lane_sweep_travels_the_whole_strip() -> void:
	var lane_node: Node = await _spawn("res://scenes/objects/board/ghost_lane.tscn")
	var lane: GhostLane = lane_node as GhostLane
	lane.setup(LANE_LENGTH, LANE_THICKNESS, Color.RED)
	var sweep_rect: Control = lane.get_node("%Sweep") as Control
	lane.sweep = 0.0
	assert_almost_eq(sweep_rect.position.x, 0.0)
	lane.sweep = 1.0
	assert_almost_eq(sweep_rect.position.x, LANE_LENGTH - SWEEP_WIDTH)
	lane.free()

func test_slot_drag_shows_proxy_and_dims_the_original() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_bar(PackedInt32Array(BAR))
	var proxy: Control = slot.get_node("%Proxy") as Control
	assert_false(slot.is_dragging())
	slot.begin_drag()
	assert_true(slot.is_dragging())
	assert_true(proxy.visible)
	assert_almost_eq(slot.cell_at(0).modulate.a, slot.drag_origin_alpha)
	slot.drag_to(Vector2(30.0, 0.0))
	assert_eq(proxy.position, Vector2(30.0, 0.0))
	slot.free()

func test_slot_end_drag_restores_everything() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_bar(PackedInt32Array(BAR))
	slot.begin_drag()
	slot.drag_to(Vector2(30.0, 0.0))
	slot.end_drag()
	var proxy: Control = slot.get_node("%Proxy") as Control
	assert_false(slot.is_dragging())
	assert_false(proxy.visible)
	assert_eq(proxy.position, Vector2.ZERO)
	assert_almost_eq(slot.cell_at(0).modulate.a, 1.0)
	slot.free()

func test_slot_without_bar_cannot_start_a_drag() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_empty()
	slot.begin_drag()
	assert_false(slot.is_dragging())
	slot.free()

func test_cell_ghost_kinds_use_translucent_block_plus_mark() -> void:
	var cell_node: Node = await _spawn("res://scenes/objects/board/block_cell.tscn")
	var cell: BlockCell = cell_node as BlockCell
	var ghost: Control = cell.get_node("%Ghost") as Control
	var mark: Control = cell.get_node("%GhostMark") as Control
	cell.set_ghost(GhostMap.Kind.LANDING, BlockCodes.RED)
	assert_true(ghost.visible and mark.visible)
	assert_almost_eq(ghost.modulate.a, cell.landing_alpha)
	cell.set_ghost(GhostMap.Kind.SHIFT, BlockCodes.GREEN)
	assert_almost_eq(ghost.modulate.a, cell.shift_alpha)
	cell.set_ghost(GhostMap.Kind.DESTROY, BlockCodes.BLUE)
	assert_almost_eq(ghost.modulate.a, cell.destroy_alpha)
	cell.free()

func test_cell_beam_and_none_draw_nothing_and_warn_draws_only_the_mark() -> void:
	var cell_node: Node = await _spawn("res://scenes/objects/board/block_cell.tscn")
	var cell: BlockCell = cell_node as BlockCell
	var ghost: Control = cell.get_node("%Ghost") as Control
	var mark: Control = cell.get_node("%GhostMark") as Control
	cell.set_ghost(GhostMap.Kind.BEAM, BlockCodes.RED)
	assert_false(ghost.visible or mark.visible)
	cell.set_ghost(GhostMap.Kind.WARN, BlockCodes.RED)
	assert_false(ghost.visible)
	assert_true(mark.visible)
	cell.set_ghost(GhostMap.Kind.NONE, BlockCodes.EMPTY)
	assert_false(ghost.visible or mark.visible)
	cell.free()

func test_cell_blocked_overlay_toggles() -> void:
	var cell_node: Node = await _spawn("res://scenes/objects/board/block_cell.tscn")
	var cell: BlockCell = cell_node as BlockCell
	var blocked: Control = cell.get_node("%Blocked") as Control
	cell.set_blocked(true)
	assert_true(blocked.visible)
	cell.set_blocked(false)
	assert_false(blocked.visible)
	cell.free()

func test_slot_rotate_starts_at_the_old_positions_and_settles() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_bar(PackedInt32Array(BAR))
	slot.play_rotate(1)
	var cell: BlockCell = slot.cell_at(1)
	assert_true(cell.get_node("%Art").position.x < 0.0)
	assert_almost_eq(slot.cell_at(0).modulate.a, 0.0)
	assert_almost_eq(cell.modulate.a, 1.0)
	slot.rotate_progress = 1.0
	assert_eq(cell.get_node("%Art").position, Vector2.ZERO)
	assert_eq(cell.scale, Vector2.ONE)
	assert_almost_eq(slot.cell_at(0).modulate.a, 1.0)
	slot.free()

func test_slot_without_bar_ignores_rotate() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_empty()
	slot.play_rotate(1)
	assert_almost_eq(slot.rotate_progress, 1.0)
	slot.free()


func test_empty_slot_shows_card_notch_and_five_empty_cells() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_empty()
	assert_true((slot.get_node("%Plate") as Control).visible)
	assert_false((slot.get_node("%PlateSelected") as Control).visible)
	assert_false((slot.get_node("%PlateEmpty") as Control).visible)
	assert_false((slot.get_node("%PlateEmptyV") as Control).visible)
	assert_false((slot.get_node("%PlusLabel") as Control).visible)
	var notch: TextureRect = slot.get_node("%Notch") as TextureRect
	assert_true(notch.visible)
	assert_eq(notch.texture, slot.notch_texture)
	for i in BoardSpec.BAR_SIZE:
		var art: TextureRect = slot.cell_at(i).get_node("%Art") as TextureRect
		assert_eq(art.texture, slot.cell_at(i).palette.slot_empty, "cell %d is a real empty cell" % i)
	slot.free()

func test_selecting_a_bar_turns_card_and_notch_pink() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_bar(PackedInt32Array([1, 2, 4, 6, 7]))
	slot.set_selected(true)
	assert_true((slot.get_node("%PlateSelected") as Control).visible)
	assert_eq((slot.get_node("%Notch") as TextureRect).texture, slot.notch_selected_texture)
	slot.set_selected(false)
	assert_false((slot.get_node("%PlateSelected") as Control).visible)
	assert_eq((slot.get_node("%Notch") as TextureRect).texture, slot.notch_texture)
	slot.free()

func test_notch_faces_the_board_on_every_side() -> void:
	var cases: Array = [[Vector2.UP, 0.0], [Vector2.DOWN, PI], [Vector2.RIGHT, PI / 2.0], [Vector2.LEFT, -PI / 2.0]]
	for entry in cases:
		var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
		var slot: BorderSlot = slot_node as BorderSlot
		slot.enter_direction = entry[0]
		slot._layout_notch()
		var notch: TextureRect = slot.get_node("%Notch") as TextureRect
		assert_almost_eq(wrapf(notch.rotation, -PI, PI), wrapf(float(entry[1]), -PI, PI), 0.01, "enter %s" % str(entry[0]))
		slot.free()

func test_shake_during_rotate_restores_cell_poses() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_bar(PackedInt32Array(BAR))
	slot.play_rotate(1)
	slot.rotate_progress = 0.4
	slot.shake()
	for i in BoardSpec.BAR_SIZE:
		var cell: BlockCell = slot.cell_at(i)
		assert_almost_eq(cell.scale.x, 1.0)
		assert_almost_eq(cell.scale.y, 1.0)
		assert_almost_eq(cell.modulate.a, 1.0)
	slot.free()

func test_rotate_stopped_midway_is_settled_by_watchdog() -> void:
	var slot_node: Node = await _spawn("res://scenes/objects/board/border_slot.tscn")
	var slot: BorderSlot = slot_node as BorderSlot
	slot.show_bar(PackedInt32Array(BAR))
	slot.play_rotate(1)
	slot.rotate_progress = 0.55
	(slot.get_node("%AnimationPlayer") as AnimationPlayer).stop()
	await tree.create_timer(BorderSlot.ROTATE_SETTLE_SEC + 0.3).timeout
	for i in BoardSpec.BAR_SIZE:
		var cell: BlockCell = slot.cell_at(i)
		assert_almost_eq(cell.scale.x, 1.0)
		assert_almost_eq(cell.scale.y, 1.0)
	slot.free()
