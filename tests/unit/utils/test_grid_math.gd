extends TestCase

const CELL: Vector2 = Vector2(16, 16)

func test_world_and_cell_round_trip() -> void:
	var cell := Vector2i(3, 2)
	assert_eq(GridMath.world_to_cell(GridMath.cell_to_world(cell, CELL), CELL), cell)

func test_cell_center_is_half_a_cell_inside() -> void:
	assert_eq(GridMath.cell_center(Vector2i(1, 1), CELL), Vector2(24, 24))

func test_negative_positions_floor_to_negative_cells() -> void:
	assert_eq(GridMath.world_to_cell(Vector2(-1, -1), CELL), Vector2i(-1, -1))

func test_origin_offsets_the_grid() -> void:
	assert_eq(GridMath.world_to_cell(Vector2(116, 100), CELL, Vector2(100, 100)), Vector2i(1, 0))

func test_in_bounds_edges() -> void:
	assert_true(GridMath.in_bounds(Vector2i(0, 0), Vector2i(4, 4)))
	assert_false(GridMath.in_bounds(Vector2i(4, 0), Vector2i(4, 4)))
	assert_false(GridMath.in_bounds(Vector2i(0, -1), Vector2i(4, 4)))

func test_neighbors_respect_bounds_and_diagonals() -> void:
	assert_eq(GridMath.neighbors(Vector2i(0, 0), Vector2i(3, 3)).size(), 2)
	assert_eq(GridMath.neighbors(Vector2i(1, 1), Vector2i(3, 3)).size(), 4)
	assert_eq(GridMath.neighbors(Vector2i(1, 1), Vector2i(3, 3), true).size(), 8)

func test_manhattan_distance() -> void:
	assert_eq(GridMath.manhattan(Vector2i(0, 0), Vector2i(-2, 3)), 5)
