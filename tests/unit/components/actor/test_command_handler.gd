extends TestCase

## Instant command that records how many times it ran.
class SpyCommand extends ActorCommand:
	var cooldown: float = 0.0
	var started: int = 0

	func get_id() -> StringName:
		return &"spy"

	func get_cooldown(_actor: Actor) -> float:
		return cooldown

	func start(_actor: Actor) -> void:
		started += 1

var _handler: CommandHandler
var _actor: Actor
var _rejections: Array[StringName] = []

func before_each() -> void:
	_actor = autofree(Actor.new()) as Actor
	_actor.model = ActorModel.new()
	_handler = autofree(CommandHandler.new()) as CommandHandler
	_handler.setup(_actor)
	_handler.command_rejected.connect(func(_command: ActorCommand, reason: StringName) -> void: _rejections.append(reason))

func test_instant_command_runs_and_does_not_occupy_slot() -> void:
	var command := SpyCommand.new()
	assert_true(_handler.handle(command))
	assert_eq(command.started, 1)
	assert_false(_handler.is_busy())

func test_long_command_occupies_slot_until_finished() -> void:
	assert_true(_handler.handle(WaitCommand.new(0.5)))
	assert_true(_handler.is_busy())
	_handler._physics_process(0.3)
	assert_true(_handler.is_busy())
	_handler._physics_process(0.3)
	assert_false(_handler.is_busy())

func test_higher_priority_interrupts_current() -> void:
	var low := WaitCommand.new(1.0, ActorCommand.Priority.NORMAL)
	var high := WaitCommand.new(1.0, ActorCommand.Priority.HIGH)
	_handler.handle(low)
	assert_true(_handler.handle(high))
	assert_eq(_handler.current, high)

func test_non_interruptible_blocks_equal_priority() -> void:
	_handler.handle(WaitCommand.new(1.0, ActorCommand.Priority.CRITICAL, false))
	assert_false(_handler.handle(WaitCommand.new(1.0, ActorCommand.Priority.CRITICAL)))
	assert_has(_rejections, &"busy")

func test_queueable_command_runs_after_current_finishes() -> void:
	_handler.handle(WaitCommand.new(0.2, ActorCommand.Priority.HIGH))
	var queued := WaitCommand.new(1.0, ActorCommand.Priority.NORMAL)
	queued.queueable = true
	assert_true(_handler.handle(queued))
	assert_ne(_handler.current, queued)
	_handler._physics_process(0.3)
	assert_eq(_handler.current, queued)

func test_cooldown_rejects_then_expires() -> void:
	var first := SpyCommand.new()
	first.cooldown = 1.0
	assert_true(_handler.handle(first))
	assert_false(_handler.handle(SpyCommand.new()))
	assert_has(_rejections, &"cooldown")
	_handler._physics_process(1.1)
	assert_true(_handler.handle(SpyCommand.new()))

func test_dead_actor_rejects_commands() -> void:
	_actor.model.take_damage(9999)
	assert_false(_handler.handle(SpyCommand.new()))
	assert_has(_rejections, &"dead")

func test_clear_cancels_current_command() -> void:
	_handler.handle(WaitCommand.new(5.0))
	_handler.clear()
	assert_false(_handler.is_busy())
