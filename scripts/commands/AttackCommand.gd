extends ActorCommand
class_name AttackCommand
## Tấn công một actor. Kiểm tra tầm đánh, phe thù địch và cooldown.

var target: Actor

func _init(p_target: Actor = null) -> void:
	target = p_target
	priority = Priority.HIGH

func get_id() -> StringName:
	return &"attack"

func get_cooldown(actor: Actor) -> float:
	if actor.model == null:
		return 0.0
	return actor.model.attack_cooldown

func can_execute(actor: Actor) -> bool:
	if actor.model == null or not is_instance_valid(target):
		return false
	if target.model == null or not target.model.is_alive():
		return false
	if not FactionRules.is_hostile(actor.model.faction, target.model.faction):
		return false
	return actor.global_position.distance_to(target.global_position) <= actor.model.attack_range

func start(actor: Actor) -> void:
	actor.attack(target)
