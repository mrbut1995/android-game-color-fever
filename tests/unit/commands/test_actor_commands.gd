extends GameTestCase

var _interact_events: Array[WorldEntity] = []
var _interact_callable: Callable

func before_each() -> void:
	_interact_events.clear()
	_interact_callable = _on_interact_requested
	EventBus.interact_requested.connect(_interact_callable)

func after_each() -> void:
	if EventBus.interact_requested.is_connected(_interact_callable):
		EventBus.interact_requested.disconnect(_interact_callable)

func _on_interact_requested(by: WorldEntity) -> void:
	_interact_events.append(by)

# ---------- MoveCommand
func test_move_command_keeps_direction_and_is_instant() -> void:
	var command := MoveCommand.new(Vector2.RIGHT)
	assert_eq(command.direction, Vector2.RIGHT)
	assert_eq(command.get_id(), &"move")
	assert_true(command.is_instant())

# ---------- MoveToCommand
func test_move_to_succeeds_immediately_when_inside_stop_distance() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	var command := MoveToCommand.new(Vector2(3, 0), 4.0, 6.0)
	assert_eq(command.update(actor, 0.1), ActorCommand.Status.SUCCESS)

func test_move_to_snaps_to_target_when_one_step_away() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	var command := MoveToCommand.new(Vector2(10, 0), 1.0, 6.0)
	assert_eq(command.update(actor, 1.0), ActorCommand.Status.SUCCESS)
	assert_eq(actor.global_position, Vector2(10, 0))

func test_move_to_keeps_running_while_far() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	var command := MoveToCommand.new(Vector2(1000, 0), 4.0, 6.0)
	assert_eq(command.update(actor, 0.001), ActorCommand.Status.RUNNING)
	assert_false(command.is_instant())

func test_move_to_fails_after_timeout() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	var command := MoveToCommand.new(Vector2(1000, 0), 4.0, 2.0)
	assert_eq(command.update(actor, 3.0), ActorCommand.Status.FAILED)

func test_move_to_cannot_execute_without_model() -> void:
	var bare: Actor = autofree(Actor.new()) as Actor
	assert_false(MoveToCommand.new(Vector2.ONE).can_execute(bare))

# ---------- AttackCommand
func test_attack_requires_hostile_target_in_range() -> void:
	var attacker: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	var near_enemy: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2(40, 0))
	var far_enemy: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2(500, 0))
	var ally: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(10, 0))
	assert_true(AttackCommand.new(near_enemy).can_execute(attacker))
	assert_false(AttackCommand.new(far_enemy).can_execute(attacker))
	assert_false(AttackCommand.new(ally).can_execute(attacker))
	assert_false(AttackCommand.new(null).can_execute(attacker))

func test_attack_rejects_dead_target() -> void:
	var attacker: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	var enemy: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2(10, 0))
	enemy.model.take_damage(9999)
	assert_false(AttackCommand.new(enemy).can_execute(attacker))

func test_attack_start_damages_target_and_exposes_cooldown() -> void:
	var attacker: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	var enemy: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2(10, 0), 100)
	var command := AttackCommand.new(enemy)
	command.start(attacker)
	assert_eq(enemy.model.health, 90)
	assert_almost_eq(command.get_cooldown(attacker), 1.0)
	assert_eq(command.priority, ActorCommand.Priority.HIGH)

# ---------- InteractCommand
func test_interact_requests_interaction_and_uses_actor_cooldown() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	var command := InteractCommand.new()
	command.start(actor)
	assert_eq(_interact_events.size(), 1)
	assert_eq(_interact_events[0], actor)
	assert_almost_eq(command.get_cooldown(actor), 0.5)

# ---------- StopCommand
func test_stop_clears_the_running_command() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2.ZERO)
	actor.command_handler.handle(WaitCommand.new(5.0))
	assert_true(actor.command_handler.is_busy())
	actor.command_handler.handle(StopCommand.new())
	assert_false(actor.command_handler.is_busy())
