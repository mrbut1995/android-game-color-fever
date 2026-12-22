extends Control
class_name CrossArena
## View: khung Cross Arena = Board 5x5 ở giữa + 4 Border Slot bao quanh + Ghost Preview.
## Slot nằm trong cây node theo thứ tự BoardSpec.TOP, RIGHT, BOTTOM, LEFT.
##
## Scene contract
## Exports:  cell_scene (BlockCell), fire_fx_scene (FireLaneFx), park_fx_scene (ParkLaneFx), revive_debris_scene (ReviveDebris), revive_burst_scene (ReviveBurst), revive_stagger_sec, revive_wave_scene (ReviveWave), revive_row_stagger_sec, lane_stagger_sec, park_stagger_sec, palette, appear_max_cells, ghost_lane_*, enter_* + enter_progress (AnimationPlayer điều khiển)
## Emits:    park_flight_started, park_fx_finished, fire_fx_finished
## Handlers wired in scene: _on_slot_empty_cells_shown
## Subscribes in code (EventBus/Model): GameState.board_changed, GameState.slots_changed, GameActions.rejected / fire_started, FireLaneFx.finished, GestureTracker.*

## Các ô trống đã hiện xong, khối sắp bay: Dock giấu thanh cũ đi.
signal park_flight_started
## Animation Park xong (hoặc bị huỷ): Dock hiện Incoming Bar mới.
signal park_fx_finished
## Animation bắn xong (khối đã va chạm, board đã cập nhật).
signal fire_fx_finished

@export var cell_scene: PackedScene
## Animation bắn một làn (khối bay + va chạm).
@export var fire_fx_scene: PackedScene
## Độ lệch thời gian giữa các làn của cùng một thanh (giây).
@export var lane_stagger_sec: float = 0.05
## Animation Incoming Bar bay từ Dock vào Slot (mỗi khối một ParkLaneFx).
@export var park_fx_scene: PackedScene
## Độ lệch giữa các khối của thanh khi bay vào Slot (giây).
@export var park_stagger_sec: float = 0.04

@export_group("Ghost Preview (mockup NA + PA)")
@export var palette: BlockPalette
## Đường bắn của từng làn (GhostLane).
@export var ghost_lane_scene: PackedScene
## Độ dày dải (cao bằng khối), phần dải chui vào ô đích, chiều dài tối thiểu (dp).
@export var ghost_lane_thickness: float = 40.0
@export var ghost_lane_overlap: float = 2.0
@export var ghost_lane_min_length: float = 16.0
## Độ lệch thời gian giữa các làn khi hiện (giây).
@export var ghost_lane_stagger_sec: float = 0.045

@export_group("Enter (mockup JA: khung nở ra, ô rơi gợn theo đường chéo)")
@export var frame_profile: EnterProfile
@export var cell_profile: EnterProfile
## Điểm xuất phát của ô so với chỗ đứng (dp).
@export var cell_origin: Vector2 = Vector2(0.0, -26.0)
## Thời gian theo "đơn vị" (1 đơn vị = 1% vòng lặp mockup): khung nở, ô đầu bắt đầu, độ lệch mỗi bước đường chéo, thời lượng mỗi ô.
@export var frame_duration_units: float = 8.0
@export var cell_start_units: float = 4.0
@export var cell_ripple_units: float = 1.1
@export var cell_duration_units: float = 7.0
## Số ô tối đa cùng "xuất hiện" trong một lần vẽ lại; nhiều hơn (ván mới, hồi sinh) thì không chạy animation.
@export_range(1, 25) var appear_max_cells: int = 6
@export_group("Revive (quét ô viền)")
@export var revive_debris_scene: PackedScene
@export var revive_burst_scene: PackedScene
## Làn sáng vàng quét qua board khi hồi sinh sau hết giờ.
@export var revive_wave_scene: PackedScene
## Cách nhau bao lâu giữa hai hàng khi màu quay lại (theo làn sáng quét xuống).
@export_range(0.0, 0.5, 0.01) var revive_row_stagger_sec: float = 0.24
## Cách nhau bao lâu giữa hai khối ô viền liên tiếp bị hất văng (theo chiều kim đồng hồ).
@export_range(0.0, 0.2, 0.005) var revive_stagger_sec: float = 0.035
@export_group("")
## 0 = Board chưa hiện, 1 = đã ổn định; do AnimationPlayer điều khiển (Slot có enter_progress riêng).
@export var enter_progress: float = 1.0:
	set(value):
		enter_progress = value
		_apply_enter()

