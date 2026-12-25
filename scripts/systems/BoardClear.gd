extends RefCounted
class_name BoardClear
## Xoá sạch board: không còn khối nào trừ khối Đen. Thưởng, streak và đặt khối mới do GameActions xử lý.

## Ô ưu tiên đặt khối mới: 4 ô liền kề tâm, rồi các ô còn lại của lõi 3x3 (kể cả tâm).
const PRIORITY_CELLS: Array[int] = [7, 11, 13, 17, 6, 8, 16, 18, 12]

static func is_clear(board: PackedInt32Array) -> bool:
	for code in board:
		if code != BlockCodes.EMPTY and code != BlockCodes.BLACK:
			return false
	return true

## Chọn ô và màu cho các khối mới: `board_clear_count` khối cơ bản theo bảng màu của giai đoạn, ưu tiên ô giữa rồi ô trống bất kỳ.
static func plan(config: GameConfig, stage: StageDefinition, board: PackedInt32Array, rng: RandomNumberGenerator) -> SpawnPlan:
	var result: SpawnPlan = SpawnPlan.new()
	var order: Array[int] = []
	for cell in PRIORITY_CELLS:
		if board[cell] == BlockCodes.EMPTY:
			order.append(cell)
	var rest: Array[int] = []
	for i in BoardSpec.CELL_COUNT:
		if board[i] == BlockCodes.EMPTY and not PRIORITY_CELLS.has(i):
			rest.append(i)
	_shuffle(rest, rng)
	order.append_array(rest)
	var colors: Array[int] = BarGenerator.stage_colors(stage)
	for n in mini(config.board_clear_count, order.size()):
		result.add(order[n], colors[rng.randi_range(0, colors.size() - 1)])
	return result

## Đặt các khối của `plan` lên bản sao của board.
static func place(board: PackedInt32Array, plan: SpawnPlan) -> PackedInt32Array:
	var result: PackedInt32Array = board.duplicate()
	for i in plan.cells.size():
		result[plan.cells[i]] = plan.codes[i]
	return result

static func _shuffle(items: Array[int], rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: int = items[i]
		items[i] = items[j]
		items[j] = tmp
