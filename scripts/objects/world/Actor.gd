extends WorldEntity
class_name Actor
## Actor (PC hoặc NPC). PC/NPC chỉ khác Brain được gắn vào, xem ActorDefinition.default_brain.
##
## Scene contract
## Exports:  definition
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@export var definition: ActorDefinition

var model: ActorModel
## Truy vấn thế giới (được generator inject; nếu thiếu sẽ tự tìm qua group).
var world: WorldQuery

@onready var view: ActorView = %View
@onready var controller: ActorController = %Controller
@onready var command_handler: CommandHandler = %CommandHandler
@onready var perception: Perception = %Perception

func _ready() -> void:
	# Dành cho actor đặt sẵn trong editor. Spawner sẽ gọi setup() sau add_child.
	if definition != null and model == null:
		setup(definition)

func setup(p_definition: ActorDefinition) -> void:
	definition = p_definition
	model = ActorModel.from_definition(p_definition)
	command_handler.setup(self)
	if p_definition.sprite_frames != null:
		view.set_sprite_frames(p_definition.sprite_frames)
	controller.setup(model, view, command_handler)
	if p_definition.default_brain != null:
		controller.set_brain(p_definition.default_brain.instantiate() as ActorBrain)

func get_world() -> WorldQuery:
	if world == null and is_inside_tree():
		world = get_tree().get_first_node_in_group(Groups.WORLD_QUERY) as WorldQuery
	return world

# ---------- hành động (chỉ gọi từ Command) ----------

func move(direction: Vector2) -> void:
	if model == null:
		return
	position += direction.normalized() * model.move_speed * get_physics_process_delta_time()
	view.face(direction)

func interact() -> void:
	EventBus.interact_requested.emit(self)

func attack(target: Actor) -> void:
	if model == null or not is_instance_valid(target):
		return
	view.play_attack()
	target.take_damage(model.attack_damage, self)
	EventBus.actor_attacked.emit(self, target, model.attack_damage)

func take_damage(amount: int, _source: Actor = null) -> void:
	if model != null:
		model.take_damage(amount)

func is_player() -> bool:
	return model != null and model.faction == Enums.Faction.PLAYER
