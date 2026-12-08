extends Resource
class_name PlayerProfile
## Dữ liệu người chơi sẽ được lưu ra file.

var player_name: String = "Player"
var play_time: float = 0.0
var inventory: Dictionary = {}
var achievements: Array = []
var best_score: int = 0
## Đã mua gói Remove Ads (lưu cùng hồ sơ để khôi phục được).
var ads_removed: bool = false
## Màu mascot đại diện người chơi (BlockCodes).
var mascot_code: int = BlockCodes.BLUE
var country: String = "Vietnam"
var games_played: int = 0
var total_score: int = 0
## Hệ số combo cao nhất từng đạt.
var best_combo: float = 1.0
var xp: int = 0
## Thời điểm (unix) ghi nhận ván đầu tiên; 0 = chưa chơi.
var joined_unix: int = 0
## "YYYY-MM-DD" -> điểm cao nhất trong ngày đó (giữ khoảng 35 ngày gần nhất).
var daily_scores: Dictionary = {}
## Kỳ xếp hạng ("0","1","2") -> hạng ở lần xem trước, để hiện mũi tên lên/xuống.
var last_ranks: Dictionary = {}

func add_item(item_id: StringName, quantity: int = 1) -> void:
	var key: String = String(item_id)
	inventory[key] = int(inventory.get(key, 0)) + quantity

## Ghi nhận điểm một ván. Trả về true nếu là kỷ lục mới.
func submit_score(score: int) -> bool:
	if score > best_score:
		best_score = score
		return true
	return false

func to_dict() -> Dictionary:
	return {
		"player_name": player_name,
		"play_time": play_time,
		"inventory": inventory,
		"achievements": achievements,
		"best_score": best_score,
		"ads_removed": ads_removed,
		"mascot_code": mascot_code,
		"country": country,
		"games_played": games_played,
		"total_score": total_score,
		"best_combo": best_combo,
		"xp": xp,
		"joined_unix": joined_unix,
		"daily_scores": daily_scores,
		"last_ranks": last_ranks,
	}

func from_dict(data: Dictionary) -> void:
	player_name = str(data.get("player_name", player_name))
	play_time = float(data.get("play_time", play_time))
	inventory = data.get("inventory", {})
	achievements = data.get("achievements", [])
	best_score = int(data.get("best_score", best_score))
	ads_removed = bool(data.get("ads_removed", ads_removed))
	mascot_code = int(data.get("mascot_code", mascot_code))
	country = str(data.get("country", country))
	games_played = int(data.get("games_played", games_played))
	total_score = int(data.get("total_score", total_score))
	best_combo = float(data.get("best_combo", best_combo))
	xp = int(data.get("xp", xp))
	joined_unix = int(data.get("joined_unix", joined_unix))
	daily_scores = data.get("daily_scores", {})
	last_ranks = data.get("last_ranks", {})
