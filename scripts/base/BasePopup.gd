extends Control
class_name BasePopup
## Popup nền: lớp Dim (mờ nền) + Panel/Content để thêm nội dung.
##
## Scene contract
## Exports:  close_on_click_outside
## Emits:    closed
## Handlers wired in scene: _on_dim_gui_input
## Subscribes in code (EventBus/Model): (none)

signal closed

@export var close_on_click_outside: bool = false

var popup_id: StringName = &""

var _is_closing: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_on_popup_ready()

func close() -> void:
	if _is_closing:
		return
	_is_closing = true
	_on_close()
	closed.emit()
	queue_free()

## Hook: popup con override để khởi tạo.
func _on_popup_ready() -> void:
	pass

## Hook: chạy ngay trước khi phát `closed` (dọn dẹp, lưu dữ liệu, trả kết quả mặc định).
func _on_close() -> void:
	pass

func _on_dim_gui_input(event: InputEvent) -> void:
	if not close_on_click_outside:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close()
