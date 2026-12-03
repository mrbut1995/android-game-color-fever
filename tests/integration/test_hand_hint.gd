extends TestCase
## Bàn tay hướng dẫn: mỗi loại hint chạy đúng animation, xoay theo cạnh của Slot nhưng bàn tay luôn đứng thẳng.

func _spawn() -> HandHint:
	var node: Node = instantiate_scene("res://scenes/objects/ui/hand_hint.tscn")
	add_to_tree(node)
	await await_frames(1)
	return node as HandHint

func _anim(hint: HandHint) -> HandHintAnimationController:
	return hint.get_node("%AnimationController") as HandHintAnimationController

func test_hidden_until_a_hint_is_shown() -> void:
	var hint: HandHint = await _spawn()
	assert_false(hint.visible)
	hint.free()

func test_each_kind_plays_its_own_looping_animation() -> void:
	var hint: HandHint = await _spawn()
	var slot_size: Vector2 = Vector2(232.0, 44.0)
	hint.show_hint(HintPick.Kind.PARK, BoardSpec.BOTTOM, Vector2(180.0, 530.0), slot_size)
	assert_eq(_anim(hint).current_animation(), &"tap")
	hint.show_hint(HintPick.Kind.ROTATE, BoardSpec.BOTTOM, Vector2(180.0, 530.0), slot_size)
	assert_eq(_anim(hint).current_animation(), &"swipe_rotate")
	hint.show_hint(HintPick.Kind.FIRE, BoardSpec.BOTTOM, Vector2(180.0, 530.0), slot_size)
	assert_eq(_anim(hint).current_animation(), &"swipe_fire")
	assert_true(hint.visible)
	hint.free()

func test_side_slot_rotates_the_frame_but_keeps_the_hand_upright() -> void:
	var hint: HandHint = await _spawn()
	hint.show_hint(HintPick.Kind.FIRE, BoardSpec.LEFT, Vector2(30.0, 380.0), Vector2(44.0, 232.0))
	assert_almost_eq(hint.rotation, PI / 2.0, 0.001)
	var swipe_hand: Control = hint.get_node("%SwipeHand") as Control
	assert_almost_eq(swipe_hand.rotation, -PI / 2.0, 0.001)
	var ring: Panel = hint.get_node("%Ring") as Panel
	assert_almost_eq(ring.size.x, 232.0 + HandHint.RING_PADDING.x, 0.001)
	hint.free()

func test_hide_hint_stops_and_hides() -> void:
	var hint: HandHint = await _spawn()
	hint.show_hint(HintPick.Kind.PARK, BoardSpec.TOP, Vector2(180.0, 230.0), Vector2(232.0, 44.0))
	hint.hide_hint()
	assert_false(hint.visible)
	assert_false(hint.is_showing())
	hint.free()
