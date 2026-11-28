extends BasePopup
class_name ConfirmPopup
## Hộp thoại Yes/No. Dùng qua PopupManager.confirm().
##
## Scene contract
## Exports:  close_on_click_outside (inherited)
## Emits:    result, closed (inherited)
## Handlers wired in scene: _on_yes_button_pressed, _on_no_button_pressed
## Subscribes in code (EventBus/Model): (none)

signal result(accepted: bool)

var _answered: bool = false

@onready var _title_label: Label = %TitleLabel
@onready var _message_label: Label = %MessageLabel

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
