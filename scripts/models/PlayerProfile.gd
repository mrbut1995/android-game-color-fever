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
	}

func from_dict(data: Dictionary) -> void:
	player_name = str(data.get("player_name", player_name))
	play_time = float(data.get("play_time", play_time))
	inventory = data.get("inventory", {})
	achievements = data.get("achievements", [])
	best_score = int(data.get("best_score", best_score))
	ads_removed = bool(data.get("ads_removed", ads_removed))
