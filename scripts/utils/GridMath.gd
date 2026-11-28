extends RefCounted
class_name GridMath
## Toán lưới thuần (ô <-> toạ độ thế giới, láng giềng, giới hạn). Dùng cho bàn cờ, tilemap, phòng, ô xếp.

const HALF: float = 0.5

static func cell_to_world(cell: Vector2i, cell_size: Vector2, origin: Vector2 = Vector2.ZERO) -> Vector2:
	return origin + Vector2(cell) * cell_size

static func cell_center(cell: Vector2i, cell_size: Vector2, origin: Vector2 = Vector2.ZERO) -> Vector2:
	return cell_to_world(cell, cell_size, origin) + cell_size * HALF

static func world_to_cell(pos: Vector2, cell_size: Vector2, origin: Vector2 = Vector2.ZERO) -> Vector2i:
	var local: Vector2 = (pos - origin) / cell_size
	return Vector2i(floori(local.x), floori(local.y))

static func in_bounds(cell: Vector2i, size: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y

static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)

## Láng giềng trong lưới `size`. diagonal = true thì thêm 4 ô chéo.
static func neighbors(cell: Vector2i, size: Vector2i, diagonal: bool = false) -> Array[Vector2i]:
	var offsets: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	if diagonal:
		offsets.append_array([Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)])
	var result: Array[Vector2i] = []
	for offset in offsets:
		var next: Vector2i = cell + offset
		if in_bounds(next, size):
			result.append(next)
	return result
