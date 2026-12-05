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
	assert_eq((segment.get_node("%Slot") as Control).modulate, segment.empty_color, "ô trống mờ ở lại")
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

func test_digit_rolls_only_when_the_value_changes() -> void:
	var digit: ScoreDigit = await _spawn("res://scenes/objects/ui/score_digit.tscn") as ScoreDigit
	var player: AnimationPlayer = digit.get_node("%AnimationPlayer") as AnimationPlayer
	digit.set_digit(3)
	assert_eq(player.current_animation, "")
	digit.set_digit(3)
	assert_eq(player.current_animation, "")
	digit.set_digit(4)
	assert_eq(player.current_animation, "roll")
	digit.free()

func test_digit_settles_on_the_new_value_after_rolling() -> void:
	var digit: ScoreDigit = await _spawn("res://scenes/objects/ui/score_digit.tscn") as ScoreDigit
	var player: AnimationPlayer = digit.get_node("%AnimationPlayer") as AnimationPlayer
	digit.set_digit(8)
	digit.set_digit(9)
	player.advance(1.0)
	await await_frames(2)
	assert_eq((digit.get_node("%Label") as Label).text, "9")
	digit.set_digit(0)
	digit.set_digit(1)
	assert_eq((digit.get_node("%Label") as Label).text, "0", "đổi giữa chừng thì chốt chữ số đang cuộn")
	digit.free()

func _digits_text(hud: GameHud) -> String:
	var out: String = ""
	for digit in (hud.get_node("%Digits") as HBoxContainer).get_children():
		out += (digit.get_node("%Label") as Label).text
	return out

func test_hud_holds_the_score_until_the_chip_arrives() -> void:
	var hud: GameHud = await _spawn("res://scenes/objects/ui/game_hud.tscn") as GameHud
	var state: GameState = GameStateFactory.new_run(GameConfig.new(), RandomNumberGenerator.new())
	hud.bind(state)
	state.set_progress(0, 0, 1)
	state.hud_changed.emit()
	hud.hold(120)
	state.set_progress(120, 0, 1)
	state.hud_changed.emit()
	hud._process(5.0)
	assert_eq(_digits_text(hud), "0", "chip chưa tới thì HUD chưa cộng")
	hud.release(120)
	hud._process(5.0)
	await await_frames(1)
	assert_eq(_digits_text(hud), "0", "ô đang cuộn, chữ cũ chốt khi cuộn xong")
	hud.free()
