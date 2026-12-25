extends RefCounted
class_name LineClear
## Xoá hàng/cột theo lớp màu: một dãy >= `line_clear_min` ô liền kề cùng chứa một màu (khối cơ bản của màu đó hoặc stack có lớp màu đó)
## thì lớp màu đó bị xoá khỏi từng ô trong dãy. Trắng và Đen chặn dãy. Một lượt quét, không dây chuyền.

static func scan(config: GameConfig, board: PackedInt32Array) -> LineClearResult:
	var result: LineClearResult = LineClearResult.new()
	for color in BlockCodes.COLOR_ORDER:
		for line in BoardSpec.GRID_SIZE:
			_scan_line(config, board, line, true, color, result)
			_scan_line(config, board, line, false, color, result)
	var touched: PackedByteArray = PackedByteArray()
	touched.resize(BoardSpec.CELL_COUNT)
	for cell in result.removed_cells:
		touched[cell] = 1
	for i in BoardSpec.CELL_COUNT:
		if touched[i] != 0:
			result.cleared.append(i)
	return result

## Board sau khi xoá các lớp màu của `result` (bản sao, không đổi board gốc).
static func apply(board: PackedInt32Array, result: LineClearResult) -> PackedInt32Array:
	var after: PackedInt32Array = board.duplicate()
	for i in result.removed_cells.size():
		var cell: int = result.removed_cells[i]
		after[cell] = BlockCodes.without_color(after[cell], result.removed_colors[i])
	return after

static func _scan_line(config: GameConfig, board: PackedInt32Array, line: int, is_row: bool, color: int, result: LineClearResult) -> void:
	var size: int = BoardSpec.GRID_SIZE
	var start: int = 0
	while start < size:
		if not BlockCodes.has_color(board[_index(line, start, is_row)], color):
			start += 1
			continue
		var end: int = start
		while end + 1 < size and BlockCodes.has_color(board[_index(line, end + 1, is_row)], color):
			end += 1
		var length: int = end - start + 1
		if length >= config.line_clear_min:
			for pos in range(start, end + 1):
				result.removed_cells.append(_index(line, pos, is_row))
				result.removed_colors.append(color)
			result.lines += 1
			result.bonus += config.score_line5 if length == size else config.score_line4
		start = end + 1

static func _index(line: int, pos: int, is_row: bool) -> int:
	if is_row:
		return line * BoardSpec.GRID_SIZE + pos
	return pos * BoardSpec.GRID_SIZE + line
