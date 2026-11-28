extends Node
## Quản lý thành tựu. Lưu vào SaveManager.profile.achievements.

const DEFINITIONS: Dictionary = {
	&"first_pickup": "Nhặt vật phẩm đầu tiên",
}

func _ready() -> void:
	EventBus.item_picked_up.connect(_on_item_picked_up)

func is_unlocked(id: StringName) -> bool:
	return String(id) in SaveManager.profile.achievements

func unlock(id: StringName) -> void:
	if is_unlocked(id):
		return
	SaveManager.profile.achievements.append(String(id))
	EventBus.achievement_unlocked.emit(id)

func _on_item_picked_up(_model: ItemModel, _by: WorldEntity) -> void:
	unlock(&"first_pickup")
