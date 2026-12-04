extends TestCase
## Điều phối hint tay: chờ đứng yên một phần thời gian lượt, chạm thì tắt, làm đúng thì ghi nhớ, chậm đồng hồ khi hint hiện.

var _shown: Array[int] = []
var _hidden: int = 0
var _learned: Array[String] = []

func _on_shown(kind: int, _side: int) -> void:
	_shown.append(kind)

func _on_hidden() -> void:
	_hidden += 1

func _on_learned(key: String) -> void:
	_learned.append(key)

func _make() -> HintDirector:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var config: GameConfig = GameConfig.new()
	var director: HintDirector = HintDirector.new(config)
	director.bind(GameStateFactory.new_run(config, rng))
	director.hint_shown.connect(_on_shown)
	director.hint_hidden.connect(_on_hidden)
	director.learned.connect(_on_learned)
	return director

func test_hint_appears_after_a_third_of_the_turn_time() -> void:
	var director: HintDirector = _make()
	var threshold: float = director.idle_threshold()
	director.tick(threshold * 0.9, true)
	assert_false(director.is_showing())
	director.tick(threshold * 0.2, true)
	assert_true(director.is_showing())
	assert_eq(_shown.size(), 1)
	assert_eq(_shown[0], int(HintPick.Kind.PARK))

func test_threshold_follows_config_fraction() -> void:
	var director: HintDirector = _make()
	var state_time: float = GameConfig.new().t0
	assert_almost_eq(director.idle_threshold(), state_time * GameConfig.new().hint_idle_fraction, 0.6)

func test_followup_hints_come_sooner_and_slow_the_clock() -> void:
	var director: HintDirector = _make()
	var first: float = director.idle_threshold()
	director.tick(first + 0.1, true)
	director.note_input()
	assert_true(director.idle_threshold() < first)
	assert_almost_eq(director.time_scale(), GameConfig.new().hint_beginner_time_scale)

func test_quick_player_keeps_normal_speed_and_wait() -> void:
	var director: HintDirector = _make()
	director.note_learned(HintPick.KEY_PARK)
	assert_almost_eq(director.time_scale(), 1.0)

func test_every_run_starts_the_tutorial_again() -> void:
	var director: HintDirector = _make()
	director.note_learned(HintPick.KEY_PARK)
	assert_true(director.has_learned(HintPick.KEY_PARK))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	director.bind(GameStateFactory.new_run(GameConfig.new(), rng))
	assert_false(director.has_learned(HintPick.KEY_PARK))

func test_touch_hides_the_hint_and_restarts_the_wait() -> void:
	var director: HintDirector = _make()
	director.tick(director.idle_threshold() + 0.1, true)
	assert_true(director.is_showing())
	director.note_input()
	assert_false(director.is_showing())
	assert_eq(_hidden, 1)
	director.tick(director.idle_threshold() * 0.5, true)
	assert_false(director.is_showing())

func test_inactive_screen_never_counts_idle_time() -> void:
	var director: HintDirector = _make()
	director.tick(director.idle_threshold() * 5.0, false)
	assert_false(director.is_showing())

func test_time_slows_only_while_the_hint_shows() -> void:
	var director: HintDirector = _make()
	assert_almost_eq(director.time_scale(), 1.0)
	director.tick(director.idle_threshold() + 0.1, true)
	assert_almost_eq(director.time_scale(), GameConfig.new().hint_time_scale)

func test_learning_an_action_is_remembered_once_and_hides_the_hint() -> void:
	var director: HintDirector = _make()
	director.tick(director.idle_threshold() + 0.1, true)
	director.note_learned(HintPick.KEY_PARK)
	director.note_learned(HintPick.KEY_PARK)
	assert_eq(_learned.size(), 1)
	assert_eq(_learned[0], HintPick.KEY_PARK)
	assert_false(director.is_showing())
