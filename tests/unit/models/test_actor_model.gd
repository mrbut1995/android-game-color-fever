extends TestCase

func _make_model(max_health: int = 50) -> ActorModel:
	var definition := ActorDefinition.new()
	definition.id = &"test_actor"
	definition.max_health = max_health
	definition.faction = Enums.Faction.ENEMY
	return ActorModel.from_definition(definition)

func test_from_definition_starts_at_full_health() -> void:
	var model: ActorModel = _make_model(50)
	assert_eq(model.health, 50)
	assert_eq(model.max_health, 50)
	assert_eq(model.faction, Enums.Faction.ENEMY)
	assert_almost_eq(model.get_health_ratio(), 1.0)

func test_take_damage_reduces_health_and_emits_change() -> void:
	var model: ActorModel = _make_model(50)
	var changes: Array = []
	model.health_changed.connect(func(old_value: int, new_value: int) -> void: changes.append([old_value, new_value]))
	model.take_damage(20)
	assert_eq(model.health, 30)
	assert_eq(changes, [[50, 30]])

func test_lethal_damage_clamps_to_zero_and_emits_died_once() -> void:
	var model: ActorModel = _make_model(50)
	var deaths: Array = []
	model.died.connect(func() -> void: deaths.append(true))
	model.take_damage(999)
	model.take_damage(999)
	assert_eq(model.health, 0)
	assert_false(model.is_alive())
	assert_eq(deaths.size(), 1)

func test_heal_is_clamped_to_max_health() -> void:
	var model: ActorModel = _make_model(50)
	model.take_damage(10)
	model.heal(999)
	assert_eq(model.health, 50)

func test_negative_damage_is_ignored() -> void:
	var model: ActorModel = _make_model(50)
	model.take_damage(-10)
	assert_eq(model.health, 50)
