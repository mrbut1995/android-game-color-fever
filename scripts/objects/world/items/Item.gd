extends WorldEntity
class_name Item
## Item trong world. Tĩnh/động khác nhau ở scene (static_item / dynamic_item) và Component.
##
## Scene contract
## Exports:  definition
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@export var definition: ItemDefinition

var model: ItemModel

@onready var view: ItemView = %View

func _ready() -> void:
	if definition != null and model == null:
		setup(definition)

func setup(p_definition: ItemDefinition, p_model: ItemModel = null) -> void:
	definition = p_definition
	model = p_model if p_model != null else ItemModel.from_definition(p_definition)
	view.apply(p_definition)
