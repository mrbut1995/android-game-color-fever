extends TestCase
## Animation đếm ngược và điểm: TimeSegment (drain/warn/màu cảnh báo), ScoreDigit (pop).

func _spawn(path: String) -> Node:
	var node: Node = instantiate_scene(path)
	add_to_tree(node)
	await await_frames(1)
	return node

func test_segment_colors_follow_filled_and_urgent() -> void:
	var segment: TimeSegment = await _spawn("res://scenes/objects/ui/time_segment.tscn") as TimeSegment
	var fill: Control = segment.get_node("%Fill") as Control
	segment.set_filled(true)
	assert_eq(fill.modulate, segment.fill_color)
	segment.set_filled(true, true)
	assert_eq(fill.modulate, segment.urgent_color)
	segment.set_filled(false)
	assert_eq(fill.modulate, segment.empty_color)
	segment.free()

func test_segment_drain_plays_once_when_it_empties() -> void:
	var segment: TimeSegment = await _spawn("res://scenes/objects/ui/time_segment.tscn") as TimeSegment
	var player: AnimationPlayer = segment.get_node("%AnimationPlayer") as AnimationPlayer
	segment.set_filled(false)
	assert_eq(player.current_animation, "drain")
	segment.set_filled(false)
	assert_eq(player.current_animation, "drain")
	segment.free()

func test_segment_warn_starts_and_stops_with_pulse() -> void:
	var segment: TimeSegment = await _spawn("res://scenes/objects/ui/time_segment.tscn") as TimeSegment
	var player: AnimationPlayer = segment.get_node("%AnimationPlayer") as AnimationPlayer
	segment.set_filled(true, true, true)
	assert_eq(player.current_animation, "warn")
	segment.set_filled(true, false, false)
	assert_eq(player.current_animation, "RESET")
	segment.free()

func test_digit_pops_only_when_the_value_changes() -> void:
	var digit: ScoreDigit = await _spawn("res://scenes/objects/ui/score_digit.tscn") as ScoreDigit
	var player: AnimationPlayer = digit.get_node("%AnimationPlayer") as AnimationPlayer
	digit.set_digit(3)
	assert_eq(player.current_animation, "")
	digit.set_digit(3)
	assert_eq(player.current_animation, "")
	digit.set_digit(4)
	assert_eq(player.current_animation, "pop")
	digit.free()
