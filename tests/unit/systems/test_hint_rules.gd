extends TestCase
## Luật chọn hint tay theo từng lượt: chưa chọn thanh + còn Slot trống → PARK; có thanh chưa xoay → ROTATE; còn lại → FIRE.

func _state() -> GameState:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	return GameStateFactory.new_run(GameConfig.new(), rng)

func _none() -> Array[String]:
	return []

func _rotated() -> Array[String]:
	return [HintPick.KEY_ROTATE]

func _bar() -> PackedInt32Array:
	return PackedInt32Array([BlockCodes.RED, BlockCodes.BLUE, BlockCodes.EMPTY, BlockCodes.EMPTY, BlockCodes.EMPTY])

func _fill_all(state: GameState) -> void:
	for side in BoardSpec.SLOT_COUNT:
		state.set_slot(side, _bar())

func test_new_player_is_pointed_at_the_bottom_slot_first() -> void:
	var pick: HintPick = HintRules.pick(_state(), _none())
	assert_eq(pick.kind, HintPick.Kind.PARK)
	assert_eq(pick.side, BoardSpec.BOTTOM)

func test_park_hint_skips_occupied_slots() -> void:
	var state: GameState = _state()
	state.set_slot(BoardSpec.BOTTOM, _bar())
	var pick: HintPick = HintRules.pick(state, _none())
	assert_eq(pick.kind, HintPick.Kind.PARK)
	assert_eq(pick.side, BoardSpec.LEFT)

func test_selected_slot_without_rotating_gets_the_rotate_hint() -> void:
	var state: GameState = _state()
	state.set_slot(BoardSpec.RIGHT, _bar())
	state.select_slot(BoardSpec.RIGHT)
	var pick: HintPick = HintRules.pick(state, _none())
	assert_eq(pick.kind, HintPick.Kind.ROTATE)
	assert_eq(pick.side, BoardSpec.RIGHT)

func test_after_rotating_the_fire_hint_comes() -> void:
	var state: GameState = _state()
	state.set_slot(BoardSpec.RIGHT, _bar())
	state.select_slot(BoardSpec.RIGHT)
	var pick: HintPick = HintRules.pick(state, _rotated())
	assert_eq(pick.kind, HintPick.Kind.FIRE)
	assert_eq(pick.side, BoardSpec.RIGHT)

func test_no_park_hint_when_every_slot_is_taken() -> void:
	var state: GameState = _state()
	_fill_all(state)
	var pick: HintPick = HintRules.pick(state, _none())
	assert_eq(pick.kind, HintPick.Kind.ROTATE)
	assert_eq(HintRules.pick(state, _rotated()).kind, HintPick.Kind.FIRE)

func test_unselected_bars_with_a_free_slot_still_start_with_park() -> void:
	var state: GameState = _state()
	state.set_slot(BoardSpec.TOP, _bar())
	assert_eq(HintRules.pick(state, _none()).kind, HintPick.Kind.PARK)

func test_no_hint_after_the_first_few_turns() -> void:
	var state: GameState = _state()
	state.set_progress(0, 0, state.config.hint_max_turns + 1)
	assert_eq(HintRules.pick(state, _none()).kind, HintPick.Kind.NONE)

func test_nothing_to_point_at_without_bars_and_without_free_slots() -> void:
	var state: GameState = _state()
	state.set_progress(0, 0, state.config.hint_max_turns + 1)
	assert_eq(HintRules.pick(state, _rotated()).kind, HintPick.Kind.NONE)

func test_reason_text_is_always_given() -> void:
	var result: Array = HintRules.pick_with_reason(_state(), _none())
	assert_false(str(result[1]).is_empty())

func test_key_for_matches_constants() -> void:
	assert_eq(HintPick.key_for(HintPick.Kind.PARK), HintPick.KEY_PARK)
	assert_eq(HintPick.key_for(HintPick.Kind.ROTATE), HintPick.KEY_ROTATE)
	assert_eq(HintPick.key_for(HintPick.Kind.FIRE), HintPick.KEY_FIRE)
	assert_eq(HintPick.key_for(HintPick.Kind.NONE), "")
