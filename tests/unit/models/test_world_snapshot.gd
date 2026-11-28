extends TestCase

func _actor_with_health(max_health: int) -> Actor:
	var actor: Actor = autofree(Actor.new()) as Actor
	actor.model = ActorModel.new()
	actor.model.max_health = max_health
	actor.model.health = max_health
	return actor

func test_nearest_hostile_skips_dead_actors() -> void:
	var dead: Actor = _actor_with_health(10)
	dead.model.take_damage(999)
	var alive: Actor = _actor_with_health(10)
	var snapshot := WorldSnapshot.new()
	var hostiles: Array[Actor] = [dead, alive]
	snapshot.hostiles = hostiles
	assert_eq(snapshot.get_nearest_hostile(), alive)
	assert_true(snapshot.has_hostile())

func test_empty_snapshot_has_no_targets() -> void:
	var snapshot := WorldSnapshot.new()
	assert_false(snapshot.has_hostile())
	assert_null(snapshot.get_nearest_ally())
	assert_null(snapshot.get_nearest_item())

func test_low_health_threshold_is_inclusive() -> void:
	var snapshot := WorldSnapshot.new()
	snapshot.health_ratio = 0.25
	assert_true(snapshot.is_low_health(0.25))
	assert_false(snapshot.is_low_health(0.2))
