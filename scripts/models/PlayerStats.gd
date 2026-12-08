extends RefCounted
class_name PlayerStats
## Thống kê người chơi: ghi nhận một ván, cấp độ/XP, điểm theo ngày, điểm theo kỳ xếp hạng.

enum Period { DAY, WEEK, MONTH }

const XP_PER_LEVEL: int = 250
const XP_BASE_PER_RUN: int = 20
const SCORE_PER_XP: int = 10
const SECONDS_PER_DAY: int = 86400
## Số ngày điểm được giữ lại trong hồ sơ.
const KEEP_DAYS: int = 35
## Số ngày của mỗi kỳ, theo thứ tự enum Period.
const PERIOD_DAYS: Array[int] = [1, 7, 30]
## Chữ cái đầu thứ trong tuần, theo weekday của Godot (0 = Chủ nhật).
const WEEKDAY_LETTERS: String = "SMTWTFS"

## "2026-12-06" cho một mốc unix.
static func day_key(unix: float) -> String:
	return Time.get_date_string_from_unix_time(int(unix))

static func now_unix() -> float:
	return Time.get_unix_time_from_system()

## Ghi nhận một ván đã kết thúc. Trả về true nếu phá kỷ lục.
static func record_run(profile: PlayerProfile, score: int, multiplier: float, unix: float) -> bool:
	profile.games_played += 1
	profile.total_score += score
	profile.best_combo = maxf(profile.best_combo, multiplier)
	profile.xp += XP_BASE_PER_RUN + score / SCORE_PER_XP
	if profile.joined_unix == 0:
		profile.joined_unix = int(unix)
	var key: String = day_key(unix)
	if score > int(profile.daily_scores.get(key, 0)):
		profile.daily_scores[key] = score
	_trim_history(profile)
	return profile.submit_score(score)

static func _trim_history(profile: PlayerProfile) -> void:
	var keys: Array = profile.daily_scores.keys()
	keys.sort()
	while keys.size() > KEEP_DAYS:
		profile.daily_scores.erase(keys.pop_front())

static func level(xp: int) -> int:
	return xp / XP_PER_LEVEL + 1

static func xp_in_level(xp: int) -> int:
	return xp % XP_PER_LEVEL

static func average_score(profile: PlayerProfile) -> int:
	if profile.games_played <= 0:
		return 0
	return profile.total_score / profile.games_played

## `count` ngày liên tiếp kết thúc ở `end_unix`, cũ nhất trước: [{key, label, score}].
static func last_days(profile: PlayerProfile, end_unix: float, count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in count:
		var unix: float = end_unix - float((count - 1 - i) * SECONDS_PER_DAY)
		var key: String = day_key(unix)
		var weekday: int = int(Time.get_datetime_dict_from_unix_time(int(unix)).weekday)
		out.append({"key": key, "label": WEEKDAY_LETTERS[weekday], "score": int(profile.daily_scores.get(key, 0))})
	return out

## Điểm của người chơi trong một kỳ: Day = điểm cao nhất hôm nay; Week/Month = tổng điểm cao nhất mỗi ngày trong kỳ.
static func period_score(profile: PlayerProfile, period: int, end_unix: float) -> int:
	var days: Array[Dictionary] = last_days(profile, end_unix, PERIOD_DAYS[period])
	var total: int = 0
	for day in days:
		total += int(day.score)
	return total
