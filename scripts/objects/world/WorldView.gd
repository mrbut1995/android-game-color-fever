extends Node2D
class_name WorldView
## View gốc của world: giữ tham chiếu tới camera, container entity, spawner và WorldQuery.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var camera: Camera2D = %Camera
@onready var entities_root: Node2D = %Entities
@onready var controller: WorldController = %Controller
@onready var world_query: WorldQuery = %WorldQuery
@onready var actor_generator: ActorGenerator = %ActorGenerator
@onready var item_generator: ItemGenerator = %ItemGenerator

func _ready() -> void:
	controller.setup(WorldModel.new(), self)
