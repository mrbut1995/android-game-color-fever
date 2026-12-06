extends BaseScene
class_name CreditsScene
## Màn Credits: danh sách người/đơn vị đóng góp. Sửa tên thật trực tiếp trong credits.tscn (các Label Role/Name).
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_back_button_pressed
## Subscribes in code (EventBus/Model): (none)

func _on_back_button_pressed() -> void:
	SceneManager.change_scene(SceneIds.MAIN_MENU)
