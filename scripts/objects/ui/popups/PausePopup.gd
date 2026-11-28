extends BasePopup
class_name PausePopup
## Scene contract
## Exports:  close_on_click_outside (inherited)
## Emits:    closed (inherited)
## Handlers wired in scene: _on_resume_button_pressed, _on_settings_button_pressed, _on_menu_button_pressed
## Subscribes in code (EventBus/Model): (none)

func _on_popup_ready() -> void:
	App.set_paused(true)

func _on_close() -> void:
	App.set_paused(false)

func _on_resume_button_pressed() -> void:
	close()

func _on_settings_button_pressed() -> void:
	PopupManager.open(PopupIds.SETTINGS)

func _on_menu_button_pressed() -> void:
	SceneManager.change_scene(SceneIds.MAIN_MENU)
