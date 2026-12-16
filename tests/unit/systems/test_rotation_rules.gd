extends TestCase
## RotationRules: xoay thanh có Lock không vòng qua mép, và các trạng thái xoay tới được theo ngân sách Rotation.

func _bar(cells: Array) -> PackedInt32Array:
	return PackedInt32Array(cells)

func test_no_lock_reaches_all_five_states_in_at_most_two_steps() -> void:
	var dist: PackedInt32Array = RotationRules.distances(_bar([1, 2, 4, 0, 0]))
	assert_eq(dist, PackedInt32Array([0, 1, 2, 2, 1]))

func test_budget_limits_reachable_states() -> void:
	var bar: PackedInt32Array = _bar([1, 2, 4, 0, 0])
	assert_eq(RotationRules.reachable(bar, 0).size(), 1)
	assert_eq(RotationRules.reachable(bar, 1).size(), 3)
	assert_eq(RotationRules.reachable(bar, 2).size(), 5)

func test_lock_in_middle_still_reaches_five_states_with_two_steps() -> void:
	var bar: PackedInt32Array = _bar([1, 0, BlockCodes.LOCK, 0, 0])
	assert_eq(RotationRules.reachable(bar, 2).size(), 5)
	assert_eq(RotationRules.reachable(bar, 1).size(), 3)

func test_lock_at_second_cell_needs_three_steps() -> void:
	var bar: PackedInt32Array = _bar([1, BlockCodes.LOCK, 0, 0, 0])
	assert_eq(RotationRules.reachable(bar, 2).size(), 4)
	assert_eq(RotationRules.reachable(bar, 3).size(), 5)

func test_lock_at_edge_rotates_one_way_only() -> void:
	var bar: PackedInt32Array = _bar([BlockCodes.LOCK, 1, 0, 0, 0])
	assert_false(RotationRules.can_step(bar, -1), "lock at first cell cannot wrap backwards")
	assert_true(RotationRules.can_step(bar, 1))
	assert_eq(RotationRules.reachable(bar, 3).size(), 4)
	assert_eq(RotationRules.reachable(bar, 4).size(), 5)

func test_locks_on_both_edges_freeze_the_bar() -> void:
	var bar: PackedInt32Array = _bar([BlockCodes.LOCK, 1, 0, 2, BlockCodes.LOCK])
	assert_false(RotationRules.can_step(bar, 1))
	assert_false(RotationRules.can_step(bar, -1))
	assert_eq(RotationRules.reachable(bar, 10).size(), 1)

func test_step_moves_lock_with_the_bar() -> void:
	var bar: PackedInt32Array = _bar([BlockCodes.LOCK, 1, 0, 0, 0])
	assert_eq(RotationRules.step(bar, 1), _bar([0, BlockCodes.LOCK, 1, 0, 0]))

func test_cost_per_step_scales_the_budget() -> void:
	var bar: PackedInt32Array = _bar([1, 2, 4, 0, 0])
	assert_eq(RotationRules.reachable(bar, 2, 2).size(), 3)
