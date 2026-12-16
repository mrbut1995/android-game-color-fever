extends RefCounted
class_name SpawnPlan
## Kế hoạch spawn: các ô board và màu khối sẽ xuất hiện ở lượt spawn kế (ô báo trước).

var cells: PackedInt32Array = PackedInt32Array()
var codes: PackedInt32Array = PackedInt32Array()

func is_empty() -> bool:
	return cells.is_empty()

func add(cell: int, code: int) -> void:
	cells.append(cell)
	codes.append(code)

func has_cell(cell: int) -> bool:
	return cells.has(cell)

func black_count() -> int:
	var count: int = 0
	for code in codes:
		if code == BlockCodes.BLACK:
			count += 1
	return count
