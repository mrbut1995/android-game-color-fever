extends TestCase

func test_demo_state_matches_mockup_layout() -> void:
	var state: GameState = GameStateFactory.demo(GameConfig.new())
	assert_eq(state.selected_slot, BoardSpec.TOP)
	assert_true(state.has_bar(BoardSpec.TOP))
	assert_true(state.has_bar(BoardSpec.RIGHT))
	assert_true(state.has_bar(BoardSpec.LEFT))
	assert_false(state.has_bar(BoardSpec.BOTTOM))
	assert_false(state.all_slots_full())
	assert_eq(state.score, 2480)
	assert_almost_eq(state.multiplier(), 1.6)
	assert_eq(state.fire_turn, 8)
	assert_true(state.clock_running)
	assert_eq(state.dock[0], BlockCodes.RED)

func test_demo_top_slot_ghost_covers_each_layer() -> void:
	var state: GameState = GameStateFactory.demo(GameConfig.new())
	var map: GhostMap = GhostPreview.build(state.board, BoardSpec.TOP, state.slots[BoardSpec.TOP])
	assert_eq(map.kinds[10], GhostMap.Kind.DESTROY, "white joker hits orange")
	assert_eq(map.kinds[1], GhostMap.Kind.LANDING, "blue stops above red")
	assert_eq(map.kinds[2], GhostMap.Kind.DESTROY, "yellow meets yellow at the gate")
	assert_eq(map.kinds[13], GhostMap.Kind.SHIFT, "green strips blue into yellow")
	assert_eq(map.colors[13], BlockCodes.YELLOW)
	assert_eq(map.kinds[4], GhostMap.Kind.NONE, "empty bar cell shoots nothing")
	assert_false(map.overflow)
