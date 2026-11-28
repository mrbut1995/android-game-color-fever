extends ActorCommand
class_name MoveToCommand
## Đi tới một vị trí (đường thẳng). Kết thúc khi tới nơi (SUCCESS) hoặc quá timeout (FAILED).

var target: Vector2
var stop_distance: float
var timeout: float

var _elapsed: float = 0.0

func _init(p_target: Vector2 = Vector2.ZERO, p_stop_distance: float = 4.0, p_timeout: float = 6.0) -> void:
	target = p_target
	stop_distance = p_stop_distance
	timeout = p_timeout

func get_id() -> StringName:
	return &"move_to"

func is_instant() -> bool:
	return false

func can_execute(actor: Actor) -> bool:
	return actor.model != null

func update(actor: Actor, delta: float) -> Status:
	_elapsed += delta
	if _elapsed > timeout:
		return Status.FAILED
	var to_target: Vector2 = target - actor.global_position
	var distance: float = to_target.length()
	if distance <= stop_distance:
		return Status.SUCCESS
	if distance <= actor.model.move_speed * delta:
		actor.global_position = target
		return Status.SUCCESS
	actor.move(to_target)
	return Status.RUNNING