@onready var _frame: Control = %Frame
@onready var _board: GridContainer = %Board
@onready var _fx_layer: Control = %FxLayer
@onready var _ghost_layer: Control = %GhostLayer
@onready var _slot_views: Array[BorderSlot] = [%TopSlot, %RightSlot, %BottomSlot, %LeftSlot]

## Điểm giữa của một ô theo tỉ lệ kích thước.
const HALF: float = 0.5
## Chỉ số ô chính giữa board 5x5.
const CENTER_CELL: int = 12

## Tắt khi có popup hoặc game over.
var input_enabled: bool = true

var _state: GameState
var _actions: GameActions
var _gestures: GestureTracker
var _pressed: bool = false
## Slot đang cho Ghost Preview hiện (kéo qua ngưỡng bắn); -1 = không hiện. Slot đang kéo bản sao: -1 nếu không kéo.
var _ghost_side: int = -1
var _aim_side: int = -1
var _cells: Array[BlockCell] = []
## Trong lúc animation bắn: View vẫn hiển thị board cũ (đã bỏ khối bị va) và Slot đang bắn để trống.
## Board đã hiển thị ở lần vẽ lại trước (để biết ô nào vừa có khối mới); rỗng = chưa vẽ lần nào.
var _shown_prev: PackedInt32Array = PackedInt32Array()
var _fx_active: bool = false
var _fx_side: int = -1
var _fx_board: PackedInt32Array = PackedInt32Array()
var _fx_pending: int = 0
var _fx_is_park: bool = false
var _park_pending: bool = false
var _park_bar: PackedInt32Array = PackedInt32Array()
var _park_from: PackedVector2Array = PackedVector2Array()

func _ready() -> void:
	for i in BoardSpec.CELL_COUNT:
		var cell: BlockCell = cell_scene.instantiate() as BlockCell
		_board.add_child(cell)
		_cells.append(cell)

func bind(state: GameState, actions: GameActions) -> void:
	GameLog.info("arena", "bind (ván mới)")
	GameLog.register_dump(_log_all_slots.bind("F9"))
	_clear_fx()
	for cell in _cells:
		cell.gray = 0.0
	_shown_prev = PackedInt32Array()
	_ghost_side = -1
	_aim_side = -1
	_state = state
	_actions = actions
	_setup_gestures()
	_actions.rejected.connect(_on_actions_rejected)  # code-connect: model
	_actions.rotate_denied.connect(_on_actions_rotate_denied)  # code-connect: model
	_actions.fire_started.connect(_on_actions_fire_started)  # code-connect: model
	_actions.spawned.connect(_on_actions_spawned)  # code-connect: model
	_actions.border_swept.connect(_on_actions_border_swept)  # code-connect: model
	_actions.game_over.connect(_on_actions_game_over)  # code-connect: model
	_actions.revived.connect(_on_actions_revived)  # code-connect: model
	_state.board_changed.connect(_refresh)  # code-connect: model
	_state.slots_changed.connect(_refresh)  # code-connect: model
	_state.spawn_preview_changed.connect(_refresh_ghost)  # code-connect: model
	_refresh()

## Hình chữ nhật (toạ độ toàn cục) của Slot `side`: để màn chơi đặt hint tay đúng chỗ.
func slot_global_rect(side: int) -> Rect2:
	return _slot_views[side].get_global_rect()

