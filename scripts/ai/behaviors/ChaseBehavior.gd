extends AIBehavior
class_name ChaseBehavior
## Thấy địch (hoặc nhớ vị trí địch vừa mất dấu) thì đuổi theo.

## Stop at attack_range * stop_ratio from the target.
@export_range(0.1, 1.0, 0.05) var stop_ratio: float = 0.8
## Below this health ratio the actor stops chasing.
@export_range(0.0, 1.0, 0.05) var min_health_ratio: float = 0.25
## Arrival distance when walking to a remembered (not visible) position (pixels).
@export_range(1.0, 100.0, 1.0, "suffix:px") var remembered_stop_distance: float = 8.0
## Re-issue the chase move after this many seconds.
@export_range(0.1, 10.0, 0.1, "suffix:s") var move_timeout: float = 2.0

func _init() -> void:
	priority = 10

func evaluate(context: AIContext) -> ActorCommand:
	if context.snapshot.is_low_health(min_health_ratio):
		return null
	var stop: float = context.actor.model.attack_range * stop_ratio
	var destination: Vector2
	var target: Actor = context.snapshot.get_nearest_hostile()
	if target != null:
		destination = target.global_position
	elif context.snapshot.has_remembered_hostile:
		destination = context.snapshot.remembered_hostile_position
		stop = remembered_stop_distance
	else:
		return null
	if context.actor.global_position.distance_to(destination) <= stop:
		return null
	return MoveToCommand.new(destination, stop, move_timeout)
