extends RefCounted
class_name PlayGamesIds
## ID bảng xếp hạng và thành tựu trên Google Play Console. Thay các giá trị "REPLACE_..." bằng ID thật
## (dạng "CgkI...") lấy ở Play Console > Play Games Services > Leaderboards / Achievements.
## Còn giữ nguyên "REPLACE_..." thì GameServices bỏ qua mục đó (không gửi lên Google).

const PLACEHOLDER_PREFIX: String = "REPLACE_"

const LEADERBOARD_BEST: String = "REPLACE_LEADERBOARD_BEST_SCORE"

## Thành tựu nội bộ -> ID Google Play.
const ACHIEVEMENTS: Dictionary = {
	&"first_game": "REPLACE_ACH_FIRST_GAME",
	&"first_pickup": "REPLACE_ACH_FIRST_PICKUP",
	&"score_1000": "REPLACE_ACH_SCORE_1000",
	&"score_5000": "REPLACE_ACH_SCORE_5000",
	&"score_10000": "REPLACE_ACH_SCORE_10000",
	&"score_25000": "REPLACE_ACH_SCORE_25000",
	&"score_50000": "REPLACE_ACH_SCORE_50000",
	&"score_100000": "REPLACE_ACH_SCORE_100000",
	&"score_250000": "REPLACE_ACH_SCORE_250000",
	&"combo_3": "REPLACE_ACH_COMBO_3",
	&"combo_5": "REPLACE_ACH_COMBO_5",
	&"combo_8": "REPLACE_ACH_COMBO_8",
	&"combo_12": "REPLACE_ACH_COMBO_12",
	&"combo_20": "REPLACE_ACH_COMBO_20",
	&"lines_one_game_5": "REPLACE_ACH_LINES_ONE_GAME_5",
	&"lines_one_game_15": "REPLACE_ACH_LINES_ONE_GAME_15",
	&"games_10": "REPLACE_ACH_GAMES_10",
	&"games_50": "REPLACE_ACH_GAMES_50",
	&"games_1000": "REPLACE_ACH_GAMES_1000",
	&"total_1m": "REPLACE_ACH_TOTAL_1M",
	&"streak_3days": "REPLACE_ACH_STREAK_3DAYS",
	&"streak_7days": "REPLACE_ACH_STREAK_7DAYS",
	&"streak_30days": "REPLACE_ACH_STREAK_30DAYS",
	&"level_5": "REPLACE_ACH_LEVEL_5",
	&"level_15": "REPLACE_ACH_LEVEL_15",
	&"level_30": "REPLACE_ACH_LEVEL_30",
	&"pick_mascot": "REPLACE_ACH_PICK_MASCOT",
	&"all_themes": "REPLACE_ACH_ALL_THEMES",
	&"top_10_daily": "REPLACE_ACH_TOP_10_DAILY",
	&"rank_one": "REPLACE_ACH_RANK_ONE",
	&"first_rotate": "REPLACE_ACH_FIRST_ROTATE",
	&"first_fire": "REPLACE_ACH_FIRST_FIRE",
	&"first_line": "REPLACE_ACH_FIRST_LINE",
	&"first_mix": "REPLACE_ACH_FIRST_MIX",
	&"perfect_10": "REPLACE_ACH_PERFECT_10",
	&"lines_double": "REPLACE_ACH_LINES_DOUBLE",
	&"lines_triple": "REPLACE_ACH_LINES_TRIPLE",
	&"lines_quad": "REPLACE_ACH_LINES_QUAD",
	&"lines_total_500": "REPLACE_ACH_LINES_TOTAL_500",
	&"mix_orange": "REPLACE_ACH_MIX_ORANGE",
	&"mix_green": "REPLACE_ACH_MIX_GREEN",
	&"mix_purple": "REPLACE_ACH_MIX_PURPLE",
	&"mix_all_one_game": "REPLACE_ACH_MIX_ALL_ONE_GAME",
	&"mix_total_100": "REPLACE_ACH_MIX_TOTAL_100",
	&"mix_total_1000": "REPLACE_ACH_MIX_TOTAL_1000",
	&"survive_2min": "REPLACE_ACH_SURVIVE_2MIN",
	&"survive_5min": "REPLACE_ACH_SURVIVE_5MIN",
	&"clear_board": "REPLACE_ACH_CLEAR_BOARD",
	&"no_revive_5000": "REPLACE_ACH_NO_REVIVE_5000",
	&"comeback": "REPLACE_ACH_COMEBACK",
}

static func is_configured(id: String) -> bool:
	return not id.is_empty() and not id.begins_with(PLACEHOLDER_PREFIX)

## ID Google Play của thành tựu nội bộ, hoặc "" nếu chưa gắn / chưa cấu hình.
static func achievement_id(local_id: StringName) -> String:
	var id: String = str(ACHIEVEMENTS.get(local_id, ""))
	return id if is_configured(id) else ""
