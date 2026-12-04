extends RefCounted
class_name HintRules
## Luật chọn hint tay (hàm thuần): theo thứ tự đặt thanh → xoay → bắn, chỉ thao tác chưa làm,
## chỉ trong vài lượt bắn đầu của ván.

## Slot ưu tiên khi có nhiều lựa chọn (Slot đang chọn luôn đứng đầu).
const SIDE_PRIORITY: Array[int] = [BoardSpec.BOTTOM, BoardSpec.LEFT, BoardSpec.RIGHT, BoardSpec.TOP]

## `learned`: các khoá HintPick.KEY_* người chơi đã làm trong ván này.
static func pick(state: GameState, learned: Array[String]) -> HintPick:
	if state.turns_played() >= state.config.hint_max_turns:
		return HintPick.new()
	if not learned.has(HintPick.KEY_PARK):
		var empty: int = _first_empty(state)
		if empty >= 0:
			return HintPick.new(HintPick.Kind.PARK, empty)
	if not learned.has(HintPick.KEY_ROTATE):
		var holder: int = _first_with_bar(state)
		if holder >= 0:
			return HintPick.new(HintPick.Kind.ROTATE, holder)
	if not learned.has(HintPick.KEY_FIRE):
		var shooter: int = _first_shootable(state)
		if shooter >= 0:
			return HintPick.new(HintPick.Kind.FIRE, shooter)
	return HintPick.new()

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

static func _first_with_bar(state: GameState) -> int:
	for side in _ordered_sides(state):
		if state.has_bar(side):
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
