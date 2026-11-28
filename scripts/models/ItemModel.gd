extends Resource
class_name ItemModel
## Model: trạng thái runtime của một item.

var definition_id: StringName = &""
var quantity: int = 1
var durability: float = 1.0

static func from_definition(def: ItemDefinition) -> ItemModel:
	var m := ItemModel.new()
	m.definition_id = def.id
	return m

func to_dict() -> Dictionary:
	return {"definition_id": String(definition_id), "quantity": quantity, "durability": durability}

func from_dict(data: Dictionary) -> void:
	definition_id = StringName(data.get("definition_id", ""))
	quantity = int(data.get("quantity", 1))
	durability = float(data.get("durability", 1.0))
