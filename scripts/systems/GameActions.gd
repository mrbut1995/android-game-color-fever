extends RefCounted
class_name GameActions
## Luật một lượt chơi: Park, chọn Slot, xoay, bắn, game over, hồi sinh (GDD 1.3 mục 5, 6, 8, 9).
## Chỉ thao tác trên GameState; View/Input gọi vào đây và lắng nghe signal.

## Phát ngay trước khi áp kết quả bắn: View còn thấy board/thanh cũ để dựng animation.
signal fire_started(side: int, bar: PackedInt32Array, board_before: PackedInt32Array, result: FireResult)
## Phát ngay trước khi Incoming Bar vào Slot: View còn thấy Dock cũ để dựng animation.
signal park_started(side: int, bar: PackedInt32Array)
signal fired(side: int, result: FireResult, line: LineClearResult, gained: int)
signal rejected(side: int)
## Người chơi xoay thanh của Slot (steps khác 0).
signal rotated(side: int, steps: int)
## Xoay bị cấm (hết đoạn Rotation hoặc Lock chạm mép): View rung nhẹ, không tốn đoạn.
signal rotate_denied(side: int)
## Khối spawn vừa xuất hiện trên board (`cells`/`codes` là kế hoạch báo trước; ô đã có khối bị bỏ qua). `line` là đường do spawn tạo ra.
## Revive quét ô viền: chỉ số ô và mã khối đã bị xoá (để View vẽ khối bay ra ngoài).
signal border_swept(cells: PackedInt32Array, codes: PackedInt32Array)
## Hồi sinh xong; `reason` là lý do thua trước đó (để View chọn animation).
signal revived(reason: Reason)
signal spawned(cells: PackedInt32Array, codes: PackedInt32Array, line: LineClearResult, gained: int)
## Board vừa được xoá sạch (chỉ còn Đen): `cells`/`codes` là 4 khối mới đặt lên board.
signal board_cleared(cells: PackedInt32Array, codes: PackedInt32Array)
signal game_over(reason: Reason)

enum Reason { TIME_UP, DEADLOCK }

var state: GameState
var is_over: bool = false
var last_reason: Reason = Reason.TIME_UP
var revives_used: int = 0
## Số liệu ván này (thành tựu).
var stats: RunStats = RunStats.new()
var _config: GameConfig
var _rng: RandomNumberGenerator
var _aiming: bool = false
var _coyote_left: float = -1.0
var _countdown_left: float = 0.0

func _init(p_state: GameState, p_rng: RandomNumberGenerator) -> void:
	state = p_state
	_config = p_state.config
	_rng = p_rng
	state.time_ran_out.connect(_on_time_ran_out)  # code-connect: model

## Gọi mỗi frame: chạy đồng hồ lượt và ân hạn Coyote.
func tick(delta: float) -> void:
	if is_over:
		return
	if _countdown_left > 0.0:
		_countdown_left -= delta
		if _countdown_left <= 0.0:
			state.start_clock()
		return
	state.advance_time(delta)
	stats.add_time(delta)
	if _coyote_left >= 0.0:
		_coyote_left -= delta
		if _coyote_left < 0.0:
			_end(Reason.TIME_UP)

## View báo đang giữ tay nhắm bắn (AIM_AND_FIRE / QUICK_FIRE) để áp Coyote Time.
func set_aiming(aiming: bool) -> void:
	_aiming = aiming

## Đặt Incoming Bar vào Slot trống, chọn Slot, sinh thanh mới. Trả về false nếu không đặt được.
func park(side: int) -> bool:
	if is_over or state.has_bar(side):
		return false
	park_started.emit(side, state.dock.duplicate())
	state.set_slot(side, state.dock)
	state.set_dock(BarGenerator.generate(_config, state.fire_turn, _black_in_play(), _rng))
	state.select_slot(side)
	if not state.clock_started:
		state.start_clock()
	_check_deadlock()
	return true

func toggle_select(side: int) -> void:
	if is_over or not state.has_bar(side):
		return
	state.select_slot(-1 if state.selected_slot == side else side)

## Xoay thanh của Slot (không bắn), từng nấc một. Mỗi nấc trừ Rotation; dừng khi hết đoạn hoặc Lock chạm mép.
## Trả về số nấc đã xoay (mang dấu của `steps`), 0 nếu bị cấm hoàn toàn.
func rotate(side: int, steps: int) -> int:
	if is_over or not state.has_bar(side) or steps == 0:
		return 0
	var direction: int = 1 if steps > 0 else -1
	var bar: PackedInt32Array = state.slots[side]
	var applied: int = 0
	for i in absi(steps):
		if state.rotation_left < _config.rotation_cost_per_step or not RotationRules.can_step(bar, direction):
			break
		bar = RotationRules.step(bar, direction)
		state.spend_rotation(_config.rotation_cost_per_step)
		applied += 1
	if applied == 0:
		rotate_denied.emit(side)
		return 0
	state.set_slot(side, bar)
	# Quẹt xoay một thanh thì thanh đó thành thanh đang chọn.
	if state.selected_slot != side:
		state.select_slot(side)
	stats.on_rotated(applied)
	rotated.emit(side, applied * direction)
	_check_deadlock()
	return applied * direction

