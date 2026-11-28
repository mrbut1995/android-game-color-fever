extends ActorBrain
class_name PlayerBrain
## Brain của PC: đọc input và phát ActorCommand.
##
## Scene contract
## Exports:  (none)
## Emits:    command_issued (inherited)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

func _physics_process(_delta: float) -> void:
	if not active:
		return
	var dir: Vector2 = Input.get_vector(InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT, InputActions.MOVE_UP, InputActions.MOVE_DOWN)
	if dir != Vector2.ZERO:
		command_issued.emit(MoveCommand.new(dir))

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event.is_action_pressed(InputActions.INTERACT):
		command_issued.emit(InteractCommand.new())
	elif event.is_action_pressed(InputActions.ATTACK):
		_try_attack()

## Đánh kẻ địch gần nhất trong tầm đánh (hỏi WorldQuery).
func _try_attack() -> void:
	var actor := get_entity() as Actor
	if actor == null or actor.model == null:
		return
	var world: WorldQuery = actor.get_world()
	if world == null:
		return
	var target: Actor = world.find_nearest_hostile(actor, actor.model.attack_range)
	if target != null:
		command_issued.emit(AttackCommand.new(target))
