extends TestCase

func _make() -> StateMachine:
	return StateMachine.new(&"waiting", {&"waiting": [&"seated", &"left"], &"seated": [&"served"], &"served": [], &"left": []})

func test_allowed_transition_changes_state_and_emits() -> void:
	var machine := _make()
	var events: Array = []
	machine.state_changed.connect(func(old_state: StringName, new_state: StringName) -> void: events.append([old_state, new_state]))
	assert_true(machine.transition(&"seated"))
	assert_eq(machine.state, &"seated")
	assert_eq(events, [[&"waiting", &"seated"]])

func test_forbidden_transition_is_rejected_without_change() -> void:
	var machine := _make()
	assert_false(machine.transition(&"served"))
	assert_eq(machine.state, &"waiting")

func test_terminal_state_has_no_exits() -> void:
	var machine := _make()
	machine.transition(&"left")
	assert_true(machine.is_terminal())
	assert_false(machine.transition(&"seated"))

func test_available_lists_the_current_exits() -> void:
	var machine := _make()
	assert_eq(machine.available(), [&"seated", &"left"])
