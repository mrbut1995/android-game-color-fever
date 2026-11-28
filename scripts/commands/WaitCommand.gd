extends ActorCommand
class_name WaitCommand
## Đứng yên một khoảng thời gian.
## Muốn làm "choáng": WaitCommand.new(2.0, ActorCommand.Priority.CRITICAL, false)

var duration: float

var _elapsed: float = 0.0

func _init(p_duration: float = 1.0, p_priority: int = Priority.NORMAL, p_interruptible: bool = true) -> void:
	duration = p_duration
	priority = p_priority
	interruptible = p_interruptible

func get_id() -> StringName:
	return &"wait"

func is_instant() -> bool:
	return false

func update(_actor: Actor, delta: float) -> Status:
	_elapsed += delta
	if _elapsed >= duration:
		return Status.SUCCESS
	return Status.RUNNING
