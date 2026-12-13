extends TestCase

var _events: Array[String] = []
var _ghost_events: Array[String] = []
var _moves: Array[Vector2] = []

func _make(occupied: Array[bool]) -> GestureTracker:
	_events = []
	_ghost_events = []
	_moves = []
	var tracker: GestureTracker = GestureTracker.new()
	var slots: Array[Rect2] = [
		Rect2(50, 0, 232, 44),
		Rect2(288, 50, 44, 232),
		Rect2(50, 288, 232, 44),
		Rect2(0, 50, 44, 232),
	]
	tracker.setup(GameConfig.new(), Rect2(50, 50, 232, 232), slots)
	tracker.set_occupied(occupied)
	tracker.park_requested.connect(_on_park)
	tracker.select_toggled.connect(_on_select)
	tracker.rotated.connect(_on_rotate)
	tracker.aim_started.connect(_on_aim)
	tracker.fire_requested.connect(_on_fire)
	tracker.aim_cancelled.connect(_on_cancel)
	tracker.ghost_changed.connect(_on_ghost)
	tracker.aim_moved.connect(_on_moved)
	return tracker

func _on_park(side: int) -> void:
	_events.append("park:%d" % side)

func _on_select(side: int) -> void:
	_events.append("sel:%d" % side)

func _on_rotate(side: int, steps: int) -> void:
	_events.append("rot:%d:%d" % [side, steps])

func _on_aim(side: int) -> void:
	_events.append("aim:%d" % side)

func _on_fire(side: int) -> void:
	_events.append("fire:%d" % side)

func _on_cancel(side: int) -> void:
	_events.append("cancel:%d" % side)

func _on_ghost(side: int, is_visible: bool) -> void:
	_ghost_events.append("ghost:%d:%s" % [side, is_visible])

func _on_moved(_side: int, offset: Vector2) -> void:
	_moves.append(offset)

func test_tap_empty_slot_parks() -> void:
	var tracker: GestureTracker = _make([false, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.release(Vector2(100, 20), 80)
	assert_eq(_events, ["park:0"] as Array[String])

func test_tap_occupied_slot_toggles_select() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.release(Vector2(103, 22), 120)
	assert_eq(_events, ["sel:0"] as Array[String])

func test_slow_press_on_occupied_slot_is_not_a_tap() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.release(Vector2(100, 20), 600)
	assert_true(_events.is_empty())

func test_drag_along_bar_rotates_and_never_fires() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(146, 22))
	tracker.drag(Vector2(192, 80))
	tracker.release(Vector2(192, 120), 400)
	assert_eq(_events, ["rot:0:1", "rot:0:1"] as Array[String])

func test_drag_backwards_rotates_negative() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(200, 20), 0)
	tracker.drag(Vector2(154, 20))
	tracker.release(Vector2(154, 20), 300)
	assert_eq(_events, ["rot:0:-1"] as Array[String])

func test_drag_inward_and_release_fires() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(100, 50))
	tracker.release(Vector2(100, 50), 300)
	assert_eq(_events, ["aim:0", "fire:0"] as Array[String])

func test_drag_back_to_slot_cancels() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(100, 50))
	tracker.drag(Vector2(100, 30))
	tracker.release(Vector2(100, 30), 300)
	assert_eq(_events, ["aim:0", "cancel:0"] as Array[String])

func test_right_slot_aims_by_dragging_left() -> void:
	var tracker: GestureTracker = _make([false, true, false, false])
	tracker.press(Vector2(310, 150), 0)
	tracker.drag(Vector2(270, 152))
	tracker.release(Vector2(270, 152), 300)
	assert_eq(_events, ["aim:1", "fire:1"] as Array[String])

func test_quick_fire_in_board_drag_down_fires_top() -> void:
	var tracker: GestureTracker = _make([true, true, true, true])
	tracker.press(Vector2(166, 166), 0)
	tracker.drag(Vector2(166, 230))
	tracker.release(Vector2(166, 230), 300)
	assert_eq(_events, ["aim:0", "fire:0"] as Array[String])

