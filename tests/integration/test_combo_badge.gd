extends TestCase
## Sticker combo (mockup CA): pop chạy animation, show_value/reset thì không bật.

func _spawn() -> ComboBadge:
	var node: Node = instantiate_scene("res://scenes/objects/ui/combo_burst.tscn")
	add_to_tree(node)
	await await_frames(1)
	return node as ComboBadge

func test_pop_sets_text_and_plays_the_pop_animation() -> void:
	var badge: ComboBadge = await _spawn()
	var player: AnimationPlayer = badge.get_node("%AnimationPlayer") as AnimationPlayer
	badge.pop("×2.0")
	assert_eq((badge.get_node("%ComboLabel") as Label).text, "×2.0")
	assert_eq(player.current_animation, "pop")
	badge.free()

func test_show_value_changes_text_without_animation() -> void:
	var badge: ComboBadge = await _spawn()
	var player: AnimationPlayer = badge.get_node("%AnimationPlayer") as AnimationPlayer
	badge.show_value("×1.6")
	assert_eq((badge.get_node("%ComboLabel") as Label).text, "×1.6")
	assert_eq(player.current_animation, "")
	badge.free()

func test_reset_returns_to_the_neutral_pose() -> void:
	var badge: ComboBadge = await _spawn()
	var player: AnimationPlayer = badge.get_node("%AnimationPlayer") as AnimationPlayer
	badge.reset("×1.0")
	assert_eq(player.current_animation, "RESET")
	badge.free()
