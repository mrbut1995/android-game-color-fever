extends TestCase
## Hiệu ứng đẹp mắt: điểm đóng dấu (FX-2 C), pháo giấy CLEAR! (FX-4 A), bong bóng nền (FX-3 A), giọt jelly (FX-1 A).

func _spawn(path: String) -> Node:
	var node: Node = instantiate_scene(path)
	add_to_tree(node)
	await await_frames(1)
	return node

func test_score_stamp_shows_the_gained_points_and_stamps() -> void:
	var stamp: ScoreStamp = await _spawn("res://scenes/objects/fx/score_stamp.tscn") as ScoreStamp
	var player: AnimationPlayer = stamp.get_node("%AnimationPlayer") as AnimationPlayer
	stamp.show_score(120)
	assert_eq((stamp.get_node("%Text") as Label).text, "+120")
	assert_eq(player.current_animation, "stamp")
	stamp.free()

func test_score_stamp_shake_reports_an_offset_and_settles_at_zero() -> void:
	var stamp: ScoreStamp = await _spawn("res://scenes/objects/fx/score_stamp.tscn") as ScoreStamp
	var offsets: Array[Vector2] = []
	stamp.shaken.connect(func(offset: Vector2) -> void: offsets.append(offset))
	stamp.shake = 3.0
	assert_eq(offsets.size(), 1)
	assert_true(absf(offsets[0].x - 3.0) < 0.001)
	stamp.shake = 0.0
	assert_eq(offsets[offsets.size() - 1], Vector2.ZERO)
	stamp.free()

func test_clear_celebration_plays_confetti_and_text() -> void:
	var node: ClearCelebration = await _spawn("res://scenes/objects/fx/clear_celebration.tscn") as ClearCelebration
	var player: AnimationPlayer = node.get_node("%AnimationPlayer") as AnimationPlayer
	node.play()
	assert_eq(player.current_animation, "celebrate")
	assert_eq((node.get_node("%Text") as Label).text, "CLEAR!")
	node.free()

func test_ambient_bubbles_emit_continuously() -> void:
	var node: Node = await _spawn("res://scenes/objects/fx/ambient_bubbles.tscn")
	var bubbles: CPUParticles2D = node.get_node("Bubbles") as CPUParticles2D
	assert_true(bubbles.emitting)
	assert_false(bubbles.one_shot)
	node.free()

func test_fire_lane_particles_use_the_jelly_drop_texture() -> void:
	var node: Node = await _spawn("res://scenes/objects/board/fire_lane_fx.tscn")
	var particle: TextureRect = node.get_node("%Particles").get_child(0) as TextureRect
	assert_true(particle.texture.resource_path.ends_with("jelly_drop.svg"))
	node.free()

func test_score_stamp_flies_to_the_target_and_reports_arrival() -> void:
	var stamp: ScoreStamp = await _spawn("res://scenes/objects/fx/score_stamp.tscn") as ScoreStamp
	var arrivals: Array[bool] = []
	stamp.arrived.connect(func() -> void: arrivals.append(true))
	stamp.show_score(120, Vector2(40.0, -300.0))
	stamp.fly = 1.0
	var text: Label = stamp.get_node("%Text") as Label
	assert_true(text.position.is_equal_approx(Vector2(40.0, -300.0) - ScoreStamp.TEXT_HALF))
	stamp._arrive()
	assert_eq(arrivals.size(), 1)
	stamp.free()
