extends RefCounted
class_name RotationRules
## Luật xoay thanh có ô Lock và ngân sách Rotation (hàm thuần).
## Một nấc xoay = dịch cả thanh một ô theo vòng; riêng Lock không được vòng qua mép:
## xoay +1 bị cấm nếu ô cuối là Lock, xoay -1 bị cấm nếu ô đầu là Lock.

## Có xoay được một nấc theo hướng `direction` (+1 / -1) không (chỉ xét Lock, chưa xét ngân sách).
static func can_step(bar: PackedInt32Array, direction: int) -> bool:
	var edge: int = BoardSpec.BAR_SIZE - 1 if direction > 0 else 0
	return bar[edge] != BlockCodes.LOCK

## Xoay đúng một nấc (đã kiểm tra `can_step`).
static func step(bar: PackedInt32Array, direction: int) -> PackedInt32Array:
	return LaneRules.rotate_bar(bar, 1 if direction > 0 else -1)

## Số nấc xoay tối thiểu để tới từng trạng thái xoay (khoá theo độ lệch 0..4 so với thanh hiện tại); -1 = không tới được.
static func distances(bar: PackedInt32Array) -> PackedInt32Array:
	var dist: PackedInt32Array = PackedInt32Array()
	dist.resize(BoardSpec.BAR_SIZE)
	dist.fill(-1)
	dist[0] = 0
	var queue: Array[int] = [0]
	var bars: Dictionary = {0: bar}
	var head: int = 0
	while head < queue.size():
		var offset: int = queue[head]
		head += 1
		var current: PackedInt32Array = bars[offset]
		for direction: int in [1, -1]:
			if not can_step(current, direction):
				continue
			var next_offset: int = posmod(offset + direction, BoardSpec.BAR_SIZE)
			if dist[next_offset] >= 0:
				continue
			dist[next_offset] = dist[offset] + 1
			bars[next_offset] = step(current, direction)
			queue.append(next_offset)
	return dist

## Các thanh (kể cả trạng thái hiện tại) tới được với tối đa `budget` nấc xoay.
static func reachable(bar: PackedInt32Array, budget: int, cost_per_step: int = 1) -> Array[PackedInt32Array]:
	var result: Array[PackedInt32Array] = []
	var dist: PackedInt32Array = distances(bar)
	for offset in BoardSpec.BAR_SIZE:
		if dist[offset] >= 0 and dist[offset] * cost_per_step <= budget:
			result.append(LaneRules.rotate_bar(bar, offset))
	return result
