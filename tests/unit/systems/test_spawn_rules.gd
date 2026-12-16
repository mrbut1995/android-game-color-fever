extends TestCase
## SpawnRules + SpawnPlan: chu kỳ báo trước / spawn, chọn ô và màu, đặt khối lên board.

func _stage(every_n: int) -> StageDefinition:
	var stage: StageDefinition = StageDefinition.new()
	stage.spawn_every_n = every_n
	stage.spawn_count = 1
	stage.spawn_high_weight = 0
	stage.black_cap = 0
	return stage

func _rng() -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	return rng

func _blank() -> PackedInt32Array:
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	return board

func test_cycle_previews_one_turn_before_spawn() -> void:
	var stage: StageDefinition = _stage(3)
	assert_true(SpawnRules.is_preview_turn(stage, 2))
	assert_true(SpawnRules.is_spawn_turn(stage, 3))
	assert_false(SpawnRules.is_preview_turn(stage, 3))
	assert_false(SpawnRules.is_spawn_turn(stage, 4))

func test_stage_without_spawn_never_fires() -> void:
	var stage: StageDefinition = _stage(0)
	assert_false(SpawnRules.is_spawn_turn(stage, 3))
	assert_false(SpawnRules.is_preview_turn(stage, 3))
	assert_true(SpawnRules.plan(GameConfig.new(), stage, _blank(), 0, _rng()).is_empty())

func test_plan_picks_empty_basic_cell_in_early_stage() -> void:
	var board: PackedInt32Array = _blank()
	board[12] = BlockCodes.RED
	for i in 20:
		var plan: SpawnPlan = SpawnRules.plan(GameConfig.new(), _stage(3), board, 0, _rng())
		assert_eq(plan.cells.size(), 1)
		assert_ne(plan.cells[0], 12, "must pick an empty cell")
		assert_true(BlockCodes.is_basic(plan.codes[0]), "early stages spawn basic colours only")

func test_plan_skipped_when_board_is_crowded() -> void:
	var board: PackedInt32Array = _blank()
	for i in 20:
		board[i] = BlockCodes.RED
	var plan: SpawnPlan = SpawnRules.plan(GameConfig.new(), _stage(3), board, 0, _rng())
	assert_true(plan.is_empty())

func test_black_needs_room_under_cap() -> void:
	var stage: StageDefinition = _stage(3)
	stage.spawn_black_chance = 100
	stage.black_cap = 0
	for i in 20:
		var plan: SpawnPlan = SpawnRules.plan(GameConfig.new(), stage, _blank(), 0, _rng())
		assert_eq(plan.black_count(), 0)
	stage.black_cap = 2
	var allowed: SpawnPlan = SpawnRules.plan(GameConfig.new(), stage, _blank(), 0, _rng())
	assert_eq(allowed.black_count(), 1)

func test_apply_skips_cells_the_player_filled() -> void:
	var board: PackedInt32Array = _blank()
	board[7] = BlockCodes.BLUE
	var plan: SpawnPlan = SpawnPlan.new()
	plan.add(7, BlockCodes.RED)
	plan.add(8, BlockCodes.YELLOW)
	var placed: PackedInt32Array = SpawnRules.apply(GameConfig.new(), board, plan)
	assert_eq(placed[7], BlockCodes.BLUE, "occupied cell is not replaced")
	assert_eq(placed[8], BlockCodes.YELLOW)
	assert_eq(board[8], BlockCodes.EMPTY, "original board untouched")

func test_apply_skipped_when_board_is_crowded() -> void:
	var board: PackedInt32Array = _blank()
	for i in 20:
		board[i] = BlockCodes.RED
	var plan: SpawnPlan = SpawnPlan.new()
	plan.add(22, BlockCodes.BLUE)
	assert_eq(SpawnRules.apply(GameConfig.new(), board, plan), board)