## Bắn Slot. Trả về false nếu bị Reject (tràn viền) hoặc không bắn được.
func fire(side: int) -> bool:
	if is_over or not state.has_bar(side):
		return false
	var result: FireResult = FireResolver.resolve(_config, state.board, side, state.slots[side])
	if result.rejected:
		state.select_slot(side)
		rejected.emit(side)
		if _coyote_left >= 0.0:
			_end(Reason.TIME_UP)
		return false
	fire_started.emit(side, state.slots[side].duplicate(), state.board.duplicate(), result)
	_coyote_left = -1.0
	state.set_board(result.board)
	state.clear_slot(side)
	var line: LineClearResult = LineClear.scan(_config, state.board)
	if not line.cleared.is_empty():
		state.set_board(LineClear.apply(state.board, line))
	var perfect: bool = result.is_perfect()
	var base: int = result.hit_score + line.bonus
	if perfect:
		base += _config.score_perfect_per_block * result.color_blocks
	var scored: bool = result.hits > 0 or line.lines > 0
	var new_streak: int = state.streak + 1 if scored else 0
	var swept_clean: bool = BoardClear.is_clear(state.board)
	if swept_clean:
		base += _config.board_clear_bonus
		new_streak += _config.board_clear_streak
	state.streak = new_streak
	state.best_streak = maxi(state.best_streak, new_streak)
	state.lines_cleared += line.lines
	var gained: int = roundi(float(base) * state.multiplier())
	var bonus_sec: float = _config.perfect_sec_per_block * float(result.color_blocks) if perfect else 0.0
	state.set_progress(state.score + gained, new_streak, state.fire_turn + 1)
	state.refill_time(bonus_sec)
	state.refill_rotation(_rotation_refill(result))
	state.ensure_rotation_floor(_config.rotation_floor_after_shot)
	if not state.clock_running:
		state.start_clock()
	stats.on_fired(result, line, state.board)
	if swept_clean:
		_refill_cleared_board()
	stats.score = state.score
	stats.best_streak = state.best_streak
	fired.emit(side, result, line, gained)
	_process_spawn()
	_check_deadlock()
	return true

## Huỷ nhắm bắn (kéo trả về). Đang trong Coyote thì thua.
func cancel_aim() -> void:
	if _coyote_left >= 0.0:
		_end(Reason.TIME_UP)

## Hồi sinh (Revive). Giữ điểm, reset streak, nạp lại đồng hồ rồi đếm ngược 3-2-1 mới chạy.
func revive() -> bool:
	if not can_revive():
		return false
	revives_used += 1
	stats.on_revived(state.score)
	is_over = false
	_coyote_left = -1.0
	if last_reason == Reason.DEADLOCK:
		_border_sweep()
	state.set_progress(state.score, 0, state.fire_turn)
	state.refill_time(0.0)
	state.reset_rotation()
	state.clear_spawn_preview()
	_countdown_left = _config.revive_countdown_sec
	revived.emit(last_reason)
	return true

func can_revive() -> bool:
	return is_over and revives_used < _config.revive_max_per_run

## Giây đếm ngược còn lại sau Revive (0 = đồng hồ đang chạy hoặc chưa hồi sinh).
func countdown_left() -> float:
	return maxf(0.0, _countdown_left)

## Xoá 16 ô viền ngoài của board, giữ lõi 3x3 và giới hạn ô Đen ở lõi (GDD 1.3 mục 9).
func _border_sweep() -> void:
	var cells: PackedInt32Array = state.board.duplicate()
	var last: int = BoardSpec.GRID_SIZE - 1
	var core_blacks: Array[int] = []
	for i in BoardSpec.CELL_COUNT:
		var row: int = i / BoardSpec.GRID_SIZE
		var col: int = i % BoardSpec.GRID_SIZE
		if row == 0 or row == last or col == 0 or col == last:
			cells[i] = BlockCodes.EMPTY
		elif cells[i] == BlockCodes.BLACK:
			core_blacks.append(i)
	while core_blacks.size() > _config.revive_core_max_black:
		var pick: int = _rng.randi_range(0, core_blacks.size() - 1)
		cells[core_blacks[pick]] = BlockCodes.EMPTY
		core_blacks.remove_at(pick)
	var swept: PackedInt32Array = PackedInt32Array()
	var swept_codes: PackedInt32Array = PackedInt32Array()
	for i in BoardSpec.CELL_COUNT:
		if state.board[i] != BlockCodes.EMPTY and cells[i] == BlockCodes.EMPTY:
			swept.append(i)
			swept_codes.append(state.board[i])
	state.set_board(cells)
	border_swept.emit(swept, swept_codes)

