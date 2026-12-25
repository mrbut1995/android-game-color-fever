extends RefCounted
class_name AutoPlayChecks
## DEV ONLY (scene autoplay): kiểm tra các bất biến của GameState. Trả về danh sách lỗi (rỗng = ổn).

const MAX_BOARD_CODE: int = BlockCodes.BLACK
const MAX_SPAWN_PREVIEW: int = 2
const MAX_LOCKS_PER_BAR: int = 3
const MULTIPLIER_EPSILON: float = 0.001

static func check(state: GameState, config: GameConfig) -> PackedStringArray:
	var errors: PackedStringArray = PackedStringArray()
	if state.rotation_left < 0 or state.rotation_left > config.rotation_max:
		errors.append("Rotation ngoài khoảng 0..%d: %d" % [config.rotation_max, state.rotation_left])
	if state.score < 0 or state.streak < 0:
		errors.append("Điểm hoặc streak âm: score=%d streak=%d" % [state.score, state.streak])
	var max_multiplier: float = 1.0 + config.streak_step * float(config.streak_cap)
	if state.multiplier() > max_multiplier + MULTIPLIER_EPSILON:
		errors.append("Hệ số nhân vượt trần ×%.2f: %.2f" % [max_multiplier, state.multiplier()])
	_check_board(state, errors)
	for side in BoardSpec.SLOT_COUNT:
		if state.has_bar(side):
			_check_bar("Slot %d" % side, state.slots[side], errors)
	if not state.dock.is_empty():
		_check_bar("Dock", state.dock, errors)
	_check_preview(state, errors)
	return errors

static func _check_board(state: GameState, errors: PackedStringArray) -> void:
	if state.board.size() != BoardSpec.CELL_COUNT:
		errors.append("Board có %d ô, cần %d" % [state.board.size(), BoardSpec.CELL_COUNT])
		return
	for i in BoardSpec.CELL_COUNT:
		var code: int = state.board[i]
		if code == BlockCodes.LOCK:
			errors.append("Lock nằm trên board (ô %d)" % i)
		elif code < BlockCodes.EMPTY or (code > MAX_BOARD_CODE and not BlockCodes.is_stack(code)):
			errors.append("Mã khối lạ trên board: ô %d = %d" % [i, code])

static func _check_bar(label: String, bar: PackedInt32Array, errors: PackedStringArray) -> void:
	if bar.size() != BoardSpec.BAR_SIZE:
		errors.append("%s có %d ô, cần %d" % [label, bar.size(), BoardSpec.BAR_SIZE])
		return
	var locks: int = 0
	var colours: int = 0
	for code in bar:
		if code == BlockCodes.LOCK:
			locks += 1
		elif BlockCodes.is_color(code):
			colours += 1
	if colours == 0:
		errors.append("%s không có khối màu nào: %s" % [label, str(bar)])
	if locks > MAX_LOCKS_PER_BAR:
		errors.append("%s có %d Lock (tối đa %d)" % [label, locks, MAX_LOCKS_PER_BAR])

static func _check_preview(state: GameState, errors: PackedStringArray) -> void:
	var plan: SpawnPlan = state.spawn_preview
	if plan.cells.size() != plan.codes.size() or plan.cells.size() > MAX_SPAWN_PREVIEW:
		errors.append("Ô báo trước spawn không hợp lệ: %d ô, %d mã" % [plan.cells.size(), plan.codes.size()])
	for cell in plan.cells:
		if cell < 0 or cell >= BoardSpec.CELL_COUNT:
			errors.append("Ô báo trước ngoài board: %d" % cell)
