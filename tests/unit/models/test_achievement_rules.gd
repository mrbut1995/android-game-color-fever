extends TestCase
## AchievementRules + PlayGamesIds: luật mở thành tựu (đợt 1) và ánh xạ ID Google Play.

const NOW: float = 1796558400.0
const DAY: float = 86400.0

func _earned(p: PlayerProfile, score: int, lines: int = 0, streak: int = 0) -> Array[StringName]:
	var run: RunStats = RunStats.new()
	run.score = score
	run.lines = lines
	run.best_streak = streak
	return AchievementRules.earned(p, run, NOW)

func test_first_game_only() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.mascot_code = BlockCodes.BLUE
	PlayerStats.record_run(p, 200, 1.0, NOW)
	assert_eq(_earned(p, 200), [&"first_game"] as Array[StringName])

func test_score_thresholds_accumulate() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	PlayerStats.record_run(p, 26000, 1.0, NOW)
	var got: Array[StringName] = _earned(p, 26000)
	for id in [&"score_1000", &"score_5000", &"score_10000", &"score_25000"]:
		assert_has(got, id)
	assert_false(got.has(&"score_50000"))

func test_combo_uses_best_streak_not_multiplier() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	PlayerStats.record_run(p, 500, 2.5, NOW)
	var got: Array[StringName] = _earned(p, 500, 0, 9)
	assert_has(got, &"combo_3")
	assert_has(got, &"combo_5")
	assert_has(got, &"combo_8")
	assert_false(got.has(&"combo_12"))

func test_lines_in_one_game() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	PlayerStats.record_run(p, 100, 1.0, NOW)
	var got: Array[StringName] = _earned(p, 100, 15)
	assert_has(got, &"lines_one_game_5")
	assert_has(got, &"lines_one_game_15")

func test_play_streak_days() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	for i in 3:
		PlayerStats.record_run(p, 100, 1.0, NOW - float(i) * DAY)
	assert_eq(AchievementRules.play_streak_days(p, NOW), 3)
	assert_has(_earned(p, 100), &"streak_3days")
	assert_false(_earned(p, 100).has(&"streak_7days"))
	assert_eq(AchievementRules.play_streak_days(p, NOW + 2.0 * DAY), 0)

func test_level_and_mascot() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.mascot_code = BlockCodes.RED
	p.xp = PlayerStats.XP_PER_LEVEL * 4
	PlayerStats.record_run(p, 1, 1.0, NOW)
	var got: Array[StringName] = _earned(p, 1)
	assert_has(got, &"level_5")
	assert_has(got, &"pick_mascot")
	assert_false(got.has(&"level_15"))

func test_incremental_progress_is_capped_and_unlocks_at_target() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.games_played = 12
	p.total_score = 2000000
	var steps: Dictionary = AchievementRules.progress(p)
	assert_eq(int(steps[&"games_10"]), 10)
	assert_eq(int(steps[&"games_50"]), 12)
	assert_eq(int(steps[&"total_1m"]), 1000000)
	assert_true(AchievementRules.is_incremental(&"games_50"))
	assert_false(AchievementRules.is_incremental(&"score_1000"))
	var got: Array[StringName] = _earned(p, 0)
	assert_has(got, &"games_10")
	assert_has(got, &"total_1m")
	assert_false(got.has(&"games_50"))

func test_every_rule_id_has_a_play_games_slot_and_a_title() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.games_played = 5000
	p.total_score = 5000000
	p.xp = PlayerStats.XP_PER_LEVEL * 40
	p.mascot_code = BlockCodes.RED
	p.themes_used = ["candy", "mint", "night", "sunny"]
	for i in 31:
		p.daily_scores[PlayerStats.day_key(NOW - float(i) * DAY)] = 1
	var got: Array[StringName] = _earned(p, 300000, 20, 25)
	assert_eq(got.size(), 28)
	for id in got:
		assert_true(PlayGamesIds.ACHIEVEMENTS.has(id), "thiếu ID Play Games cho %s" % id)
		assert_true(AchievementManager.DEFINITIONS.has(id), "thiếu tên cho %s" % id)

func test_placeholder_ids_are_not_configured() -> void:
	assert_false(PlayGamesIds.is_configured(PlayGamesIds.LEADERBOARD_BEST))
	assert_eq(PlayGamesIds.achievement_id(&"first_game"), "")
	assert_true(PlayGamesIds.is_configured("CgkIabc123"))
	assert_eq(PlayGamesIds.achievement_id(&"unknown"), "")

func test_rank_achievements() -> void:
	assert_eq(AchievementRules.rank_earned(0, 0), [] as Array[StringName])
	assert_eq(AchievementRules.rank_earned(0, 10), [&"top_10_daily"] as Array[StringName])
	assert_eq(AchievementRules.rank_earned(0, 11), [] as Array[StringName])
	assert_eq(AchievementRules.rank_earned(1, 5), [] as Array[StringName])
	assert_eq(AchievementRules.rank_earned(2, 1), [&"rank_one"] as Array[StringName])
	assert_eq(AchievementRules.rank_earned(0, 1), [&"top_10_daily", &"rank_one"] as Array[StringName])

func test_all_themes_progress_and_round_trip() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.themes_used = ["candy", "mint", "night"]
	assert_eq(int(AchievementRules.progress(p)[&"all_themes"]), 3)
	assert_false(AchievementRules.earned(p, RunStats.new(), NOW).has(&"all_themes"))
	p.themes_used.append("sunny")
	assert_has(AchievementRules.earned(p, RunStats.new(), NOW), &"all_themes")
	var copy: PlayerProfile = PlayerProfile.new()
	copy.from_dict(p.to_dict())
	assert_eq(copy.themes_used.size(), 4)
