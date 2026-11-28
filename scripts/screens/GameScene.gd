extends BaseScene
class_name GameScene
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _world: WorldView = %World
@onready var _hud: HUD = %HUD

func _on_scene_ready() -> void:
	ui_controller.bind_hud(_hud)
	_world.controller.spawn_demo()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.UI_CANCEL) and not popup_controller.has_open_popup():
		PopupManager.open(PopupIds.PAUSE)
		get_viewport().set_input_as_handled()
