extends AIBehavior
class_name WanderBehavior
## Không có chuyện gì thì đi lang thang quanh điểm xuất phát.

## Max distance from the home position (pixels).
@export_range(10.0, 1000.0, 10.0, "suffix:px") var wander_radius: float = 150.0
## Min distance of a wander step (pixels).
@export_range(1.0, 500.0, 1.0, "suffix:px") var min_wander_distance: float = 30.0
## Chance (0..1) to stand still instead of walking.
@export_range(0.0, 1.0, 0.05) var pause_chance: float = 0.4
## Seconds spent standing still.
@export_range(0.1, 10.0, 0.1, "suffix:s") var pause_time: float = 1.0
## Arrival distance of a wander step (pixels).
@export_range(1.0, 100.0, 1.0, "suffix:px") var arrive_distance: float = 6.0
## Give up a wander step after this many seconds.
@export_range(0.5, 20.0, 0.5, "suffix:s") var move_timeout: float = 4.0

func _init() -> void:
	priority = 0

func evaluate(context: AIContext) -> ActorCommand:
	if context.snapshot.has_hostile() or context.snapshot.has_remembered_hostile:
		return null
	if context.handler.is_busy():
		return null
	if not context.blackboard.has(&"home"):
		context.blackboard[&"home"] = context.actor.global_position
	if randf() < pause_chance:
		return WaitCommand.new(pause_time, ActorCommand.Priority.LOW)
	var home: Vector2 = context.blackboard[&"home"]
	var destination: Vector2 = home + Vector2.from_angle(randf() * TAU) * randf_range(min_wander_distance, wander_radius)
	var command := MoveToCommand.new(destination, arrive_distance, move_timeout)
	command.priority = ActorCommand.Priority.LOW
	return command
