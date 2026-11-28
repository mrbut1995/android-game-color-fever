extends ActorCommand
class_name InteractCommand

func get_id() -> StringName:
	return &"interact"

func get_cooldown(actor: Actor) -> float:
	if actor.model == null:
		return 0.0
	return actor.model.interact_cooldown

func start(actor: Actor) -> void:
	actor.interact()
