extends BaseController
class_name WorldController
## Controller của World: spawn entity, đăng ký vào WorldModel, xử lý tương tác.

## Tầm tương tác tối đa của actor (pixel).
@export_range(8.0, 256.0, 1.0, "suffix:px") var interact_range: float = 64.0

var model: WorldModel
var view: WorldView

func setup(p_model: WorldModel, p_view: WorldView) -> void:
	model = p_model
	view = p_view
	view.world_query.setup(view.entities_root)
	view.actor_generator.setup(view.entities_root, model, view.world_query)
	view.item_generator.setup(view.entities_root, model)
	EventBus.interact_requested.connect(_on_interact_requested)

func teardown() -> void:
	if EventBus.interact_requested.is_connected(_on_interact_requested):
		EventBus.interact_requested.disconnect(_on_interact_requested)

func _exit_tree() -> void:
	teardown()

## Spawn dữ liệu mẫu để thử template.
func spawn_demo() -> void:
	view.actor_generator.spawn(&"hero", Vector2(200, 300))
	view.actor_generator.spawn(&"goblin", Vector2(700, 300))
	view.item_generator.spawn(&"chest", Vector2(450, 200))
	view.item_generator.spawn(&"potion", Vector2(450, 420))

func _on_interact_requested(by: WorldEntity) -> void:
	var target: Interactable = view.world_query.find_nearest_interactable(by, interact_range)
	if target != null:
		target.interact(by)
