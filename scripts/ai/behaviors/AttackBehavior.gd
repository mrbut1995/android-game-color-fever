extends AIBehavior
class_name AttackBehavior
## Địch trong tầm đánh thì tấn công (đang cooldown thì đứng chờ).

func _init() -> void:
	priority = 20

func evaluate(context: AIContext) -> ActorCommand:
	var target: Actor = context.snapshot.get_nearest_hostile()
	if target == null:
		return null
	var distance: float = context.actor.global_position.distance_to(target.global_position)
	if distance > context.actor.model.attack_range:
		return null
	if context.handler.is_on_cooldown(&"attack"):
		return null
	return AttackCommand.new(target)
