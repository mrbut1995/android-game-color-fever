extends Node
class_name ActorGenerator
## Sinh Actor từ ActorDefinition (tra theo id trong DataManager).
##
## Scene contract
## Exports:  actor_scene
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Scene instantiated for every actor.
@export var actor_scene: PackedScene

var container: Node
var world_model: WorldModel
var world_query: WorldQuery

func _ready() -> void:
	assert(actor_scene != null, "ActorGenerator: 'actor_scene' export is not assigned")

func setup(p_container: Node, p_world_model: WorldModel, p_world_query: WorldQuery) -> void:
	container = p_container
	world_model = p_world_model
	world_query = p_world_query

func spawn(definition_id: StringName, at: Vector2) -> Actor:
	var definition: ActorDefinition = DataManager.get_actor_definition(definition_id)
	if definition == null:
		push_warning("ActorGenerator: không tìm thấy actor '%s'" % definition_id)
		return null
	var actor := actor_scene.instantiate() as Actor
	actor.world = world_query
	container.add_child(actor)
	actor.global_position = at
	actor.entity_id = world_model.generate_id(definition_id)
	actor.setup(definition)
	world_model.register(actor.entity_id, actor.model)
	EventBus.actor_spawned.emit(actor)
	return actor
