extends AIBehavior
class_name FleeBehavior
## Máu thấp và đang thấy địch thì bỏ chạy.

## Health ratio at or below which the actor flees.
@export_range(0.0, 1.0, 0.05) var health_threshold: float = 0.25
## How far the flee target is placed from the actor (pixels).
@export_range(10.0, 1000.0, 10.0, "suffix:px") var flee_distance: float = 200.0
## Distance at which the flee move counts as arrived (pixels).
@export_range(1.0, 100.0, 1.0, "suffix:px") var arrive_distance: float = 8.0
## Give up a flee move after this many seconds.
@export_range(0.1, 10.0, 0.1, "suffix:s") var move_timeout: float = 2.0

func _init() -> void:
	priority = 30

func evaluate(context: AIContext) -> ActorCommand:
	if not context.snapshot.is_low_health(health_threshold):
		return null
	var threat: Actor = context.snapshot.get_nearest_hostile()
	if threat == null:
		return null
	var away: Vector2 = (context.actor.global_position - threat.global_position).normalized()
	return MoveToCommand.new(context.actor.global_position + away * flee_distance, arrive_distance, move_timeout)