func _refresh() -> void:
	_gestures.set_occupied(_occupied())
	var shown: PackedInt32Array = _fx_board if _fx_active else _state.board
	var arrived: Array[int] = _arrived_cells(shown)
	for i in BoardSpec.CELL_COUNT:
		_cells[i].set_code(shown[i])
	_shown_prev = shown.duplicate()
	if arrived.size() <= appear_max_cells:
		for i in arrived:
			_cells[i].play_appear(false)
	for side in BoardSpec.SLOT_COUNT:
		if _fx_active and side == _fx_side:
			continue
		if _state.has_bar(side):
			_slot_views[side].show_bar(_state.slots[side])
		else:
			_slot_views[side].show_empty()
		_slot_views[side].set_selected(side == _state.selected_slot)
	_refresh_ghost()

## Ô trống ở lần vẽ trước mà nay có khối (khối bắn đáp xuống, khối spawn). Không tính lúc đang animation bắn hay đang vào màn.
func _arrived_cells(shown: PackedInt32Array) -> Array[int]:
	var result: Array[int] = []
	if _shown_prev.size() != shown.size() or _fx_active or enter_progress < 1.0:
		return result
	for i in shown.size():
		if _shown_prev[i] == BlockCodes.EMPTY and shown[i] != BlockCodes.EMPTY:
			result.append(i)
	return result

## Khối spawn rơi từ trên xuống (mockup B); ô nào đã bị quét đường xoá thì bỏ qua.
func _on_actions_spawned(cells: PackedInt32Array, _codes: PackedInt32Array, _line: LineClearResult, _gained: int) -> void:
	for i in cells:
		if _state.board[i] != BlockCodes.EMPTY:
			_cells[i].play_appear(true)

## Revive quét ô viền (mockup R4): khối ô viền bị hất văng ra ngoài theo chiều kim đồng hồ, ô trong rung chấn, tâm board loé sáng.
func _on_actions_border_swept(cells: PackedInt32Array, codes: PackedInt32Array) -> void:
	if revive_debris_scene == null or revive_burst_scene == null:
		return
	var center: Vector2 = _center_in_layer(_cells[CENTER_CELL])
	var order: Array[int] = []
	for index in cells:
		order.append(index)
	order.sort_custom(func(a: int, b: int) -> bool: return _clockwise_rank(a) < _clockwise_rank(b))
	var step: int = 0
	for index in order:
		var node: ReviveDebris = revive_debris_scene.instantiate() as ReviveDebris
		_fx_layer.add_child(node)
		var at: Vector2 = _center_in_layer(_cells[index])
		var spin_sign: float = 1.0 if step % 2 == 0 else -1.0
		node.setup(codes[cells.find(index)], at, _cells[index].size, at - center, spin_sign)
		node.play(float(step) * revive_stagger_sec)
		step += 1
	var burst: ReviveBurst = revive_burst_scene.instantiate() as ReviveBurst
	_fx_layer.add_child(burst)
	burst.position = center
	burst.play()
	for i in BoardSpec.CELL_COUNT:
		if _state.board[i] != BlockCodes.EMPTY:
			_cells[i].play_quake()

## Hết giờ: board xám lại như đứng hình (chờ popup Revive / Game Over).
func _on_actions_game_over(reason: GameActions.Reason) -> void:
	if reason != GameActions.Reason.TIME_UP:
		return
	for cell in _cells:
		cell.play_gray_on()

