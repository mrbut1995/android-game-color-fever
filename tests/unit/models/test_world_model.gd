extends TestCase

func test_generate_id_is_unique_and_prefixed() -> void:
	var world := WorldModel.new()
	var first: StringName = world.generate_id(&"goblin")
	var second: StringName = world.generate_id(&"goblin")
	assert_ne(first, second)
	assert_true(String(first).begins_with("goblin_"))

func test_register_lookup_and_unregister() -> void:
	var world := WorldModel.new()
	var model := ActorModel.new()
	world.register(&"a_1", model)
	assert_eq(world.get_model(&"a_1"), model)
	world.unregister(&"a_1")
	assert_null(world.get_model(&"a_1"))

func test_to_dict_includes_saveable_models_only() -> void:
	var world := WorldModel.new()
	world.register(&"a_1", ActorModel.new())
	world.register(&"plain", Resource.new())
	var data: Dictionary = world.to_dict()
	assert_true(data.has("a_1"))
	assert_false(data.has("plain"))
