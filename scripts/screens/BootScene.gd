extends Node
class_name BootScene
## Scene khởi động: autoload đã nạp xong config/save, chuyển sang menu.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

func _ready() -> void:
	await get_tree().process_frame
	SceneManager.change_scene(SceneIds.MAIN_MENU)