## true nếu Slot có ít nhất một trạng thái xoay còn tới được (theo Rotation và Lock) mà bắn được.
func has_valid_shot(side: int) -> bool:
	for bar in RotationRules.reachable(state.slots[side], state.rotation_left, _config.rotation_cost_per_step):
		if not FireResolver.resolve(_config, state.board, side, bar).rejected:
			return true
	return false

func is_deadlocked() -> bool:
	if not state.all_slots_full():
		return false
	for side in BoardSpec.SLOT_COUNT:
		if has_valid_shot(side):
			return false
	return true

## Số đoạn Rotation nạp sau một cú bắn được chấp nhận: nạp cố định + theo số khối bị phá (có trần mỗi cú).
func _rotation_refill(result: FireResult) -> int:
	var from_destroyed: int = mini(_config.rotation_refill_cap_per_shot, result.destroyed * _config.rotation_refill_per_destroyed_block)
	return _config.rotation_refill_per_shot + from_destroyed

## Cuối cú bắn được chấp nhận: spawn các ô đã báo trước (nếu tới lượt), rồi báo trước đợt kế.
func _process_spawn() -> void:
	var t: int = state.turns_played()
	var stage: StageDefinition = _config.stage_for(state.fire_turn)
	if not state.spawn_preview.is_empty():
		if stage.spawn_every_n <= 0:
			state.clear_spawn_preview()
		elif SpawnRules.is_spawn_turn(stage, t):
			_apply_spawn()
	if state.spawn_preview.is_empty() and SpawnRules.is_preview_turn(stage, t):
		var plan: SpawnPlan = SpawnRules.plan(_config, stage, state.board, _black_in_play(), _rng)
		if not plan.is_empty():
			state.set_spawn_preview(plan)

## Đặt khối spawn lên board, quét đường: đường do spawn xoá được cộng thưởng và streak +1.
func _apply_spawn() -> void:
	var pending: SpawnPlan = state.spawn_preview
	state.clear_spawn_preview()
	var placed: PackedInt32Array = SpawnRules.apply(_config, state.board, pending)
	if placed == state.board:
		return
	state.set_board(placed)
	var line: LineClearResult = LineClear.scan(_config, state.board)
	var gained: int = 0
	if not line.cleared.is_empty():
		state.set_board(LineClear.apply(state.board, line))
		var swept_clean: bool = BoardClear.is_clear(state.board)
		var new_streak: int = state.streak + 1
		var base: int = line.bonus
		if swept_clean:
			new_streak += _config.board_clear_streak
			base += _config.board_clear_bonus
		state.streak = new_streak
		state.best_streak = maxi(state.best_streak, new_streak)
		gained = roundi(float(base) * state.multiplier())
		state.spawn_lines += line.lines
		stats.spawn_lines += line.lines
		stats.best_streak = state.best_streak
		state.set_progress(state.score + gained, new_streak, state.fire_turn)
		stats.score = state.score
		if swept_clean:
			stats.board_cleared = true
			_refill_cleared_board()
	spawned.emit(pending.cells, pending.codes, line, gained)

## Xoá sạch board: đặt lại `board_clear_count` khối cơ bản mới (Đen giữ nguyên) và báo View.
func _refill_cleared_board() -> void:
	var plan: SpawnPlan = BoardClear.plan(_config, _config.stage_for(state.fire_turn), state.board, _rng)
	state.set_board(BoardClear.place(state.board, plan))
	board_cleared.emit(plan.cells, plan.codes)

func _check_deadlock() -> void:
	if not is_over and is_deadlocked():
		_end(Reason.DEADLOCK)

func _on_time_ran_out() -> void:
	if is_over:
		return
	if _aiming and _config.aim_coyote_sec > 0.0:
		_coyote_left = _config.aim_coyote_sec
	else:
		_end(Reason.TIME_UP)

func _end(reason: Reason) -> void:
	is_over = true
	_coyote_left = -1.0
	_aiming = false
	last_reason = reason
	state.clock_running = false
	game_over.emit(reason)

func _black_in_play() -> int:
	var count: int = 0
	for code in state.board:
		if code == BlockCodes.BLACK:
			count += 1
	for side in BoardSpec.SLOT_COUNT:
		for code in state.slots[side]:
			if code == BlockCodes.BLACK:
				count += 1
	return count
