extends ActorCommand
class_name StopCommand
## Hủy lệnh đang chạy và xóa hàng đợi.

func _init() -> void:
	priority = Priority.HIGH

func get_id() -> StringName:
	return &"stop"

func start(actor: Actor) -> void:
	actor.command_handler.clear()
