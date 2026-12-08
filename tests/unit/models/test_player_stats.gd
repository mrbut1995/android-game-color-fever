extends TestCase
## PlayerStats + RankingBoard: ghi nhận ván, XP/cấp, điểm theo ngày/kỳ, bảng xếp hạng mô phỏng.

const DAY: float = 86400.0
## 2026-12-06 12:00 UTC
const NOW: float = 1796558400.0

func test_record_run_updates_totals_and_best() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	assert_true(PlayerStats.record_run(p, 1000, 2.0, NOW))
	assert_false(PlayerStats.record_run(p, 400, 5.0, NOW))
	assert_eq(p.games_played, 2)
	assert_eq(p.total_score, 1400)
	assert_eq(p.best_score, 1000)
	assert_almost_eq(p.best_combo, 5.0)
	assert_eq(PlayerStats.average_score(p), 700)
	assert_eq(int(p.daily_scores[PlayerStats.day_key(NOW)]), 1000)
	assert_eq(p.joined_unix, int(NOW))

func test_xp_and_level() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	PlayerStats.record_run(p, 1000, 1.0, NOW)
	assert_eq(p.xp, PlayerStats.XP_BASE_PER_RUN + 1000 / PlayerStats.SCORE_PER_XP)
	assert_eq(PlayerStats.level(0), 1)
	assert_eq(PlayerStats.level(PlayerStats.XP_PER_LEVEL), 2)
	assert_eq(PlayerStats.xp_in_level(PlayerStats.XP_PER_LEVEL + 5), 5)

func test_average_is_zero_without_games() -> void:
	assert_eq(PlayerStats.average_score(PlayerProfile.new()), 0)

func test_last_days_orders_oldest_first_and_fills_scores() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	PlayerStats.record_run(p, 300, 1.0, NOW - DAY)
	PlayerStats.record_run(p, 500, 1.0, NOW)
	var days: Array[Dictionary] = PlayerStats.last_days(p, NOW, 7)
	assert_eq(days.size(), 7)
	assert_eq(int(days[6].score), 500)
	assert_eq(int(days[5].score), 300)
	assert_eq(int(days[0].score), 0)
	assert_eq(str(days[6].label).length(), 1)

func test_period_scores_day_week_month() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	PlayerStats.record_run(p, 300, 1.0, NOW - 2.0 * DAY)
	PlayerStats.record_run(p, 500, 1.0, NOW)
	PlayerStats.record_run(p, 200, 1.0, NOW - 20.0 * DAY)
	assert_eq(PlayerStats.period_score(p, PlayerStats.Period.DAY, NOW), 500)
	assert_eq(PlayerStats.period_score(p, PlayerStats.Period.WEEK, NOW), 800)
	assert_eq(PlayerStats.period_score(p, PlayerStats.Period.MONTH, NOW), 1000)

func test_history_is_trimmed() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	for i in PlayerStats.KEEP_DAYS + 10:
		PlayerStats.record_run(p, 10, 1.0, NOW - float(i) * DAY)
	assert_eq(p.daily_scores.size(), PlayerStats.KEEP_DAYS)

func test_profile_round_trip_keeps_player_fields() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	PlayerStats.record_run(p, 700, 3.0, NOW)
	p.mascot_code = BlockCodes.ORANGE
	p.last_ranks["0"] = 12
	var q: PlayerProfile = PlayerProfile.new()
	q.from_dict(p.to_dict())
	assert_eq(q.games_played, 1)
	assert_eq(q.mascot_code, BlockCodes.ORANGE)
	assert_eq(int(q.daily_scores[PlayerStats.day_key(NOW)]), 700)
	assert_eq(int(q.last_ranks["0"]), 12)

func test_board_is_sorted_and_deterministic() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	var a: RankingBoard = RankingBoard.build(p, PlayerStats.Period.DAY, NOW)
	var b: RankingBoard = RankingBoard.build(p, PlayerStats.Period.DAY, NOW)
	assert_eq(a.entries.size(), RankingBoard.TOP_COUNT)
	for i in a.entries.size():
		assert_eq(int(a.entries[i].rank), i + 1)
		assert_eq(a.entries[i].score, b.entries[i].score)
		if i > 0:
			assert_true(int(a.entries[i - 1].score) >= int(a.entries[i].score))

func test_board_without_score_has_no_rank() -> void:
	var board: RankingBoard = RankingBoard.build(PlayerProfile.new(), PlayerStats.Period.WEEK, NOW)
	assert_eq(board.you_rank, 0)
	assert_eq(board.top_percent(), 0)

func test_better_score_gives_better_rank_and_delta() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	PlayerStats.record_run(p, 1000, 1.0, NOW)
	var low: RankingBoard = RankingBoard.build(p, PlayerStats.Period.DAY, NOW)
	assert_true(low.you_rank > 0)
	low.remember(p)
	PlayerStats.record_run(p, 3000, 1.0, NOW)
	var high: RankingBoard = RankingBoard.build(p, PlayerStats.Period.DAY, NOW)
	assert_true(high.you_rank < low.you_rank)
	assert_eq(high.you_delta, low.you_rank - high.you_rank)
	assert_true(high.top_percent() >= 1)