## Hồi sinh sau hết giờ (mockup V1): làn sáng vàng quét xuống, màu quay lại từng hàng theo làn sáng.
func _on_actions_revived(reason: GameActions.Reason) -> void:
	if reason != GameActions.Reason.TIME_UP:
		return
	if revive_wave_scene != null:
		var wave: ReviveWave = revive_wave_scene.instantiate() as ReviveWave
		_fx_layer.add_child(wave)
		var first: Control = _cells[0]
		var last: Control = _cells[BoardSpec.CELL_COUNT - 1]
		var top_left: Vector2 = _center_in_layer(first) - first.size * HALF
		var bottom_right: Vector2 = _center_in_layer(last) + last.size * HALF
		wave.play(Rect2(top_left, bottom_right - top_left))
	for i in BoardSpec.CELL_COUNT:
		_cells[i].play_uncolor(float(i / BoardSpec.GRID_SIZE) * revive_row_stagger_sec)

## Thứ tự đi vòng ô viền theo chiều kim đồng hồ, bắt đầu từ góc trên trái.
func _clockwise_rank(index: int) -> int:
	var last: int = BoardSpec.GRID_SIZE - 1
	var row: int = index / BoardSpec.GRID_SIZE
	var col: int = index % BoardSpec.GRID_SIZE
	if row == 0:
		return col
	if col == last:
		return last + row
	if row == last:
		return last * 2 + (last - col)
	return last * 3 + (last - row)

## Tổng thời gian (đơn vị) của phần khung + ô Board.
func _enter_span_units() -> float:
	var diagonal: float = float((BoardSpec.GRID_SIZE - 1) * 2)
	return maxf(frame_duration_units, cell_start_units + diagonal * cell_ripple_units + cell_duration_units)

func _apply_enter() -> void:
	if not is_node_ready() or _cells.is_empty() or frame_profile == null or cell_profile == null:
		return
	var units: float = enter_progress * _enter_span_units()
	var frame_progress: float = clampf(units / frame_duration_units, 0.0, 1.0)
	_frame.pivot_offset = _frame.size * HALF
	_frame.scale = frame_profile.scale_at(frame_progress)
	_frame.modulate.a = frame_profile.alpha_at(frame_progress)
	for i in _cells.size():
		var ripple: float = float(i / BoardSpec.GRID_SIZE + i % BoardSpec.GRID_SIZE) * cell_ripple_units
		var progress: float = clampf((units - cell_start_units - ripple) / cell_duration_units, 0.0, 1.0)
		_cells[i].set_enter_pose(cell_origin * cell_profile.offset_at(progress), cell_profile.scale_at(progress), cell_profile.alpha_at(progress))

func _refresh_ghost() -> void:
	for lane in _ghost_layer.get_children():
		lane.queue_free()
	var side: int = _ghost_side
	var map: GhostMap = GhostMap.new()
	if side >= 0 and not _fx_active and _state.has_bar(side):
		map = GhostPreview.build(_state.board, side, _state.slots[side])
	else:
		side = -1
	for i in BoardSpec.CELL_COUNT:
		_cells[i].set_ghost(map.kinds[i] as GhostMap.Kind, map.colors[i])
	_show_spawn_preview(map)
	_sync_blocked_lanes(side, map)
	if side >= 0:
		_spawn_ghost_lanes(side, map)

## Ô báo trước spawn: khối mờ đúng màu sẽ xuất hiện (chỉ ở ô trống chưa có Ghost Preview).
func _show_spawn_preview(map: GhostMap) -> void:
	var plan: SpawnPlan = _state.spawn_preview
	for j in plan.cells.size():
		var cell: int = plan.cells[j]
		if _state.board[cell] == BlockCodes.EMPTY and map.kinds[cell] == GhostMap.Kind.NONE:
			_cells[cell].set_ghost(GhostMap.Kind.LANDING, plan.codes[j])

## Khối bắn của làn bị chặn (WARN ngay ô đầu) hiện đỏ + ký hiệu cấm trên bản sao đang kéo.
func _sync_blocked_lanes(side: int, map: GhostMap) -> void:
	if _aim_side < 0:
		return
	for lane in BoardSpec.BAR_SIZE:
		var blocked: bool = side == _aim_side and map.kinds[LaneRules.board_index(side, lane, 0)] == GhostMap.Kind.WARN
		_slot_views[_aim_side].set_lane_blocked(lane, blocked)

