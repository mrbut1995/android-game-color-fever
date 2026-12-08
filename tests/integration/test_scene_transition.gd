extends TestCase
## Chuyển cảnh ngẫu nhiên: đủ 6 kiểu, không lặp kiểu liên tiếp, ô mascot đủ lưới.

const PICKS: int = 60
const CELL_COUNT: int = 30

func _spawn() -> Node:
	var node: Node = instantiate_scene("res://scenes/autoload/scene_transition.tscn")
	add_to_tree(node)
	await await_frames(2)
	return node

func test_all_variants_have_in_and_out_animations() -> void:
	var layer: Node = await _spawn()
	var controller: TransitionAnimationController = layer.get_node("%AnimationController") as TransitionAnimationController
	assert_eq(TransitionAnimationController.VARIANTS.size(), 6)
	for variant in TransitionAnimationController.VARIANTS:
		assert_true(controller.has_variant(variant), "thiếu animation cho %s" % variant)
	layer.free()

func test_grid_has_all_cells_and_starts_hidden() -> void:
	var layer: Node = await _spawn()
	assert_eq((layer.get_node("%Root") as Control).get_child(1).get_child_count(), CELL_COUNT)
	assert_false((layer.get_node("%Root") as Control).visible)
	layer.free()

func test_cell_uses_the_game_block() -> void:
	var cell: TransitionCell = instantiate_scene("res://scenes/objects/ui/transition_cell.tscn") as TransitionCell
	cell.code = BlockCodes.GREEN
	add_to_tree(cell)
	await await_frames(1)
	assert_eq(cell.shown_code(), BlockCodes.GREEN)
	assert_true(cell.get_node("%Block") is BlockCell)
	cell.free()

func test_pick_variant_never_repeats_twice_in_a_row() -> void:
	var layer: Node = await _spawn()
	var previous: StringName = &""
	var seen: Dictionary = {}
	for i in PICKS:
		var variant: StringName = layer.pick_variant()
		assert_ne(variant, previous)
		seen[variant] = true
		previous = variant
	assert_eq(seen.size(), TransitionAnimationController.VARIANTS.size())
	layer.free()

func test_scene_manager_uses_the_transition_autoload() -> void:
	assert_not_null(SceneTransition)
	assert_false(SceneTransition.is_covering())
