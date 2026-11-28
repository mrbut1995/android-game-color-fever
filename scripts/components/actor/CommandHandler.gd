extends Component
class_name CommandHandler
## Hàng đợi + bộ điều phối lệnh của actor. Brain chỉ việc gọi handle(command).
##
## Quy tắc khi có lệnh mới (N) và lệnh đang chạy (C):
##   1. Actor đã chết, hoặc N đang cooldown, hoặc N.can_execute() = false  -> từ chối.
##   2. Không có C                                                         -> chạy N.
##   3. N.priority > C.priority, hoặc (C.interruptible và N >= C)          -> hủy C, chạy N.
##   4. Ngược lại: N.queueable thì xếp hàng, không thì từ chối ("busy").

signal command_started(command: ActorCommand)
signal command_finished(command: ActorCommand, status: ActorCommand.Status)
signal command_rejected(command: ActorCommand, reason: StringName)

const MAX_QUEUE: int = 4

var actor: Actor
var current: ActorCommand = null

var _queue: Array[ActorCommand] = []
var _cooldowns: Dictionary = {}

func setup(p_actor: Actor) -> void:
	actor = p_actor

func handle(command: ActorCommand) -> bool:
	if not enabled or actor == null or command == null:
		return false
	if actor.model != null and not actor.model.is_alive():
		return _reject(command, &"dead")
	if is_on_cooldown(command.get_id()):
		return _reject(command, &"cooldown")
	if not command.can_execute(actor):
		return _reject(command, &"cannot_execute")
	if current != null:
		var overrides: bool = command.priority > current.priority
		var replaces: bool = current.interruptible and command.priority >= current.priority
		if overrides or replaces:
			cancel_current()
		elif command.queueable and _queue.size() < MAX_QUEUE:
			_queue.append(command)
			return true
		else:
			return _reject(command, &"busy")
	_begin(command)
	return true

func cancel_current() -> void:
	if current == null:
		return
	var cancelled: ActorCommand = current
	current = null
	cancelled.cancel(actor)
	command_finished.emit(cancelled, ActorCommand.Status.CANCELLED)

## Hủy lệnh hiện tại và xóa hàng đợi.
func clear() -> void:
	_queue.clear()
	cancel_current()

func is_busy() -> bool:
	return current != null

func is_on_cooldown(command_id: StringName) -> bool:
	return _cooldowns.has(command_id)

func get_cooldown_remaining(command_id: StringName) -> float:
	return float(_cooldowns.get(command_id, 0.0))

func _physics_process(delta: float) -> void:
	for id in _cooldowns.keys():
		_cooldowns[id] -= delta
		if _cooldowns[id] <= 0.0:
			_cooldowns.erase(id)
	if current == null:
		return
	var status: ActorCommand.Status = current.update(actor, delta)
	if status != ActorCommand.Status.RUNNING:
		var finished: ActorCommand = current
		current = null
		command_finished.emit(finished, status)
		_start_next()

func _begin(command: ActorCommand) -> void:
	command.start(actor)
	var cooldown: float = command.get_cooldown(actor)
	if cooldown > 0.0:
		_cooldowns[command.get_id()] = cooldown
	command_started.emit(command)
	if command.is_instant():
		command_finished.emit(command, ActorCommand.Status.SUCCESS)
	else:
		current = command

func _start_next() -> void:
	while current == null and not _queue.is_empty():
		var next: ActorCommand = _queue.pop_front()
		if is_on_cooldown(next.get_id()) or not next.can_execute(actor):
			command_rejected.emit(next, &"cannot_execute")
			continue
		_begin(next)

func _reject(command: ActorCommand, reason: StringName) -> bool:
	command_rejected.emit(command, reason)
	return false