## Mỗi làn có khối: một dải từ mép Slot tới mép ô đích (ô đáp, ô bị phá hoặc ô đổi màu). Làn bị chặn ngay từ đầu không có dải.
func _spawn_ghost_lanes(side: int, map: GhostMap) -> void:
	var slot: BorderSlot = _slot_views[side]
	var inward: Vector2 = -slot.enter_direction
	var half_cell: Vector2 = inward * (_cells[0].size.x * HALF)
	for lane in BoardSpec.BAR_SIZE:
		var code: int = _state.slots[side][lane]
		var end_depth: int = _ghost_end_depth(side, lane, map)
		if not BlockCodes.is_shootable(code) or end_depth < 0:
			continue
		var start: Vector2 = _center_in(_ghost_layer, slot.cell_at(lane)) + half_cell
		var stop: Vector2 = _center_in(_ghost_layer, _cells[LaneRules.board_index(side, lane, end_depth)]) - half_cell + inward * ghost_lane_overlap
		var node: GhostLane = ghost_lane_scene.instantiate() as GhostLane
		_ghost_layer.add_child(node)
		node.setup(maxf(ghost_lane_min_length, (stop - start).dot(inward)), ghost_lane_thickness, palette.path_color_for(code))
		node.rotation = inward.angle()
		node.position = start - node.pivot_offset
		node.play(float(lane) * ghost_lane_stagger_sec)

## Độ sâu của ô đích trên làn (ô đáp / ô bị phá / ô đổi màu); -1 nếu làn bị chặn ngay từ đầu.
func _ghost_end_depth(side: int, lane: int, map: GhostMap) -> int:
	for depth in BoardSpec.GRID_SIZE:
		var kind: GhostMap.Kind = map.kinds[LaneRules.board_index(side, lane, depth)] as GhostMap.Kind
		if kind == GhostMap.Kind.WARN:
			return -1
		if kind != GhostMap.Kind.BEAM and kind != GhostMap.Kind.NONE:
			return depth
	return -1

func _setup_gestures() -> void:
	_gestures = GestureTracker.new()
	_pressed = false
	var slot_rects: Array[Rect2] = []
	for view in _slot_views:
		slot_rects.append(Rect2(view.position, view.size))
	var board_rect: Rect2 = Rect2(_board.position, _board.size)
	_gestures.setup(_state.config, board_rect, slot_rects)
	_gestures.park_requested.connect(_on_gestures_park_requested)  # code-connect: model
	_gestures.select_toggled.connect(_on_gestures_select_toggled)  # code-connect: model
	_gestures.rotated.connect(_on_gestures_rotated)  # code-connect: model
	_gestures.aim_started.connect(_on_gestures_aim_started)  # code-connect: model
	_gestures.fire_requested.connect(_on_gestures_fire_requested)  # code-connect: model
	_gestures.aim_cancelled.connect(_on_gestures_aim_cancelled)  # code-connect: model
	_gestures.aim_moved.connect(_on_gestures_aim_moved)  # code-connect: model
	_gestures.ghost_changed.connect(_on_gestures_ghost_changed)  # code-connect: model

func _occupied() -> Array[bool]:
	var result: Array[bool] = []
	for side in BoardSpec.SLOT_COUNT:
		result.append(_state.has_bar(side))
	return result

func _input(event: InputEvent) -> void:
	if _state == null or _gestures == null:
		return
	if not input_enabled:
		if _pressed:
			_pressed = false
			_gestures.cancel()
			_actions.set_aiming(false)
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button: InputEventMouseButton = event as InputEventMouseButton
		if button.pressed:
			_pressed = true
			_gestures.press(get_local_mouse_position(), Time.get_ticks_msec())
		elif _pressed:
			_pressed = false
			_gestures.release(get_local_mouse_position(), Time.get_ticks_msec())
	elif event is InputEventMouseMotion and _pressed:
		_gestures.drag(get_local_mouse_position())

