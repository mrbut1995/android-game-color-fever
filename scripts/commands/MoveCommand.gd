extends ActorCommand
class_name MoveCommand
## Đi một bước theo hướng (dùng cho input liên tục của PC).

var direction: Vector2

func _init(p_direction: Vector2 = Vector2.ZERO) -> void:
	direction = p_direction

func get_id() -> StringName:
	return &"move"

func start(actor: Actor) -> void:
	actor.move(direction)