func test_quick_fire_drag_right_fires_left_slot() -> void:
	var tracker: GestureTracker = _make([true, true, true, true])
	tracker.press(Vector2(166, 166), 0)
	tracker.drag(Vector2(230, 166))
	tracker.release(Vector2(230, 166), 300)
	assert_eq(_events, ["aim:3", "fire:3"] as Array[String])

func test_quick_fire_short_release_cancels() -> void:
	var tracker: GestureTracker = _make([true, true, true, true])
	tracker.press(Vector2(166, 166), 0)
	tracker.drag(Vector2(166, 230))
	tracker.drag(Vector2(166, 180))
	tracker.release(Vector2(166, 180), 300)
	assert_eq(_events, ["aim:0", "cancel:0"] as Array[String])

func test_quick_fire_ignores_empty_slot() -> void:
	var tracker: GestureTracker = _make([false, true, true, true])
	tracker.press(Vector2(166, 166), 0)
	tracker.drag(Vector2(166, 230))
	tracker.release(Vector2(166, 230), 300)
	assert_true(_events.is_empty())

func test_cancel_during_aim_emits_cancel() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(100, 50))
	tracker.cancel()
	assert_eq(_events, ["aim:0", "cancel:0"] as Array[String])

func test_ghost_stays_hidden_until_fire_threshold() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(100, 40))
	assert_true(_ghost_events.is_empty())
	tracker.drag(Vector2(100, 50))
	assert_eq(_ghost_events, ["ghost:0:true"] as Array[String])

func test_ghost_hides_after_dragging_back_past_hysteresis() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(100, 50))
	tracker.drag(Vector2(100, 38))
	assert_eq(_ghost_events, ["ghost:0:true"] as Array[String])
	tracker.drag(Vector2(100, 30))
	assert_eq(_ghost_events, ["ghost:0:true", "ghost:0:false"] as Array[String])

func test_release_before_ghost_cancels_instead_of_firing() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(100, 40))
	tracker.release(Vector2(100, 40), 300)
	assert_eq(_events, ["aim:0", "cancel:0"] as Array[String])
	assert_true(_ghost_events.is_empty())

func test_fire_hides_ghost_after_release() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(100, 50))
	tracker.release(Vector2(100, 50), 300)
	assert_eq(_ghost_events, ["ghost:0:true", "ghost:0:false"] as Array[String])

func test_cancel_hides_ghost() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(100, 50))
	tracker.cancel()
	assert_eq(_ghost_events, ["ghost:0:true", "ghost:0:false"] as Array[String])

func test_aim_moved_reports_offset_from_press() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(103, 40))
	tracker.drag(Vector2(102, 50))
	assert_eq(_moves, [Vector2(3, 20), Vector2(2, 30)] as Array[Vector2])

func test_quick_fire_shows_ghost_once_past_distance() -> void:
	var tracker: GestureTracker = _make([true, true, true, true])
	tracker.press(Vector2(166, 166), 0)
	tracker.drag(Vector2(166, 190))
	assert_true(_ghost_events.is_empty())
	tracker.drag(Vector2(166, 230))
	assert_eq(_ghost_events, ["ghost:0:true"] as Array[String])
	assert_true(_moves.is_empty())

func test_big_jump_in_one_event_rotates_only_one_step() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(200, 20))
	assert_eq(_events, ["rot:0:1"] as Array[String])

func test_jitter_around_threshold_does_not_double_rotate() -> void:
	var tracker: GestureTracker = _make([true, false, false, false])
	tracker.press(Vector2(100, 20), 0)
	tracker.drag(Vector2(140, 20))
	tracker.drag(Vector2(137, 20))
	tracker.drag(Vector2(141, 20))
	assert_eq(_events, ["rot:0:1"] as Array[String])
