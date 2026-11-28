extends Node
## Nạp toàn bộ Definition (.tres) trong data/ và cho tra cứu theo id.

const ACTOR_DIR: String = "res://data/actors"
const ITEM_DIR: String = "res://data/items"

var _actors: Dictionary = {}
var _items: Dictionary = {}

func _ready() -> void:
	_actors = _load_definitions(ACTOR_DIR)
	_items = _load_definitions(ITEM_DIR)

func get_actor_definition(id: StringName) -> ActorDefinition:
	return _actors.get(id)

func get_item_definition(id: StringName) -> ItemDefinition:
	return _items.get(id)

func _load_definitions(dir_path: String) -> Dictionary:
	var result: Dictionary = {}
	for file_name in DirAccess.get_files_at(dir_path):
		# Bản export đổi .tres thành .tres.remap
		var clean: String = file_name.trim_suffix(".remap")
		if not clean.ends_with(".tres"):
			continue
		var res: Resource = load(dir_path.path_join(clean))
		if res != null and res.get("id") != null:
			result[StringName(res.get("id"))] = res
	return result
