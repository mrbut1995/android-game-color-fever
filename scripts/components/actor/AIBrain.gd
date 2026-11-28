extends ActorBrain
class_name AIBrain
## AI dựa trên behavior: mỗi think_interval đọc snapshot từ Perception, duyệt behavior theo priority.
## Để trống `behaviors` thì dùng bộ mặc định: Flee > Attack > Chase > Wander.
##
## Scene contract
## Exports:  think_interval, behaviors
## Emits:    command_issued (inherited)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@export var think_interval: float = 0.25
@export var behaviors: Array[AIBehavior] = []

var blackboard: Dictionary = {}

var _actor: Actor
var _timer: float = 0.0
var _sorted: Array[AIBehavior] = []

func activate() -> void:
	super.activate()
	_actor = get_entity() as Actor
	_build_behaviors()
	_timer = randf() * think_interval

func _build_behaviors() -> void:
	var list: Array[AIBehavior] = behaviors.duplicate()
	if list.is_empty():
		list = [FleeBehavior.new(), AttackBehavior.new(), ChaseBehavior.new(), WanderBehavior.new()]
	list.sort_custom(func(a: AIBehavior, b: AIBehavior) -> bool: return a.priority > b.priority)
	_sorted = list

func _physics_process(delta: float) -> void:
	if not active or _actor == null or _actor.model == null:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = think_interval
	var context := AIContext.new()
	context.actor = _actor
	context.snapshot = _actor.perception.snapshot
	context.handler = _actor.command_handler
	context.blackboard = blackboard
	context.delta = think_interval
	for behavior in _sorted:
		var command: ActorCommand = behavior.evaluate(context)
		if command != null:
			command_issued.emit(command)
			return
