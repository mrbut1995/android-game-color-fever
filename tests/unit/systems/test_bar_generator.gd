extends TestCase

func _count_blocks(bar: PackedInt32Array) -> int:
	var count: int = 0
	for code in bar:
		if code != BlockCodes.EMPTY:
			count += 1
	return count

func test_first_stage_has_one_or_two_basic_or_white_blocks() -> void:
	var config: GameConfig = GameConfig.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for i in 100:
		var bar: PackedInt32Array = BarGenerator.generate(config, 1, 0, rng)
		assert_eq(bar.size(), BoardSpec.BAR_SIZE)
		var count: int = _count_blocks(bar)
		assert_true(count >= 1 and count <= 2, "K must be 1 or 2")
		for code in bar:
			assert_true(code == 0 or code == 1 or code == 2 or code == 4 or code == 7, "only basic or white in stage 1")

func test_black_cap_blocks_extra_black() -> void:
	var stage: StageDefinition = StageDefinition.new()
	stage.k_low = 3
	stage.k_high = 3
	stage.weight_basic = 1
	stage.weight_black = 99
	stage.black_cap = 1
	var config: GameConfig = GameConfig.new()
	config.stages = [stage] as Array[StageDefinition]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	for i in 50:
		var capped: PackedInt32Array = BarGenerator.generate(config, 1, 1, rng)
		assert_false(capped.has(BlockCodes.BLACK), "cap already reached")
		var open: PackedInt32Array = BarGenerator.generate(config, 1, 0, rng)
		var blacks: int = 0
		for code in open:
			if code == BlockCodes.BLACK:
				blacks += 1
		assert_true(blacks <= 1, "never exceeds cap within one bar")

func test_stage_lookup_follows_fire_turn() -> void:
	var early: StageDefinition = StageDefinition.new()
	early.max_turn = 10
	var late: StageDefinition = StageDefinition.new()
	late.max_turn = -1
	var config: GameConfig = GameConfig.new()
	config.stages = [early, late] as Array[StageDefinition]
	assert_eq(config.stage_for(10), early)
	assert_eq(config.stage_for(11), late)
