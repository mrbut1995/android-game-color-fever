extends RefCounted
class_name LaneRules
## Luật va chạm trên làn (GDD 1.3 mục 4). Hàm thuần, không đụng tới Node.

enum Outcome { BLOCKED, DESTROY, STRIP, SPLIT }

## Khối `a` (từ thanh Bar) gặp khối `b` (đã nằm trên làn). Cả hai khác 0.
## Có màu chung thì màu chung bị phá ở cả hai phía: chỉ một bên còn phần dư là STRIP, cả hai còn phần dư là SPLIT.
static func resolve(a: int, b: int) -> Outcome:
	if a == BlockCodes.WHITE or b == BlockCodes.WHITE:
		return Outcome.DESTROY
	if a == BlockCodes.BLACK or b == BlockCodes.BLACK:
		return Outcome.BLOCKED
	if a == b:
		return Outcome.DESTROY
	var shared: Array[int] = BlockCodes.shared_colors(a, b)
	if shared.is_empty():
		return Outcome.BLOCKED
	if shot_residual(a, b) != BlockCodes.EMPTY and target_residual(a, b) != BlockCodes.EMPTY:
		return Outcome.SPLIT
	return Outcome.STRIP

## Phần dư của khối bắn `a` sau khi bỏ các màu chung với `b`.
static func shot_residual(a: int, b: int) -> int:
	var result: int = a
	for color in BlockCodes.shared_colors(a, b):
		result = BlockCodes.without_color(result, color)
	return result

## Phần dư của khối bị bắn `b` sau khi bỏ các màu chung với `a`.
static func target_residual(a: int, b: int) -> int:
	return shot_residual(b, a)

## Giá trị ô bị bắn sau va chạm: DESTROY -> 0, STRIP -> phần dư còn lại (của bên nào còn), SPLIT -> phần dư của `b`, BLOCKED -> giữ nguyên `b`.
## Phần dư của `a` trong SPLIT đứng ở ô phía trước (xem `shot_residual`).
static func value_after(a: int, b: int, outcome: Outcome) -> int:
	match outcome:
		Outcome.DESTROY:
			return BlockCodes.EMPTY
		Outcome.STRIP:
			var rest_a: int = shot_residual(a, b)
			return rest_a if rest_a != BlockCodes.EMPTY else target_residual(a, b)
		Outcome.SPLIT:
			return target_residual(a, b)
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
