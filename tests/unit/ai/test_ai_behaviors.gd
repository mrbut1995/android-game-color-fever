extends GameTestCase

func _context(actor: Actor, snapshot: WorldSnapshot) -> AIContext:
	var context := AIContext.new()
	context.actor = actor
	context.snapshot = snapshot
	context.handler = actor.command_handler
	return context

func _snapshot(actor: Actor, hostiles: Array[Actor] = []) -> WorldSnapshot:
	var snapshot := WorldSnapshot.new()
	snapshot.health_ratio = actor.model.get_health_ratio()
	snapshot.hostiles = hostiles
	return snapshot

func _one(actor: Actor) -> Array[Actor]:
	var list: Array[Actor] = [actor]
	return list

func test_base_behavior_returns_no_command() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY)
	assert_null(AIBehavior.new().evaluate(_context(actor, _snapshot(actor))))

# ---------- Flee
func test_flee_runs_away_from_the_threat_when_hurt() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(30, 0))
	actor.model.health = 5
	var command := FleeBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(hero)))) as MoveToCommand
	assert_not_null(command)
	assert_true(command.target.x < 0.0, "should flee away from the threat at +x")

func test_flee_does_nothing_when_healthy_or_alone() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(30, 0))
	assert_null(FleeBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(hero)))))
	actor.model.health = 5
	assert_null(FleeBehavior.new().evaluate(_context(actor, _snapshot(actor))))

# ---------- Attack
func test_attack_when_hostile_in_range() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(40, 0))
	var command := AttackBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(hero))))
	assert_true(command is AttackCommand)

func test_attack_waits_when_out_of_range_or_on_cooldown() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var far_hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(300, 0))
	assert_null(AttackBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(far_hero)))))
	var near_hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(20, 0))
	actor.command_handler.handle(AttackCommand.new(near_hero))
	assert_true(actor.command_handler.is_on_cooldown(&"attack"))
	assert_null(AttackBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(near_hero)))))

# ---------- Chase
func test_chase_moves_towards_a_far_hostile() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(200, 0))
	var command := ChaseBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(hero)))) as MoveToCommand
	assert_not_null(command)
	assert_eq(command.target, hero.global_position)

func test_chase_stops_when_close_or_hurt() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var close_hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(10, 0))
	assert_null(ChaseBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(close_hero)))))
	var far_hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(200, 0))
	actor.model.health = 5
	assert_null(ChaseBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(far_hero)))))

func test_chase_goes_to_the_remembered_position() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var snapshot := _snapshot(actor)
	snapshot.has_remembered_hostile = true
	snapshot.remembered_hostile_position = Vector2(100, 0)
	var command := ChaseBehavior.new().evaluate(_context(actor, snapshot)) as MoveToCommand
	assert_not_null(command)
	assert_eq(command.target, Vector2(100, 0))

# ---------- Wander
func test_wander_is_idle_when_a_hostile_is_known() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var hero: Actor = spawn_actor(Enums.Faction.PLAYER, Vector2(200, 0))
	assert_null(WanderBehavior.new().evaluate(_context(actor, _snapshot(actor, _one(hero)))))

func test_wander_issues_a_low_priority_move_and_remembers_home() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2(5, 5))
	var behavior := WanderBehavior.new()
	behavior.pause_chance = 0.0
	var context := _context(actor, _snapshot(actor))
	var command := behavior.evaluate(context) as MoveToCommand
	assert_not_null(command)
	assert_eq(command.priority, ActorCommand.Priority.LOW)
	assert_eq(context.blackboard[&"home"], Vector2(5, 5))

func test_wander_can_pause_and_respects_busy_handler() -> void:
	var actor: Actor = spawn_actor(Enums.Faction.ENEMY, Vector2.ZERO)
	var behavior := WanderBehavior.new()
	behavior.pause_chance = 1.0
	assert_true(behavior.evaluate(_context(actor, _snapshot(actor))) is WaitCommand)
	actor.command_handler.handle(WaitCommand.new(5.0))
	assert_null(behavior.evaluate(_context(actor, _snapshot(actor))))
