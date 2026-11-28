extends Node2D
class_name BaseScene
## Scene cấp cao: có sẵn Canvas/UI/Popup và UIController, PopupController (đặt tên unique trong base_scene.tscn).
## Scene con override _on_scene_ready() thay vì _ready().
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none) - registers its PopupController with PopupManager

@onready var ui_root: Control = %UI
@onready var popup_root: Control = %Popup
@onready var ui_controller: UIController = %UIController
@onready var popup_controller: PopupController = %PopupController

func _ready() -> void:
	ui_controller.setup(ui_root)
	popup_controller.setup(popup_root)
	PopupManager.register_controller(popup_controller)
	_on_scene_ready()

func _exit_tree() -> void:
	PopupManager.unregister_controller(popup_controller)

## Hook cho scene con.
func _on_scene_ready() -> void:
	pass
