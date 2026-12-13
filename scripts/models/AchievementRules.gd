extends RefCounted
class_name AchievementRules
## Luật mở thành tựu (thuần dữ liệu, dễ test): đủ 50 thành tựu của docs/achievements.md (hạng bảng xếp hạng xét riêng ở rank_earned).
## "Combo" là chuỗi bắn trúng liên tiếp của ván (GameState.best_streak), không phải hệ số nhân điểm.
## "Trộn màu" trong game là bóc lớp: khối cơ bản bắn trúng khối pha (tím/cam/lục) sẽ bóc đúng màu đó ra (LaneFx.Kind.STRIP).

const SCORE_STEPS: Dictionary = {
	&"score_1000": 1000, &"score_5000": 5000, &"score_10000": 10000, &"score_25000": 25000,
	&"score_50000": 50000, &"score_100000": 100000, &"score_250000": 250000,
}
const COMBO_STEPS: Dictionary = {
	&"combo_3": 3, &"combo_5": 5, &"combo_8": 8, &"combo_12": 12, &"combo_20": 20,
}
const LINES_STEPS: Dictionary = {&"lines_one_game_5": 5, &"lines_one_game_15": 15}
const STREAK_DAY_STEPS: Dictionary = {&"streak_3days": 3, &"streak_7days": 7, &"streak_30days": 30}
const LEVEL_STEPS: Dictionary = {&"level_5": 5, &"level_15": 15, &"level_30": 30}
## Thành tựu tăng dần trên Google Play: id -> số bước cần để mở (khớp số bước khai báo ở Console).
const INCREMENTAL_STEPS: Dictionary = {
	&"games_10": 10, &"games_50": 50, &"games_1000": 1000, &"total_1m": 1000000,
	&"perfect_10": 10, &"lines_total_500": 500, &"mix_total_100": 100, &"mix_total_1000": 1000,
	&"all_themes": 4,
}
const LINES_PER_SHOT_STEPS: Dictionary = {&"lines_double": 2, &"lines_triple": 3, &"lines_quad": 4}
const SURVIVE_STEPS: Dictionary = {&"survive_2min": 120.0, &"survive_5min": 300.0}
## Màu pha -> thành tựu "lần đầu bóc lớp màu đó".
const STRIP_COLOR_IDS: Dictionary = {
	BlockCodes.ORANGE: &"mix_orange", BlockCodes.GREEN: &"mix_green", BlockCodes.PURPLE: &"mix_purple",
}
const RANK_DAILY_SPAN: int = 0
const TOP_DAILY_RANK: int = 10
const NO_REVIVE_SCORE: int = 5000
const COMEBACK_SCORE: int = 2000
const DEFAULT_MASCOT: int = BlockCodes.BLUE

static func is_incremental(id: StringName) -> bool:
	return INCREMENTAL_STEPS.has(id)

## Tiến độ hiện tại (đã chặn trần) của các thành tựu tăng dần.
static func progress(profile: PlayerProfile) -> Dictionary:
	var values: Dictionary = {
		&"games_10": profile.games_played, &"games_50": profile.games_played,
		&"games_1000": profile.games_played, &"total_1m": profile.total_score,
		&"perfect_10": profile.perfect_total, &"lines_total_500": profile.lines_total,
		&"mix_total_100": profile.strips_total, &"mix_total_1000": profile.strips_total,
		&"all_themes": profile.themes_used.size(),
	}
	var out: Dictionary = {}
	for id in INCREMENTAL_STEPS:
		out[id] = mini(int(values[id]), int(INCREMENTAL_STEPS[id]))
	return out

## Số ngày chơi liên tiếp kết thúc ở ngày của `unix` (tính cả hôm nay).
static func play_streak_days(profile: PlayerProfile, unix: float) -> int:
	var days: int = 0
	var cursor: float = unix
	while profile.daily_scores.has(PlayerStats.day_key(cursor)):
		days += 1
		cursor -= float(PlayerStats.SECONDS_PER_DAY)
	return days

## `profile` là hồ sơ SAU khi đã ghi nhận ván này (RunStats.apply_to + PlayerStats.record_run); `run` là số liệu riêng của ván đó.
static func earned(profile: PlayerProfile, run: RunStats, unix: float) -> Array[StringName]:
	var out: Array[StringName] = []
	if profile.games_played >= 1:
		out.append(&"first_game")
	if profile.rotates_total >= 1:
		out.append(&"first_rotate")
	if profile.fires_total >= 1:
		out.append(&"first_fire")
	if profile.lines_total >= 1:
		out.append(&"first_line")
	if profile.strips_total >= 1:
		out.append(&"first_mix")
	_append_reached(out, SCORE_STEPS, run.score)
	_append_reached(out, COMBO_STEPS, run.best_streak)
	_append_reached(out, LINES_STEPS, run.lines)
	_append_reached(out, LINES_PER_SHOT_STEPS, run.best_lines_per_shot)
	_append_reached(out, STREAK_DAY_STEPS, play_streak_days(profile, unix))
	_append_reached(out, LEVEL_STEPS, PlayerStats.level(profile.xp))
	for code in STRIP_COLOR_IDS:
		if int(profile.strip_counts.get(str(code), 0)) > 0:
			out.append(STRIP_COLOR_IDS[code])
	if _stripped_all_colors(run):
		out.append(&"mix_all_one_game")
	for id in SURVIVE_STEPS:
		if run.seconds >= float(SURVIVE_STEPS[id]):
			out.append(id)
	if run.board_cleared:
		out.append(&"clear_board")
	if not run.revived and run.score >= NO_REVIVE_SCORE:
		out.append(&"no_revive_5000")
	if run.revived and run.score - run.score_at_revive >= COMEBACK_SCORE:
		out.append(&"comeback")
	var steps: Dictionary = progress(profile)
	for id in INCREMENTAL_STEPS:
		if int(steps[id]) >= int(INCREMENTAL_STEPS[id]):
			out.append(id)
	if profile.mascot_code != DEFAULT_MASCOT:
		out.append(&"pick_mascot")
	return out

## Thành tựu theo hạng Google Play: `time_span` là PlayGamesLeaderboardVariant.TimeSpan (0 ngày, 1 tuần, 2 mọi thời đại), `rank` <= 0 nghĩa là chưa có hạng.
static func rank_earned(time_span: int, rank: int) -> Array[StringName]:
	var out: Array[StringName] = []
	if rank <= 0:
		return out
	if time_span == RANK_DAILY_SPAN and rank <= TOP_DAILY_RANK:
		out.append(&"top_10_daily")
	if rank == 1:
		out.append(&"rank_one")
	return out

static func _stripped_all_colors(run: RunStats) -> bool:
	for code in STRIP_COLOR_IDS:
		if int(run.strips.get(code, 0)) <= 0:
			return false
	return true

static func _append_reached(out: Array[StringName], steps: Dictionary, value: int) -> void:
	for id in steps:
		if value >= int(steps[id]):
			out.append(id)
