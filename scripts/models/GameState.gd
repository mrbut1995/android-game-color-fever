extends RefCounted
class_name GameState
## Model trạng thái ván chơi: board, 4 Border Slot, Incoming Bar, điểm, streak, đồng hồ lượt.
## View chỉ đọc các trường này và lắng nghe signal.

signal board_changed
signal slots_changed
signal dock_changed
signal hud_changed
signal time_changed(ratio: float)
signal time_ran_out
## Số đoạn Rotation còn lại đổi.
signal rotation_changed(left: int)
## Ô báo trước spawn đổi (thêm / dọn).
signal spawn_preview_changed

var config: GameConfig
var board: PackedInt32Array = PackedInt32Array()
## 4 phần tử theo BoardSpec.TOP..LEFT; mảng rỗng = Slot trống.
var slots: Array[PackedInt32Array] = []
var dock: PackedInt32Array = PackedInt32Array()
## Slot đang SELECTED, -1 nếu không có.
var selected_slot: int = -1
var score: int = 0
var streak: int = 0
var fire_turn: int = 1
## Số đoạn Rotation còn lại (dùng chung 4 Slot).
var rotation_left: int = 0
## Ô báo trước spawn (hiện mờ trên board, chưa phải khối thật).
var spawn_preview: SpawnPlan = SpawnPlan.new()
## Số đường xoá do khối spawn tạo ra trong ván.
var spawn_lines: int = 0
## Thống kê ván để hiển thị ở popup tổng kết.
var best_streak: int = 0
var lines_cleared: int = 0
var time_total: float = 0.0
var time_left: float = 0.0
var clock_running: bool = false
## Đã bắt đầu chạy đồng hồ ít nhất một lần trong ván này.
var clock_started: bool = false

func _init(p_config: GameConfig) -> void:
	config = p_config
	board.resize(BoardSpec.CELL_COUNT)
	dock.resize(BoardSpec.BAR_SIZE)
	for i in BoardSpec.SLOT_COUNT:
		slots.append(PackedInt32Array())
	rotation_left = config.rotation_max
	refill_time(0.0)

func set_board(cells: PackedInt32Array) -> void:
	assert(cells.size() == BoardSpec.CELL_COUNT, "board phải có 25 ô")
	board = cells.duplicate()
	board_changed.emit()

func set_slot(side: int, bar: PackedInt32Array) -> void:
	assert(bar.size() == BoardSpec.BAR_SIZE, "thanh phải có 5 ô")
	slots[side] = bar.duplicate()
	slots_changed.emit()

func clear_slot(side: int) -> void:
	slots[side] = PackedInt32Array()
	if selected_slot == side:
		selected_slot = -1
	slots_changed.emit()

func has_bar(side: int) -> bool:
	return not slots[side].is_empty()

func all_slots_full() -> bool:
	for side in BoardSpec.SLOT_COUNT:
		if not has_bar(side):
			return false
	return true

## Chọn Slot (-1 để bỏ chọn). Chỉ chọn được Slot đang có thanh.
func select_slot(side: int) -> void:
	selected_slot = side if side >= 0 and has_bar(side) else -1
	slots_changed.emit()

func set_dock(bar: PackedInt32Array) -> void:
	assert(bar.size() == BoardSpec.BAR_SIZE, "thanh phải có 5 ô")
	dock = bar.duplicate()
	dock_changed.emit()

func set_progress(p_score: int, p_streak: int, p_fire_turn: int) -> void:
	score = p_score
	streak = p_streak
	fire_turn = p_fire_turn
	hud_changed.emit()

## Hệ số nhân điểm = 1 + step x min(streak, cap).
func multiplier() -> float:
	return 1.0 + config.streak_step * float(mini(streak, config.streak_cap))

## Số lượt đã bắn.
func turns_played() -> int:
	return fire_turn - 1

## Hệ số nhân cao nhất đạt được trong ván.
func best_multiplier() -> float:
	return 1.0 + config.streak_step * float(mini(best_streak, config.streak_cap))

func time_ratio() -> float:
	if time_total <= 0.0:
		return 0.0
	return clampf(time_left / time_total, 0.0, 1.0)

## Nạp lại đồng hồ cho lượt `fire_turn` hiện tại (cộng thêm `bonus_sec`).
func refill_time(bonus_sec: float) -> void:
	time_total = TurnTimer.refill(config, fire_turn, bonus_sec)
	time_left = time_total
	time_changed.emit(time_ratio())

## Đồng hồ chỉ chạy sau khi đặt thanh đầu tiên (GDD 1.3 mục 6.1).
func start_clock() -> void:
	clock_running = true
	clock_started = true

func advance_time(delta: float) -> void:
	if not clock_running:
		return
	time_left = maxf(0.0, time_left - delta)
	time_changed.emit(time_ratio())
	if time_left <= 0.0:
		clock_running = false
		time_ran_out.emit()

## Trừ `amount` đoạn Rotation (không xuống dưới 0).
func spend_rotation(amount: int) -> void:
	rotation_left = maxi(0, rotation_left - amount)
	rotation_changed.emit(rotation_left)

## Nạp thêm `amount` đoạn Rotation (không vượt `rotation_max`).
func refill_rotation(amount: int) -> void:
	rotation_left = mini(config.rotation_max, rotation_left + amount)
	rotation_changed.emit(rotation_left)

## Đảm bảo Rotation tối thiểu `floor_value` đoạn (không vượt `rotation_max`).
func ensure_rotation_floor(floor_value: int) -> void:
	var target: int = mini(config.rotation_max, floor_value)
	if rotation_left < target:
		rotation_left = target
		rotation_changed.emit(rotation_left)

func reset_rotation() -> void:
	rotation_left = config.rotation_max
	rotation_changed.emit(rotation_left)

func set_spawn_preview(plan: SpawnPlan) -> void:
	spawn_preview = plan
	spawn_preview_changed.emit()

func clear_spawn_preview() -> void:
	if spawn_preview.is_empty():
		return
	spawn_preview = SpawnPlan.new()
	spawn_preview_changed.emit()

## Số giây còn lại (làm tròn lên) để hiển thị đồng hồ số.
func seconds_left() -> int:
	return ceili(time_left)