func _on_gestures_park_requested(side: int) -> void:
	GameLog.info("gesture", "park_requested side=%d" % side)
	_actions.park(side)

func _on_gestures_select_toggled(side: int) -> void:
	GameLog.info("gesture", "select_toggled side=%d (đang chọn=%d)" % [side, _state.selected_slot])
	_log_slots_later("sau select_toggled")
	_actions.toggle_select(side)

func _on_gestures_rotated(side: int, steps: int) -> void:
	GameLog.info("gesture", "rotated side=%d steps=%d" % [side, steps])
	var applied: int = _actions.rotate(side, steps)
	if applied != 0:
		_slot_views[side].play_rotate(applied)

func _on_gestures_aim_started(side: int) -> void:
	GameLog.info("gesture", "aim_started side=%d" % side)
	_actions.set_aiming(true)
	_state.select_slot(side)

func _on_gestures_fire_requested(side: int) -> void:
	GameLog.info("gesture", "fire_requested side=%d" % side)
	_end_aim_view(side)
	_actions.set_aiming(false)
	_actions.fire(side)

func _on_gestures_aim_cancelled(side: int) -> void:
	_end_aim_view(side)
	_actions.set_aiming(false)
	_actions.cancel_aim()

## Bản sao bám theo ngón tay dọc hướng vào Board (không lùi quá chỗ Slot).
func _on_gestures_aim_moved(side: int, offset: Vector2) -> void:
	var slot: BorderSlot = _slot_views[side]
	if not slot.is_dragging():
		slot.begin_drag()
	_aim_side = side
	var inward: Vector2 = -slot.enter_direction
	slot.drag_to(inward * maxf(0.0, offset.dot(inward)))

func _on_gestures_ghost_changed(side: int, is_shown: bool) -> void:
	_ghost_side = side if is_shown else -1
	_refresh_ghost()

func _end_aim_view(side: int) -> void:
	GameLog.info("gesture", "kết thúc ngắm side=%d" % side)
	_slot_views[side].end_drag()
	_aim_side = -1
	_ghost_side = -1
	_refresh_ghost()

## Xoay bị cấm (hết Rotation hoặc Lock chạm mép): thanh rung nhẹ, không tốn đoạn.
func _on_actions_rotate_denied(side: int) -> void:
	GameLog.info("action", "rotate_denied side=%d (còn %d đoạn)" % [side, _state.rotation_left])
	_slot_views[side].shake()

func _on_actions_rejected(side: int) -> void:
	GameLog.warn("action", "rejected side=%d" % side)
	_log_slots_later("sau rejected")
	_slot_views[side].shake()

## Bắt đầu animation bắn: board cũ + từng khối bay ra từ Slot. Logic đã áp dụng ngay, View chỉ trễ lại cho tới khi animation xong.
func _on_actions_fire_started(side: int, _bar: PackedInt32Array, board_before: PackedInt32Array, result: FireResult) -> void:
	GameLog.info("action", "fire_started side=%d lanes=%d" % [side, result.lanes.size()])
	_clear_fx()
	_fx_active = true
	_fx_side = side
	_fx_is_park = false
	_fx_board = board_before.duplicate()
	for fx in result.lanes:
		if fx.target_depth >= 0:
			_fx_board[LaneRules.board_index(side, fx.lane, fx.target_depth)] = BlockCodes.EMPTY
	for fx in result.lanes:
		_spawn_lane_fx(side, fx)
	_refresh()
	_slot_views[side].play_release()
	if _fx_pending == 0:
		_end_fx()

