extends Node
## API toàn cục để mở popup. Scene hiện tại đăng ký PopupController của nó.

const POPUPS: Dictionary = {
	PopupIds.PAUSE: "res://scenes/objects/ui/popups/pause_popup.tscn",
	PopupIds.SETTINGS: "res://scenes/objects/ui/popups/settings_popup.tscn",
	PopupIds.LANGUAGE: "res://scenes/objects/ui/popups/language_popup.tscn",
	PopupIds.CONFIRM: "res://scenes/objects/ui/popups/confirm_popup.tscn",
	PopupIds.REVIVE: "res://scenes/objects/ui/popups/revive_popup.tscn",
	PopupIds.GAME_OVER: "res://scenes/objects/ui/popups/game_over_popup.tscn",
}

var _controller: PopupController

func register_controller(controller: PopupController) -> void:
	_controller = controller

func unregister_controller(controller: PopupController) -> void:
	if _controller == controller:
		_controller = null

func open(id: StringName) -> BasePopup:
	if _controller == null:
		push_warning("PopupManager: chưa có PopupController (scene không kế thừa BaseScene?)")
		return null
	if not POPUPS.has(id):
		push_error("PopupManager: popup không tồn tại: %s" % id)
		return null
	return _controller.open(load(POPUPS[id]) as PackedScene, id)

func close_top() -> void:
	if _controller != null:
		_controller.close_top()

## Hộp thoại Yes/No. Dùng: var ok: bool = await PopupManager.confirm("Tiêu đề", "Nội dung")
func confirm(title: String, message: String) -> bool:
	var popup := open(PopupIds.CONFIRM) as ConfirmPopup
	if popup == null:
		return false
	popup.setup(title, message)
	var accepted: bool = await popup.result
	return accepted

## Popup Revive. Trả về true nếu người chơi chọn Revive.
func show_revive(summary: RunSummary) -> bool:
	var popup := open(PopupIds.REVIVE) as RevivePopup
	if popup == null:
		return false
	popup.setup(summary)
	var revived: bool = await popup.result
	return revived

## Popup Game Over. Trả về GameOverPopup.ACTION_PLAY_AGAIN hoặc ACTION_HOME.
func show_game_over(summary: RunSummary) -> StringName:
	var popup := open(PopupIds.GAME_OVER) as GameOverPopup
	if popup == null:
		return GameOverPopup.ACTION_HOME
	popup.setup(summary)
	var action: StringName = await popup.chosen
	return action

## Popup Pause. Trả về PausePopup.ACTION_RESUME hoặc ACTION_RESTART.
func show_pause() -> StringName:
	var popup := open(PopupIds.PAUSE) as PausePopup
	if popup == null:
		return PausePopup.ACTION_RESUME
	var action: StringName = await popup.chosen
	return action
