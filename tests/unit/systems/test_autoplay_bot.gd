extends TestCase
## AutoPlayBot + AutoPlayChecks (công cụ dev của scene autoplay): bot chơi trọn ván không vi phạm bất biến nào.

const CONFIG_PATH: String = "res://data/config/game_config.tres"
const MAX_MOVES: int = 600
const TICK_SEC: float = 0.3

func _apply(actions: GameActions, move: AutoPlayMove) -> void:
	match move.kind:
		AutoPlayMove.Kind.PARK:
			actions.park(move.side)
		AutoPlayMove.Kind.ROTATE:
			actions.rotate(move.side, move.steps)
		AutoPlayMove.Kind.FIRE:
			actions.fire(move.side)

## Chơi tới khi hết ván; trả về lỗi bất biến đầu tiên (rỗng nếu không có) và số cú bắn đã thực hiện.
func _play(mode: AutoPlayBot.Mode, seed_value: int) -> Dictionary:
	var config: GameConfig = load(CONFIG_PATH) as GameConfig
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var actions: GameActions = GameActions.new(GameStateFactory.new_run(config, rng), rng)
	var bot: AutoPlayBot = AutoPlayBot.new(config, rng)
	bot.mode = mode
	var fires: int = 0
	var first_error: String = ""
	for i in MAX_MOVES:
		if actions.is_over:
			break
		var move: AutoPlayMove = bot.next_move(actions.state)
		if move.kind == AutoPlayMove.Kind.FIRE:
			fires += 1
		_apply(actions, move)
		actions.tick(TICK_SEC)
		var errors: PackedStringArray = AutoPlayChecks.check(actions.state, config)
		if not errors.is_empty() and first_error.is_empty():
			first_error = errors[0]
	return {"error": first_error, "fires": fires, "over": actions.is_over}

func test_first_move_on_a_fresh_run_is_a_park() -> void:
	var config: GameConfig = load(CONFIG_PATH) as GameConfig
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1
	var bot: AutoPlayBot = AutoPlayBot.new(config, rng)
	var move: AutoPlayMove = bot.next_move(GameStateFactory.new_run(config, rng))
	assert_eq(move.kind, AutoPlayMove.Kind.PARK)

func test_smart_bot_plays_whole_runs_without_violations() -> void:
	for seed_value in [3, 17, 42]:
		var outcome: Dictionary = _play(AutoPlayBot.Mode.SMART, seed_value)
		assert_eq(outcome["error"], "", "seed %d" % seed_value)
		assert_true(int(outcome["fires"]) > 0, "bot must fire at least once")

func test_chaos_bot_plays_whole_runs_without_violations() -> void:
	for seed_value in [5, 23, 99]:
		var outcome: Dictionary = _play(AutoPlayBot.Mode.CHAOS, seed_value)
		assert_eq(outcome["error"], "", "seed %d" % seed_value)

func test_checks_flag_lock_on_board_and_bad_rotation() -> void:
	var config: GameConfig = GameConfig.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var state: GameState = GameStateFactory.new_run(config, rng)
	assert_true(AutoPlayChecks.check(state, config).is_empty())
	var board: PackedInt32Array = state.board.duplicate()
	board[0] = BlockCodes.LOCK
	state.set_board(board)
	state.rotation_left = config.rotation_max + 1
	var errors: PackedStringArray = AutoPlayChecks.check(state, config)
	assert_eq(errors.size(), 2)
