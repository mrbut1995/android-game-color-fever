extends TestCase

func test_turn_time_starts_at_t0_and_decays() -> void:
	var config: GameConfig = GameConfig.new()
	assert_almost_eq(TurnTimer.turn_time(config, 0), 13.5)
	assert_almost_eq(TurnTimer.turn_time(config, 1), 13.5 * 0.99)

func test_turn_time_never_drops_below_t_min() -> void:
	var config: GameConfig = GameConfig.new()
	assert_almost_eq(TurnTimer.turn_time(config, 500), config.t_min)

func test_refill_adds_bonus_below_cap() -> void:
	var config: GameConfig = GameConfig.new()
	var base: float = TurnTimer.turn_time(config, 10)
	assert_almost_eq(TurnTimer.refill(config, 10, 1.75), base + 1.75)

func test_refill_is_capped() -> void:
	var config: GameConfig = GameConfig.new()
	var base: float = TurnTimer.turn_time(config, 10)
	assert_almost_eq(TurnTimer.refill(config, 10, 100.0), base * config.max_time_cap_mult)

func test_refill_without_bonus_equals_turn_time() -> void:
	var config: GameConfig = GameConfig.new()
	assert_almost_eq(TurnTimer.refill(config, 20, 0.0), TurnTimer.turn_time(config, 20))
