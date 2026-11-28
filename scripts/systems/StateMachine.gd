extends RefCounted
class_name StateMachine
## Máy trạng thái thuần (không cần Node): bảng các chuyển trạng thái được phép. Dùng cho khách hàng, kẻ địch, luồng UI, quy trình...
##
## Dùng: var machine := StateMachine.new(&"waiting", {&"waiting": [&"seated"], &"seated": [&"served"], &"served": []})
## Trạng thái không có đường ra (mảng rỗng) là trạng thái cuối.

signal state_changed(old_state: StringName, new_state: StringName)

var state: StringName

var _allowed: Dictionary

func _init(initial: StringName, transitions: Dictionary) -> void:
	assert(transitions.has(initial), "StateMachine: initial state '%s' is not in the transition table" % initial)
	state = initial
	_allowed = transitions

func can_transition(to: StringName) -> bool:
	return to in _allowed.get(state, [])

## Chuyển trạng thái nếu được phép. Trả về true nếu đã chuyển.
func transition(to: StringName) -> bool:
	if not can_transition(to):
		return false
	var old: StringName = state
	state = to
	state_changed.emit(old, to)
	return true

func is_terminal() -> bool:
	return _allowed.get(state, []).is_empty()

func available() -> Array:
	return _allowed.get(state, []).duplicate()
