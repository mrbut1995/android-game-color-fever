extends TestCase
## Đếm ngược xuất phát (CE): hiện khi play, chặn chạm, phát finished đúng lúc GO!, cancel thì không phát.

## Lúc GO! (3.5 giây) cộng một chút để chắc chắn đã qua keyframe gọi go_reached.
const GO_ADVANCE: float = 3.9
## Dài hơn cả animation `count`.
const FULL_ADVANCE: float = 5.0

func _spawn() -> StartCountdown:
	var node: Node = instantiate_scene("res://scenes/objects/ui/start_countdown.tscn")
	add_to_tree(node)
	await await_frames(1)
	return node as StartCountdown

func _player(cd: StartCountdown) -> AnimationPlayer:
	return cd.get_node("%AnimationPlayer") as AnimationPlayer

func test_hidden_until_played() -> void:
	var cd: StartCountdown = await _spawn()
	assert_false(cd.is_playing())
	cd.free()

func test_play_shows_and_blocks_touch() -> void:
	var cd: StartCountdown = await _spawn()
	cd.play()
	assert_true(cd.is_playing())
	assert_eq(cd.mouse_filter, Control.MOUSE_FILTER_STOP)
	cd.free()

func test_finished_fires_at_go_and_releases_touch_before_the_fade_ends() -> void:
	var cd: StartCountdown = await _spawn()
	var fired: Array[int] = [0]
	cd.finished.connect(func() -> void: fired[0] += 1)
	cd.play()
	_player(cd).advance(GO_ADVANCE)
	assert_eq(fired[0], 1)
	assert_true(cd.is_playing())
	assert_eq(cd.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	_player(cd).advance(FULL_ADVANCE)
	await await_frames(1)
	assert_false(cd.is_playing())
	assert_eq(fired[0], 1)
	cd.free()

func test_cancel_hides_without_finishing() -> void:
	var cd: StartCountdown = await _spawn()
	var fired: Array[bool] = [false]
	cd.finished.connect(func() -> void: fired[0] = true)
	cd.play()
	cd.cancel()
	assert_false(cd.is_playing())
	_player(cd).advance(FULL_ADVANCE)
	await await_frames(1)
	assert_false(fired[0])
	cd.free()
