extends Resource
class_name ActorModel
## Model: dữ liệu + luật của actor. KHÔNG biết Node/UI.

signal health_changed(old_value: int, new_value: int)
signal died

var definition_id: StringName = &""
var display_name: String = ""
var faction: Enums.Faction = Enums.Faction.NEUTRAL
var move_speed: float = 150.0
var max_health: int = 100
var sight_range: float = 250.0
var attack_range: float = 40.0
var attack_damage: int = 10
var attack_cooldown: float = 0.8
var interact_cooldown: float = 0.3

var health: int = 100:
	set(value):
		var clamped: int = clampi(value, 0, max_health)
		if clamped == health:
			return
		var old: int = health
		health = clamped
		health_changed.emit(old, health)
		if health == 0:
			died.emit()

static func from_definition(def: ActorDefinition) -> ActorModel:
	var m := ActorModel.new()
	m.definition_id = def.id
	m.display_name = def.display_name
	m.faction = def.faction
	m.move_speed = def.move_speed
	m.max_health = def.max_health
	m.sight_range = def.sight_range
	m.attack_range = def.attack_range
	m.attack_damage = def.attack_damage
	m.attack_cooldown = def.attack_cooldown
	m.interact_cooldown = def.interact_cooldown
	m.health = def.max_health
	return m

func take_damage(amount: int) -> void:
	health -= maxi(amount, 0)

func heal(amount: int) -> void:
	health += maxi(amount, 0)

func is_alive() -> bool:
	return health > 0

func get_health_ratio() -> float:
	return float(health) / float(maxi(max_health, 1))

func to_dict() -> Dictionary:
	return {"definition_id": String(definition_id), "health": health}

func from_dict(data: Dictionary) -> void:
	health = int(data.get("health", health))
