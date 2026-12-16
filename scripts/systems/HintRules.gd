extends RefCounted
class_name HintRules
## Luật chọn hint tay (hàm thuần), tính lại mỗi lượt từ trạng thái hiện tại:
## chưa chọn thanh nào mà còn Slot trống → đưa thanh từ NEXT lên; đã có thanh mà chưa xoay trong lượt → xoay; còn lại → bắn.
## Chỉ trong vài lượt bắn đầu của ván.

## Slot ưu tiên khi có nhiều lựa chọn (Slot đang chọn luôn đứng đầu).
const SIDE_PRIORITY: Array[int] = [BoardSpec.BOTTOM, BoardSpec.LEFT, BoardSpec.RIGHT, BoardSpec.TOP]

## `learned`: các khoá HintPick.KEY_* người chơi đã làm trong lượt này.
static func pick(state: GameState, learned: Array[String]) -> HintPick:
	return pick_with_reason(state, learned)[0]

## Như `pick` nhưng kèm lý do bằng chữ (ghi log để dò lỗi). Trả về [HintPick, String].
static func pick_with_reason(state: GameState, learned: Array[String]) -> Array:
	if state.turns_played() >= state.config.hint_max_turns:
		return [HintPick.new(), "hết các lượt hướng dẫn"]
	if state.selected_slot < 0:
		var empty: int = _first_empty(state)
		if empty >= 0:
			return [HintPick.new(HintPick.Kind.PARK, empty), "chưa chọn thanh, còn Slot trống"]
	if not learned.has(HintPick.KEY_ROTATE) and state.rotation_left > 0:
		var holder: int = _first_rotatable(state)
		if holder >= 0:
			return [HintPick.new(HintPick.Kind.ROTATE, holder), "có thanh xoay được, chưa xoay trong lượt"]
	var shooter: int = _first_shootable(state)
	if shooter >= 0:
		return [HintPick.new(HintPick.Kind.FIRE, shooter), "có thanh bắn được ngay"]
	var turner: int = _first_turnable(state)
	if turner >= 0:
		return [HintPick.new(HintPick.Kind.ROTATE, turner), "thanh chưa bắn được, cần xoay"]
	return [HintPick.new(), "không có thanh để chỉ"]

static func _first_empty(state: GameState) -> int:
	for side in SIDE_PRIORITY:
		if not state.has_bar(side):
			return side
	return -1

## Slot đang chọn (nếu có thanh) rồi tới thứ tự ưu tiên.
static func _ordered_sides(state: GameState) -> Array[int]:
	var sides: Array[int] = []
	if state.selected_slot >= 0:
		sides.append(state.selected_slot)
	for side in SIDE_PRIORITY:
		if side != state.selected_slot:
			sides.append(side)
	return sides

## Slot có thanh mà xoay thêm được ít nhất một trạng thái (còn Rotation, Lock không chặn cả hai hướng).
static func _first_rotatable(state: GameState) -> int:
	for side in _ordered_sides(state):
		if state.has_bar(side) and RotationRules.reachable(state.slots[side], state.rotation_left, state.config.rotation_cost_per_step).size() > 1:
			return side
	return -1

## Slot có thanh và bắn được ngay (không bị tràn viền).
static func _first_shootable(state: GameState) -> int:
	for side in _ordered_sides(state):
		if not state.has_bar(side):
			continue
		if not FireResolver.resolve(state.config, state.board, side, state.slots[side]).rejected:
			return side
	return -1

## Slot có thanh mà xoay tới một trạng thái còn tới được (theo Rotation và Lock) thì bắn được.
static func _first_turnable(state: GameState) -> int:
	for side in _ordered_sides(state):
		if not state.has_bar(side):
			continue
		var states: Array[PackedInt32Array] = RotationRules.reachable(state.slots[side], state.rotation_left, state.config.rotation_cost_per_step)
		for bar in states:
			if not FireResolver.resolve(state.config, state.board, side, bar).rejected:
				return side
	return -1
