extends Resource
class_name WorldModel
## Model của thế giới: registry entity_id -> model (không giữ Node).

var entities: Dictionary = {}
var _counter: int = 0

func generate_id(base: StringName) -> StringName:
	_counter += 1
	return StringName("%s_%d" % [base, _counter])

func register(entity_id: StringName, model: Resource) -> void:
	entities[entity_id] = model

func unregister(entity_id: StringName) -> void:
	entities.erase(entity_id)

func get_model(entity_id: StringName) -> Resource:
	return entities.get(entity_id)

func to_dict() -> Dictionary:
	var result: Dictionary = {}
	for id in entities.keys():
		var m: Object = entities[id]
		if Saveable.is_saveable(m):
			result[String(id)] = m.to_dict()
	return result
