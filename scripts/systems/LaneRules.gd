extends RefCounted
class_name LaneRules
## Luật va chạm trên làn (GDD 1.3 mục 4). Hàm thuần, không đụng tới Node.

enum Outcome { BLOCKED, DESTROY, STRIP }

## Khối `a` (từ thanh Bar) gặp khối `b` (đã nằm trên làn). Cả hai khác 0.
static func resolve(a: int, b: int) -> Outcome:
	if a == BlockCodes.WHITE or b == BlockCodes.WHITE:
		return Outcome.DESTROY
	if a == BlockCodes.BLACK or b == BlockCodes.BLACK:
		return Outcome.BLOCKED
	if a == b:
		return Outcome.DESTROY
	if BlockCodes.is_basic(a) != BlockCodes.is_basic(b) and (a & b) != 0:
		return Outcome.STRIP
	return Outcome.BLOCKED

## Giá trị ô trên board sau va chạm: DESTROY -> 0, STRIP -> a ^ b, BLOCKED -> giữ nguyên `b`.
static func value_after(a: int, b: int, outcome: Outcome) -> int:
	match outcome:
		Outcome.DESTROY:
			return BlockCodes.EMPTY
		Outcome.STRIP:
			return a ^ b
		_:
			return b

## Chỉ số ô board (0..24) của làn `lane` ở độ sâu `depth` khi bắn từ cạnh `side`.
## depth 0 = ô sát cửa vào, depth 4 = ô sát viền đối diện.
static func board_index(side: int, lane: int, depth: int) -> int:
	var last: int = BoardSpec.GRID_SIZE - 1
	var row: int = lane
	var col: int = lane
	match side:
		BoardSpec.TOP:
			row = depth
		BoardSpec.BOTTOM:
			row = last - depth
		BoardSpec.LEFT:
			col = depth
		_:
			col = last - depth
	return row * BoardSpec.GRID_SIZE + col

## Độ sâu nhỏ nhất có khối trên làn, hoặc -1 nếu làn trống hoàn toàn.
static func first_block_depth(board: PackedInt32Array, side: int, lane: int) -> int:
	for depth in BoardSpec.GRID_SIZE:
		if board[board_index(side, lane, depth)] != BlockCodes.EMPTY:
			return depth
	return -1

## Xoay vòng thanh `steps` nấc: ô i chuyển sang vị trí i + steps (quay vòng).
static func rotate_bar(bar: PackedInt32Array, steps: int) -> PackedInt32Array:
	var rotated: PackedInt32Array = PackedInt32Array()
	rotated.resize(BoardSpec.BAR_SIZE)
	for i in BoardSpec.BAR_SIZE:
		rotated[posmod(i + steps, BoardSpec.BAR_SIZE)] = bar[i]
	return rotated
