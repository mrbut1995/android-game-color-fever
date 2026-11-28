extends RefCounted
class_name WorldSnapshot
## "Ảnh chụp" tình huống quanh một actor tại một thời điểm. Brain đọc cái này để quyết định.
## Các mảng đã sắp xếp theo khoảng cách (gần nhất đứng đầu).

var time: float = 0.0
var self_position: Vector2 = Vector2.ZERO
var health_ratio: float = 1.0

var hostiles: Array[Actor] = []
var allies: Array[Actor] = []
var items: Array[Item] = []

## Vị trí kẻ địch nhìn thấy lần cuối (khi vừa mất dấu, trong thời gian memory_duration).
var has_remembered_hostile: bool = false
var remembered_hostile_position: Vector2 = Vector2.ZERO

func has_hostile() -> bool:
	return get_nearest_hostile() != null

func get_nearest_hostile() -> Actor:
	return _first_valid_actor(hostiles)

func get_nearest_ally() -> Actor:
	return _first_valid_actor(allies)

func get_nearest_item() -> Item:
	for item in items:
		if is_instance_valid(item) and not item.is_queued_for_deletion():
			return item
	return null

func is_low_health(threshold: float) -> bool:
	return health_ratio <= threshold

func _first_valid_actor(list: Array[Actor]) -> Actor:
	for actor in list:
		if is_instance_valid(actor) and actor.model != null and actor.model.is_alive():
			return actor
	return null
