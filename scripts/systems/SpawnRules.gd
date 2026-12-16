extends RefCounted
class_name SpawnRules
## Luật board spawn: khi nào báo trước / spawn, chọn ô và màu, đặt khối lên board (hàm thuần).
## Chu kỳ với N = `spawn_every_n` và t = số cú bắn đã được chấp nhận: t mod N = N-1 báo trước, t mod N = 0 spawn.

static func occupied(board: PackedInt32Array) -> int:
	var count: int = 0
	for code in board:
		if code != BlockCodes.EMPTY:
			count += 1
	return count

## Cuối cú bắn thứ `t`: có phải lượt spawn không.
static func is_spawn_turn(stage: StageDefinition, t: int) -> bool:
	return stage.spawn_every_n > 0 and t % stage.spawn_every_n == 0

## Cuối cú bắn thứ `t`: có phải lượt báo trước không.
static func is_preview_turn(stage: StageDefinition, t: int) -> bool:
	return stage.spawn_every_n > 0 and t % stage.spawn_every_n == stage.spawn_every_n - 1

## Chọn ô và màu cho lần spawn kế. Rỗng nếu board đã đầy từ `spawn_board_max_occupied` ô.
## `black_in_play` = số ô Đen trên board + Slot + Dock.
static func plan(config: GameConfig, stage: StageDefinition, board: PackedInt32Array, black_in_play: int, rng: RandomNumberGenerator) -> SpawnPlan:
	var result: SpawnPlan = SpawnPlan.new()
	if stage.spawn_every_n <= 0 or occupied(board) >= config.spawn_board_max_occupied:
		return result
	var free: Array[int] = []
	for i in BoardSpec.CELL_COUNT:
		if board[i] == BlockCodes.EMPTY:
			free.append(i)
	var count: int = stage.spawn_count
	if stage.spawn_high_weight > 0 and rng.randi_range(1, 100) <= stage.spawn_high_weight:
		count = stage.spawn_count_high
	var blacks: int = black_in_play
	for n in mini(count, free.size()):
		var pick: int = rng.randi_range(0, free.size() - 1)
		var cell: int = free[pick]
		free.remove_at(pick)
		var code: int = _roll_code(stage, blacks < _black_cap(stage), rng)
		if code == BlockCodes.BLACK:
			blacks += 1
		result.add(cell, code)
	return result

## Đặt các khối báo trước lên bản sao của board. Ô đã có khối (người chơi bắn đáp vào) thì bỏ qua.
## Board đã đầy từ `spawn_board_max_occupied` ô thì bỏ qua cả lượt.
static func apply(config: GameConfig, board: PackedInt32Array, pending: SpawnPlan) -> PackedInt32Array:
	var result: PackedInt32Array = board.duplicate()
	if occupied(board) >= config.spawn_board_max_occupied:
		return result
	for i in pending.cells.size():
		var cell: int = pending.cells[i]
		if result[cell] == BlockCodes.EMPTY:
			result[cell] = pending.codes[i]
	return result

static func _black_cap(stage: StageDefinition) -> int:
	return stage.black_cap

static func _roll_code(stage: StageDefinition, allow_black: bool, rng: RandomNumberGenerator) -> int:
	if allow_black and stage.spawn_black_chance > 0 and rng.randi_range(1, 100) <= stage.spawn_black_chance:
		return BlockCodes.BLACK
	if stage.spawn_mixed_chance > 0 and rng.randi_range(1, 100) <= stage.spawn_mixed_chance:
		return BarGenerator.MIXED_COLORS[rng.randi_range(0, BarGenerator.MIXED_COLORS.size() - 1)]
	return BarGenerator.BASIC_COLORS[rng.randi_range(0, BarGenerator.BASIC_COLORS.size() - 1)]
