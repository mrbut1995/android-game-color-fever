extends TestCase

func _make_definition() -> ItemDefinition:
	var definition := ItemDefinition.new()
	definition.id = &"potion"
	definition.kind = Enums.ItemKind.DYNAMIC
	definition.max_stack = 10
	return definition

func test_from_definition_copies_the_id() -> void:
	var model := ItemModel.from_definition(_make_definition())
	assert_eq(model.definition_id, &"potion")
	assert_eq(model.quantity, 1)

func test_dictionary_round_trip_keeps_state() -> void:
	var model := ItemModel.from_definition(_make_definition())
	model.quantity = 4
	model.durability = 0.5
	var copy := ItemModel.new()
	copy.from_dict(model.to_dict())
	assert_eq(copy.definition_id, &"potion")
	assert_eq(copy.quantity, 4)
	assert_almost_eq(copy.durability, 0.5)
