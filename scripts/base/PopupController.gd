extends BaseController
class_name PopupController
## Quản lý stack popup trong một scene. ui_cancel đóng popup trên cùng.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): popup.closed (runtime-instantiated popups)

var root: Control

var _stack: Array[BasePopup] = []

func setup(p_root: Control) -> void:
	root = p_root
	process_mode = Node.PROCESS_MODE_ALWAYS

func open(scene: PackedScene, popup_id: StringName = &"") -> BasePopup:
	var popup := scene.instantiate() as BasePopup
	popup.popup_id = popup_id
	root.add_child(popup)
	_stack.append(popup)
	popup.closed.connect(_on_popup_closed.bind(popup))  # code-connect: runtime
	EventBus.popup_opened.emit(popup_id)
	return popup

func close_top() -> void:
	if not _stack.is_empty():
		_stack.back().close()

func close_all() -> void:
	for popup in _stack.duplicate():
		popup.close()

func has_open_popup() -> bool:
	return not _stack.is_empty()

func _unhandled_input(event: InputEvent) -> void:
	if has_open_popup() and event.is_action_pressed(InputActions.UI_CANCEL):
		close_top()
		get_viewport().set_input_as_handled()

func _on_popup_closed(popup: BasePopup) -> void:
	_stack.erase(popup)
	EventBus.popup_closed.emit(popup.popup_id)
