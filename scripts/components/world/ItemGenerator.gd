extends Node
class_name ItemGenerator
## Sinh Item từ ItemDefinition. Chọn scene tĩnh/động theo definition.kind.
##
## Scene contract
## Exports:  static_item_scene, dynamic_item_scene
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Scene for items with kind STATIC.
@export var static_item_scene: PackedScene
## Scene for items with kind DYNAMIC.
@export var dynamic_item_scene: PackedScene

var container: Node
var world_model: WorldModel

func _ready() -> void:
	assert(static_item_scene != null, "ItemGenerator: 'static_item_scene' export is not assigned")
	assert(dynamic_item_scene != null, "ItemGenerator: 'dynamic_item_scene' export is not assigned")

func setup(p_container: Node, p_world_model: WorldModel) -> void:
	container = p_container
	world_model = p_world_model

func spawn(definition_id: StringName, at: Vector2) -> Item:
	var definition: ItemDefinition = DataManager.get_item_definition(definition_id)
	if definition == null:
		push_warning("ItemGenerator: không tìm thấy item '%s'" % definition_id)
		return null
	var scene: PackedScene = static_item_scene
	if definition.kind == Enums.ItemKind.DYNAMIC:
		scene = dynamic_item_scene
	var item := scene.instantiate() as Item
	container.add_child(item)
	item.global_position = at
	item.entity_id = world_model.generate_id(definition_id)
	item.setup(definition)
	world_model.register(item.entity_id, item.model)
	EventBus.item_spawned.emit(item)
	return item
