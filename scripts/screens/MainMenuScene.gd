extends BaseScene
class_name MainMenuScene
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_play_button_pressed, _on_settings_button_pressed, _on_quit_button_pressed
## Subscribes in code (EventBus/Model): (none)

func _on_play_button_pressed() -> void:
	SceneManager.change_scene(SceneIds.BLOCK_GAME)

func _on_settings_button_pressed() -> void:
	PopupManager.open(PopupIds.SETTINGS)

func _on_quit_button_pressed() -> void:
	App.quit_game()
