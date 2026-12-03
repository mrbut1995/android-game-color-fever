extends TestCase
## Luật chọn hint tay: thứ tự đặt thanh → xoay → bắn, bỏ qua thao tác đã biết, chỉ trong vài lượt đầu.

func _state() -> GameState:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	return GameStateFactory.new_run(GameConfig.new(), rng)

func _bar() -> PackedInt32Array:
	return PackedInt32Array([BlockCodes.RED, BlockCodes.BLUE, BlockCodes.EMPTY, BlockCodes.EMPTY, BlockCodes.EMPTY])

func test_new_player_is_pointed_at_the_bottom_slot_first() -> void:
	var pick: HintPick = HintRules.pick(_state(), PlayerProfile.new())
	assert_eq(pick.kind, HintPick.Kind.PARK)
	assert_eq(pick.side, BoardSpec.BOTTOM)

func test_park_hint_skips_occupied_slots() -> void:
	var state: GameState = _state()
	state.set_slot(BoardSpec.BOTTOM, _bar())
	var pick: HintPick = HintRules.pick(state, PlayerProfile.new())
	assert_eq(pick.kind, HintPick.Kind.PARK)
	assert_eq(pick.side, BoardSpec.LEFT)

func test_after_parking_rotate_comes_next_then_fire() -> void:
	var state: GameState = _state()
	state.set_slot(BoardSpec.RIGHT, _bar())
	state.select_slot(BoardSpec.RIGHT)
	var profile: PlayerProfile = PlayerProfile.new()
	profile.mark_learned(HintPick.KEY_PARK)
	var rotate_pick: HintPick = HintRules.pick(state, profile)
	assert_eq(rotate_pick.kind, HintPick.Kind.ROTATE)
	assert_eq(rotate_pick.side, BoardSpec.RIGHT)
	profile.mark_learned(HintPick.KEY_ROTATE)
	var fire_pick: HintPick = HintRules.pick(state, profile)
	assert_eq(fire_pick.kind, HintPick.Kind.FIRE)
	assert_eq(fire_pick.side, BoardSpec.RIGHT)

func test_nothing_left_to_teach_gives_none() -> void:
	var state: GameState = _state()
	state.set_slot(BoardSpec.BOTTOM, _bar())
	var profile: PlayerProfile = PlayerProfile.new()
	for key in [HintPick.KEY_PARK, HintPick.KEY_ROTATE, HintPick.KEY_FIRE]:
		profile.mark_learned(key)
	assert_eq(HintRules.pick(state, profile).kind, HintPick.Kind.NONE)

func test_no_hint_after_the_first_few_turns() -> void:
	var state: GameState = _state()
	state.set_progress(0, 0, state.config.hint_max_turns + 1)
	assert_eq(HintRules.pick(state, PlayerProfile.new()).kind, HintPick.Kind.NONE)

func test_fire_hint_needs_a_slot_that_can_shoot() -> void:
	var state: GameState = _state()
	var profile: PlayerProfile = PlayerProfile.new()
	profile.mark_learned(HintPick.KEY_PARK)
	profile.mark_learned(HintPick.KEY_ROTATE)
	assert_eq(HintRules.pick(state, profile).kind, HintPick.Kind.NONE)
	state.set_slot(BoardSpec.BOTTOM, _bar())
	assert_eq(HintRules.pick(state, profile).kind, HintPick.Kind.FIRE)

func test_key_for_matches_constants() -> void:
	assert_eq(HintPick.key_for(HintPick.Kind.PARK), HintPick.KEY_PARK)
	assert_eq(HintPick.key_for(HintPick.Kind.ROTATE), HintPick.KEY_ROTATE)
	assert_eq(HintPick.key_for(HintPick.Kind.FIRE), HintPick.KEY_FIRE)
	assert_eq(HintPick.key_for(HintPick.Kind.NONE), "")
