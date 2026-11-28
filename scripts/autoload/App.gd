extends Node
## Trạng thái toàn app: version, pause, thoát game.

const VERSION: String = "0.1.0"

var is_paused: bool = false

func set_paused(value: bool) -> void:
	is_paused = value
	get_tree().paused = value
	EventBus.game_paused.emit(value)

func quit_game() -> void:
	SaveManager.save_profile()
	get_tree().quit()
