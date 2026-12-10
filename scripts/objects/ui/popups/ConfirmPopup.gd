extends BasePopup
class_name ConfirmPopup
## Hộp thoại Yes/No. Dùng qua PopupManager.confirm().
##
## Scene contract
## Exports:  close_on_click_outside (inherited)
## Emits:    result, closed (inherited)
## Handlers wired in scene: _on_yes_button_pressed, _on_no_button_pressed, _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal result(accepted: bool)

var _answered: bool = false
var _shown: bool = false
var _hiding: bool = false
var _hide_done: bool = false

@onready var _title_label: Label = %TitleLabel
@onready var _message_label: Label = %MessageLabel
@onready var _anim: ConfirmPopupAnimationController = %AnimationController

func _on_popup_ready() -> void:
	_anim.play_show()

## Tắt có animation: bỏ qua khi chưa hiện xong hoặc đang tắt; xong animation thì đóng thật.
func close() -> void:
	if _hide_done:
		super.close()
		return
	if not _shown or _hiding:
		return
	_hiding = true
	_anim.play_hide()

func setup(title: String, message: String) -> void:
	_title_label.text = title
	_message_label.text = message

## Đóng bằng ui_cancel / click ngoài = trả lời "không".
func _on_close() -> void:
	if not _answered:
		result.emit(false)

func _on_yes_button_pressed() -> void:
	_answer(true)

func _on_no_button_pressed() -> void:
	_answer(false)

func _answer(accepted: bool) -> void:
	_answered = true
	result.emit(accepted)
	close()

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_show(animation_name):
		_shown = true
	elif _anim.is_hide(animation_name):
		_hide_done = true
		close()
