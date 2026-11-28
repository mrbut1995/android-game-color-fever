extends Interactable
class_name PickupComponent
## Cho phép nhặt item: phát EventBus.item_picked_up rồi xóa item khỏi world.

func _on_interact(by: WorldEntity) -> void:
	var item := get_entity() as Item
	if item == null or item.model == null:
		return
	EventBus.item_picked_up.emit(item.model, by)
	item.queue_free()