func _spawn_lane_fx(side: int, fx: LaneFx) -> void:
	var node: FireLaneFx = fire_fx_scene.instantiate() as FireLaneFx
	_fx_layer.add_child(node)
	var start: Vector2 = _center_in_layer(_slot_views[side].cell_at(fx.lane))
	var stop: Vector2 = _center_in_layer(_cells[LaneRules.board_index(side, fx.lane, fx.stop_depth)])
	var target: Vector2 = stop
	if fx.target_depth >= 0:
		target = _center_in_layer(_cells[LaneRules.board_index(side, fx.lane, fx.target_depth)])
	node.setup(fx, start, stop, target, _cells[0].size)
	node.finished.connect(_on_lane_fx_finished)  # code-connect: model
	_fx_pending += 1
	node.play(float(fx.lane) * lane_stagger_sec)

func _center_in_layer(cell: Control) -> Vector2:
	return _center_in(_fx_layer, cell)

func _center_in(layer: Control, cell: Control) -> Vector2:
	var to_layer: Transform2D = layer.get_global_transform().affine_inverse()
	return to_layer * (cell.get_global_transform() * (cell.size * HALF))

func _on_lane_fx_finished() -> void:
	_fx_pending -= 1
	if _fx_pending <= 0:
		_end_fx()

func _end_fx() -> void:
	GameLog.info("action", "fx kết thúc (park=%s)" % str(_fx_is_park))
	var was_fire: bool = _fx_active and not _fx_is_park
	_clear_fx()
	if _state != null:
		_refresh()
	if was_fire:
		fire_fx_finished.emit()

func _clear_fx() -> void:
	var was_park: bool = _fx_is_park
	_fx_is_park = false
	_park_pending = false
	_fx_active = false
	_fx_side = -1
	_fx_pending = 0
	for child in _fx_layer.get_children():
		child.queue_free()
	if was_park:
		park_fx_finished.emit()

## Park: các ô trống của Slot hiện ra trước, rồi Incoming Bar mới bay từ Dock (toạ độ global từng ô) vào. Gọi ngay khi GameActions.park_started phát.
func play_park_fx(side: int, bar: PackedInt32Array, dock_centers: PackedVector2Array) -> void:
	GameLog.info("action", "park side=%d bar=%s" % [side, str(bar)])
	_clear_fx()
	_fx_active = true
	_fx_side = side
	_fx_is_park = true
	_fx_board = _state.board.duplicate()
	_park_pending = true
	_park_bar = bar.duplicate()
	_park_from = dock_centers
	_refresh()
	_slot_views[side].play_show_empty()

func _on_slot_empty_cells_shown() -> void:
	GameLog.info("action", "park: ô trống đã hiện (pending=%s)" % str(_park_pending))
	if not (_fx_active and _fx_is_park and _park_pending):
		return
	_park_pending = false
	park_flight_started.emit()
	var to_layer: Transform2D = _fx_layer.get_global_transform().affine_inverse()
	for i in BoardSpec.BAR_SIZE:
		if not BlockCodes.is_shootable(_park_bar[i]):
			continue
		var node: ParkLaneFx = park_fx_scene.instantiate() as ParkLaneFx
		_fx_layer.add_child(node)
		var stop: Vector2 = _center_in_layer(_slot_views[_fx_side].cell_at(i))
		node.setup(_park_bar[i], to_layer * _park_from[i], stop, _cells[0].size)
		node.finished.connect(_on_lane_fx_finished)  # code-connect: model
		_fx_pending += 1
		node.play(float(BoardSpec.BAR_SIZE - 1 - i) * park_stagger_sec)
	if _fx_pending == 0:
		_end_fx()

## Ghi trạng thái cả 4 Slot vào log.
func _log_all_slots(reason: String) -> void:
	for view in _slot_views:
		view.log_state(reason)

## Chụp trạng thái ở khung hình kế tiếp: lúc đó các animation/Container đã cập nhật xong.
func _log_slots_later(reason: String) -> void:
	await get_tree().process_frame
	_log_all_slots(reason)
