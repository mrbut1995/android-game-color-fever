extends Component
class_name Interactable
## Gắn vào entity để cho phép tương tác (rương, NPC nói chuyện, vật nhặt...).

signal interacted(by: WorldEntity)

@export var prompt: String = "Interact"

func _ready() -> void:
	add_to_group(Groups.INTERACTABLE)

func interact(by: WorldEntity) -> void:
	if not enabled:
		return
	interacted.emit(by)
	_on_interact(by)

func _on_interact(_by: WorldEntity) -> void:
	pass
