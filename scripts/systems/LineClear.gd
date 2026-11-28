extends RefCounted
class_name LineClear
## Quét 4-in-a-Row (GDD 1.3 mục 6.2 bước 2): 4-5 ô cùng màu {1..6} liên tiếp theo hàng/cột. Không chain.

static func scan(config: GameConfig, board: PackedInt32Array) -> LineClearResult:
	var result: LineClearResult = LineClearResult.new()
	var marked: PackedByteArray = PackedByteArray()
	marked.resize(BoardSpec.CELL_COUNT)
	for line in BoardSpec.GRID_SIZE:
		_scan_line(config, board, line, true, marked, result)
		_scan_line(config, board, line, false, marked, result)
	for i in BoardSpec.CELL_COUNT:
		if marked[i] != 0:
			result.cleared.append(i)
	return result

static func _scan_line(config: GameConfig, board: PackedInt32Array, line: int, is_row: bool, marked: PackedByteArray, result: LineClearResult) -> void:
	var size: int = BoardSpec.GRID_SIZE
	var start: int = 0
	while start < size:
		var code: int = board[_index(line, start, is_row)]
		if code < BlockCodes.RED or code > BlockCodes.GREEN:
			start += 1
			continue
		var end: int = start
		while end + 1 < size and board[_index(line, end + 1, is_row)] == code:
			end += 1
		var length: int = end - start + 1
		if length >= config.line_clear_min:
			for pos in range(start, end + 1):
				marked[_index(line, pos, is_row)] = 1
			result.lines += 1
			result.bonus += config.score_line5 if length == size else config.score_line4
		start = end + 1

static func _index(line: int, pos: int, is_row: bool) -> int:
	if is_row:
		return line * BoardSpec.GRID_SIZE + pos
	return pos * BoardSpec.GRID_SIZE + line
