extends Component
class_name ActorController
## Controller: nối ActorModel với ActorView và quản lý Brain hiện tại.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): ActorModel.health_changed, ActorModel.died, brain.command_issued

var model: ActorModel
var view: ActorView
var command_handler: CommandHandler
var brain: ActorBrain

func setup(p_model: ActorModel, p_view: ActorView, p_handler: CommandHandler) -> void:
	model = p_model
	view = p_view
	command_handler = p_handler
	view.set_display_name(model.display_name)
	view.set_health(model.health, model.max_health)
	model.health_changed.connect(_on_health_changed)  # code-connect: model
	model.died.connect(_on_died)  # code-connect: model

## Đổi "bộ não" lúc runtime (đổi nhân vật, AI tiếp quản khi PC bị stun...).
func set_brain(new_brain: ActorBrain) -> void:
	if brain != null:
		brain.command_issued.disconnect(command_handler.handle)
		brain.deactivate()
		brain.queue_free()
	command_handler.clear()
	brain = new_brain
	if brain == null:
		return
	add_child(brain)
	brain.command_issued.connect(command_handler.handle)  # code-connect: runtime
	brain.activate()

func _on_health_changed(old_value: int, new_value: int) -> void:
	view.set_health(new_value, model.max_health)
	if new_value < old_value:
		view.play_hit()

func _on_died() -> void:
	set_brain(null)
	view.play_death()
	EventBus.actor_died.emit(model)

## Wired in actor.tscn from AnimationController.animation_finished.
func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if animation_name != ActorAnimationController.ANIM_DEATH:
		return
	var entity := get_entity()
	if is_instance_valid(entity):
		entity.queue_free()
