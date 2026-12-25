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

func _lock_stage() -> StageDefinition:
	var stage: StageDefinition = StageDefinition.new()
	stage.k_low = 4
	stage.k_high = 5
	stage.k_low_weight = 50
	stage.weight_basic = 100
	stage.weight_mixed = 0
	stage.weight_white = 0
	stage.weight_black = 0
	stage.lock_chance = 100
	stage.lock_weight_1 = 0
	stage.lock_weight_2 = 0
	stage.lock_weight_3 = 100
	return stage

func test_locks_reduce_block_count_and_keep_a_colour() -> void:
	var config: GameConfig = GameConfig.new()
	config.stages.append(_lock_stage())
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	for i in 50:
		var bar: PackedInt32Array = BarGenerator.generate(config, 1, 0, rng)
		var locks: int = 0
		var colours: int = 0
		for code in bar:
			if code == BlockCodes.LOCK:
				locks += 1
			elif BlockCodes.is_shootable(code):
				colours += 1
		assert_eq(locks, 3)
		assert_true(colours >= 1 and colours <= 2, "k = min(k, 5 - locks)")

func test_bar_always_has_a_colour_block() -> void:
	var stage: StageDefinition = StageDefinition.new()
	stage.k_low = 1
	stage.k_high = 1
	stage.weight_basic = 0
	stage.weight_mixed = 0
	stage.weight_white = 100
	stage.weight_black = 0
	var config: GameConfig = GameConfig.new()
	config.stages.append(stage)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 9
	for i in 30:
		var bar: PackedInt32Array = BarGenerator.generate(config, 1, 0, rng)
		var colour: bool = false
		for code in bar:
			colour = colour or BlockCodes.is_color(code)
		assert_true(colour, "white-only bar is converted to a colour block")

func test_stage_colors_grow_with_color_count() -> void:
	var stage: StageDefinition = StageDefinition.new()
	stage.color_count = 3
	assert_eq(BarGenerator.stage_colors(stage), [BlockCodes.RED, BlockCodes.BLUE, BlockCodes.YELLOW])
	stage.color_count = 6
	assert_eq(BarGenerator.stage_colors(stage).size(), 6)

func test_random_stack_has_two_different_colors_from_the_palette() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var colors: Array[int] = [BlockCodes.RED, BlockCodes.BLUE, BlockCodes.YELLOW]
	for i in 30:
		var stack: int = BarGenerator.random_stack(colors, rng)
		assert_true(BlockCodes.is_stack(stack))
		for color in BlockCodes.colors_of(stack):
			assert_true(colors.has(color))
