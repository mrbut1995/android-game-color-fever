extends Control
class_name BorderSlot
## View: một Border Slot (1x5) kiểu mockup BAR-H: các khối nằm trong một thẻ trắng bo tròn có mũi nhọn chỉ về Board. Ba trạng thái: trống (thẻ + 5 ô trống), có thanh, đang SELECTED (thẻ hồng, viền hồng đậm).
##
## Scene contract
## Exports:  cell_scene (BlockCell), vertical (Slot trái/phải xếp dọc), card_padding, notch_texture, notch_selected_texture, reveal_*, cells_reveal, enter_* + enter_progress, rotate_profile + rotate_progress (AnimationPlayer điều khiển), drag_* (bản sao khi kéo)
## Emits:    empty_cells_shown
## Handlers wired in scene: _on_animation_controller_animation_finished, _on_resized, _settle_rotate
## Subscribes in code (EventBus/Model): (none)

## Phát khi animation hiện các ô trống xong (Incoming Bar bắt đầu bay vào).
signal empty_cells_shown

## Điểm giữa theo tỉ lệ neo.
const HALF: float = 0.5
## Mũi nhọn: kích thước (dp) và phần chồng lên viền thẻ (dp) để che đường viền chỗ nối.
const NOTCH_SIZE: Vector2 = Vector2(24.0, 11.0)
const NOTCH_OVERLAP: float = 3.0
## Sau chừng này giây kể từ lúc xoay mà animation đã dừng thì ép kết thúc xoay.
const ROTATE_SETTLE_SEC: float = 0.4
## Độ nhanh hiện alpha của ô so với tiến độ.
const REVEAL_ALPHA_GAIN: float = 2.0

@export var cell_scene: PackedScene
@export var vertical: bool = false
## Thẻ nhô ra quanh hàng ô bao nhiêu dp (mọi phía).
@export var card_padding: float = 4.0
## Mũi nhọn của thẻ (bình thường / khi chọn); mũi hướng về Board (ngược `enter_direction`).
@export var notch_texture: Texture2D
@export var notch_selected_texture: Texture2D
@export_group("Reveal ô trống")
## Độ lệch giữa các ô khi hiện/ẩn (tỉ lệ của tiến độ).
@export var reveal_stagger: float = 0.12
@export var reveal_min_scale: float = 0.4
@export var reveal_overshoot: float = 0.15
## 0 = mọi ô ẩn, 1 = mọi ô hiện; do AnimationPlayer điều khiển.
@export var cells_reveal: float = 1.0:
	set(value):
		cells_reveal = value
		_apply_reveal()

@export_group("Kéo bar (mockup KD)")
## Bản sao đi theo ngón tay: độ mờ và hệ số thu nhỏ. Thanh gốc tại Slot mờ đi theo hai độ mờ dưới.
@export_range(0.0, 1.0, 0.05) var drag_proxy_alpha: float = 0.55
@export_range(0.3, 1.0, 0.02) var drag_proxy_scale: float = 1.0
@export_range(0.0, 1.0, 0.05) var drag_origin_alpha: float = 0.3
@export_range(0.0, 1.0, 0.05) var drag_rod_alpha: float = 0.5

@export_group("Xoay vòng (mockup RD: guồng quay, snap đàn hồi)")
## Đường cong một nấc: offset = phần quãng còn lại (1 → 0, vọt nhẹ qua đích), scale_x/scale_y = kéo giãn dọc/ngang thanh.
@export var rotate_profile: EnterProfile
## 0 = các khối còn ở chỗ cũ, 1 = đã vào chỗ mới; do AnimationPlayer điều khiển.
@export var rotate_progress: float = 1.0:
	set(value):
		rotate_progress = value
		_apply_rotate()

@export_group("Enter (mockup JA: thanh nở ra, khối trượt vào từ mép)")
@export var rod_profile: EnterProfile
@export var cell_profile: EnterProfile
## Hướng ra phía ngoài (đơn vị) và quãng khối trượt vào (dp).
@export var enter_direction: Vector2 = Vector2.UP
@export var enter_distance: float = 36.0
## Thời gian theo "đơn vị" (1 đơn vị = 1% vòng lặp mockup): thanh nở, khối đầu bắt đầu, độ lệch giữa các khối, thời lượng mỗi khối.
@export var rod_duration_units: float = 5.0
@export var cell_start_units: float = 2.0
@export var cell_gap_units: float = 0.6
@export var cell_duration_units: float = 6.0
## 0 = Slot chưa hiện, 1 = đã ổn định; do AnimationPlayer điều khiển.
@export var enter_progress: float = 1.0:
	set(value):
		enter_progress = value
		_apply_enter()

@onready var _cells_box: BoxContainer = %Cells
@onready var _proxy: Control = %Proxy
@onready var _proxy_box: BoxContainer = %ProxyCells
@onready var _plate: Control = %Plate
@onready var _plate_selected: Control = %PlateSelected
@onready var _plate_empty_h: Control = %PlateEmpty
@onready var _plate_empty_v: Control = %PlateEmptyV
@onready var _plus_label: Control = %PlusLabel
@onready var _notch: TextureRect = %Notch
@onready var _anim: SlotAnimationController = %AnimationController
@onready var _settle_timer: Timer = %SettleTimer

var _cells: Array[BlockCell] = []
var _occupied: bool = false
var _bar: PackedInt32Array = PackedInt32Array()
var _proxy_cells: Array[BlockCell] = []
var _dragging: bool = false
var _rods: Array[Control] = []
## Số nấc của lần xoay đang chạy (0 = không xoay).
var _rotate_steps: int = 0
## Lần cuối đã ghi log trạng thái chọn (tránh ghi lặp khi _refresh gọi liên tục).
var _logged_selected: bool = false
## Thanh nét đứt đang dùng (ngang hay dọc tuỳ Slot).
var _plate_empty: Control

func _ready() -> void:
	_plate_empty = _plate_empty_v if vertical else _plate_empty_h
	_rods = [_plate, _plate_selected]
	_apply_rod_layout()
	_layout_notch()
	_cells_box.vertical = vertical
	for i in BoardSpec.BAR_SIZE:
		var cell: BlockCell = cell_scene.instantiate() as BlockCell
		cell.is_slot_cell = true
		_cells_box.add_child(cell)
		_cells.append(cell)
	_proxy_box.vertical = vertical
	for i in BoardSpec.BAR_SIZE:
		var proxy_cell: BlockCell = cell_scene.instantiate() as BlockCell
		proxy_cell.is_slot_cell = true
		_proxy_box.add_child(proxy_cell)
		_proxy_cells.append(proxy_cell)
	show_empty()

## Slot rảnh: thẻ + 5 ô trống y như ô trống trong thanh đã có khối (không nét đứt, không dấu +).
func show_empty() -> void:
	GameLog.info("slot", "%s show_empty" % name)
	_cancel_rotate()
	_occupied = false
	_show_cells_only()
	for cell in _cells:
		cell.set_mood(BlockCell.Mood.NORMAL)
		cell.set_code(BlockCodes.EMPTY)
	cells_reveal = 1.0

func show_bar(bar: PackedInt32Array) -> void:
	GameLog.info("slot", "%s show_bar %s" % [name, str(bar)])
	_occupied = true
	_bar = bar.duplicate()
	_show_cells_only()
	cells_reveal = 1.0
	for i in BoardSpec.BAR_SIZE:
		_cells[i].set_code(bar[i])

## Park: các ô trống lần lượt hiện ra; xong thì phát empty_cells_shown.
func play_show_empty() -> void:
	GameLog.info("slot", "%s play_show_empty (Park: hiện ô trống)" % name)
	_cancel_rotate()
	_occupied = false
	_show_cells_only()
	for cell in _cells:
		cell.set_code(BlockCodes.EMPTY)
	cells_reveal = 0.0
	_anim.play_show_empty()

## Bắn: khối đã rời đi (View khác vẽ khối bay), các ô trống còn lại ẩn dần rồi về trạng thái rảnh.
func play_release() -> void:
	GameLog.info("slot", "%s play_release (bắn: ẩn ô)" % name)
	_cancel_rotate()
	_occupied = false
	_show_cells_only()
	for cell in _cells:
		cell.set_code(BlockCodes.EMPTY)
	cells_reveal = 1.0
	_anim.play_hide_empty()

## Ô thứ `lane` của thanh (View dùng để lấy vị trí xuất phát khi bắn).
func cell_at(lane: int) -> BlockCell:
	return _cells[lane]

## Chọn thanh: các khối vui và nhảy thấp lần lượt theo thứ tự ô; bỏ chọn thì về bình thường. Gọi lặp lại cùng trạng thái thì không làm gì thêm (BlockCell.set_mood tự bỏ qua).
func set_selected(selected: bool) -> void:
	if selected != _plate_selected.visible or selected != _logged_selected:
		GameLog.info("slot", "%s set_selected %s (occupied=%s)" % [name, str(selected), str(_occupied)])
	_logged_selected = selected
	_plate_selected.visible = selected and _occupied
	_notch.texture = notch_selected_texture if selected and _occupied else notch_texture
	var happy: bool = selected and _occupied
	for i in _cells.size():
		if happy:
			_cells[i].set_mood(BlockCell.Mood.HAPPY, float(i) * _cells[i].happy_stagger)
		else:
			_cells[i].set_mood(BlockCell.Mood.NORMAL)

## Bắt đầu kéo: thanh gốc mờ đi, bản sao thu nhỏ hiện ra chồng lên nó.
func begin_drag() -> void:
	if _dragging or not _occupied:
		return
	GameLog.info("slot", "%s begin_drag" % name)
	_dragging = true
	for i in BoardSpec.BAR_SIZE:
		_proxy_cells[i].set_mood(_cells[i].get_mood())
		_proxy_cells[i].set_code(_bar[i])
		_proxy_cells[i].modulate.a = 0.0 if _bar[i] == BlockCodes.EMPTY else 1.0
		_proxy_cells[i].set_blocked(false)
	_proxy.pivot_offset = _proxy.size * HALF
	_proxy.scale = Vector2(drag_proxy_scale, drag_proxy_scale)
	_proxy.modulate.a = drag_proxy_alpha
	_proxy.position = Vector2.ZERO
	_proxy.visible = true
	_apply_reveal()
	_set_rod_alpha(drag_rod_alpha)

## Bản sao đi theo ngón tay: `offset` tính từ chỗ Slot (dp).
func drag_to(offset: Vector2) -> void:
	_proxy.position = offset

## Kết thúc kéo (bắn hoặc thả lại): bản sao biến mất, thanh gốc sáng lại.
func end_drag() -> void:
	if not _dragging:
		return
	GameLog.info("slot", "%s end_drag" % name)
	_dragging = false
	_proxy.visible = false
	_proxy.position = Vector2.ZERO
	for cell in _proxy_cells:
		cell.set_blocked(false)
	_apply_reveal()
	_set_rod_alpha(1.0)
	# Thanh gốc đang được chọn: nhảy lại từ đầu như lúc mới chọn.
	for i in _cells.size():
		_cells[i].replay_happy(float(i) * _cells[i].happy_stagger)

func is_dragging() -> bool:
	return _dragging

## Làn `lane` của bản sao bị chặn (khối bắn không vào được Board).
func set_lane_blocked(lane: int, blocked: bool) -> void:
	_proxy_cells[lane].set_blocked(blocked)

## Thanh vừa đổi thứ tự `steps` nấc (View đã nhận mã mới): khối trượt từ chỗ cũ, khối vòng qua mép hiện dần.
func play_rotate(steps: int) -> void:
	if not _occupied or steps == 0 or rotate_profile == null:
		return
	GameLog.info("slot", "%s play_rotate steps=%d (đang xoay dở=%d)" % [name, steps, _rotate_steps])
	_rotate_steps = steps
	rotate_progress = 0.0
	_anim.play_rotate()
	# Lưới an toàn: animation bị dừng giữa chừng bằng cách nào đó thì vẫn kết thúc xoay, không để ô kẹt tư thế kéo giãn.
	_settle_timer.start(ROTATE_SETTLE_SEC)

## Rung thanh khi bắn bị Reject (UI Spec 1.3: shake 180ms). Animation nằm trong AnimationPlayer của scene.
func shake() -> void:
	GameLog.info("slot", "%s shake (bắn bị từ chối)" % name)
	_cancel_rotate()
	_anim.play_shake(vertical)

## Animation khác chen vào lúc đang xoay thì key cuối của rotate không chạy: tự kết thúc xoay để ô không kẹt tư thế kéo giãn/mờ.
func _settle_rotate() -> void:
	if is_inside_tree() and _rotate_steps != 0 and not _anim.is_rotating():
		GameLog.warn("slot", "%s xoay bị dừng giữa chừng (steps=%d progress=%.2f) -> ép kết thúc" % [name, _rotate_steps, rotate_progress])
		_cancel_rotate()

func _cancel_rotate() -> void:
	if _rotate_steps != 0:
		GameLog.info("slot", "%s kết thúc xoay (steps=%d progress=%.2f)" % [name, _rotate_steps, rotate_progress])
		rotate_progress = 1.0

## Thẻ phủ cả hàng ô, nhô ra `card_padding` mỗi phía.
func _apply_rod_layout() -> void:
	for rod in _rods:
		rod.anchor_left = 0.0
		rod.anchor_right = 1.0
		rod.anchor_top = 0.0
		rod.anchor_bottom = 1.0
		rod.offset_left = -card_padding
		rod.offset_right = card_padding
		rod.offset_top = -card_padding
		rod.offset_bottom = card_padding

## Mũi nhọn nằm giữa cạnh thẻ quay về Board (ngược hướng `enter_direction`), xoay theo hướng đó.
func _layout_notch() -> void:
	var facing: Vector2 = -enter_direction.normalized()
	var half_extent: float = size.x * HALF if absf(facing.x) > absf(facing.y) else size.y * HALF
	var edge: float = half_extent + card_padding
	var centre: Vector2 = size * HALF + facing * (edge - NOTCH_OVERLAP + NOTCH_SIZE.y * HALF)
	_notch.size = NOTCH_SIZE
	_notch.pivot_offset = NOTCH_SIZE * HALF
	_notch.position = centre - NOTCH_SIZE * HALF
	_notch.rotation = facing.angle() - Vector2.DOWN.angle()

func _on_resized() -> void:
	if is_node_ready():
		_layout_notch()

func _set_rod_alpha(alpha: float) -> void:
	for rod in _rods:
		rod.modulate.a = alpha
	_notch.modulate.a = alpha

## Chỉ còn thẻ thường (không chọn) + mũi nhọn; các ô bên trong là ô trống.
func _show_cells_only() -> void:
	_plate.visible = true
	_plate_selected.visible = false
	_plate_empty.visible = false
	_plus_label.visible = false
	_notch.visible = true
	_notch.texture = notch_texture

func _apply_reveal() -> void:
	if not is_node_ready() or _cells.is_empty():
		return
	var span: float = 1.0 - float(BoardSpec.BAR_SIZE - 1) * reveal_stagger
	for i in _cells.size():
		var progress: float = clampf((cells_reveal - float(i) * reveal_stagger) / span, 0.0, 1.0)
		var cell: BlockCell = _cells[i]
		cell.modulate.a = minf(1.0, progress * REVEAL_ALPHA_GAIN) * (drag_origin_alpha if _dragging else 1.0)
		var cell_scale: float = lerpf(reveal_min_scale, 1.0, progress) + reveal_overshoot * sin(PI * progress)
		cell.scale = Vector2(cell_scale, cell_scale)
		cell.pivot_offset = cell.size * HALF

func _apply_rotate() -> void:
	if not is_node_ready() or _cells.is_empty() or rotate_profile == null or _rotate_steps == 0:
		return
	if rotate_progress >= 1.0:
		_rotate_steps = 0
		for cell in _cells:
			cell.set_enter_pose(Vector2.ZERO, Vector2.ONE, 1.0)
		_apply_reveal()
		return
	var axis: Vector2 = Vector2.DOWN if vertical else Vector2.RIGHT
	var pitch: float = (_cells[0].size.y if vertical else _cells[0].size.x) + float(_cells_box.get_theme_constant("separation"))
	var travel: float = rotate_profile.offset_at(rotate_progress)
	var stretch: Vector2 = rotate_profile.scale_at(rotate_progress)
	var pose_scale: Vector2 = Vector2(stretch.y, stretch.x) if vertical else stretch
	var alpha: float = rotate_profile.alpha_at(rotate_progress)
	for i in _cells.size():
		var source: int = i - _rotate_steps
		var wrapped: bool = source < 0 or source >= BoardSpec.BAR_SIZE
		_cells[i].set_enter_pose(axis * (-float(_rotate_steps) * pitch * travel), pose_scale, alpha if wrapped else 1.0)

## Tổng thời gian (đơn vị) của animation Enter.
func _enter_span_units() -> float:
	return cell_start_units + float(BoardSpec.BAR_SIZE - 1) * cell_gap_units + cell_duration_units

func _apply_enter() -> void:
	if not is_node_ready() or _cells.is_empty() or rod_profile == null or cell_profile == null:
		return
	var units: float = enter_progress * _enter_span_units()
	var rod_progress: float = clampf(units / rod_duration_units, 0.0, 1.0)
	var axis_scale: float = rod_profile.scale_at(rod_progress).x
	var rod_scale: Vector2 = Vector2(1.0, axis_scale) if vertical else Vector2(axis_scale, 1.0)
	var rod_alpha: float = rod_profile.alpha_at(rod_progress)
	for rod in _rods:
		rod.pivot_offset = rod.size * HALF
		rod.scale = rod_scale
		rod.modulate.a = rod_alpha
	_plus_label.modulate.a = rod_alpha
	_notch.modulate.a = rod_alpha
	var origin: Vector2 = enter_direction * enter_distance
	for i in _cells.size():
		var progress: float = clampf((units - cell_start_units - float(i) * cell_gap_units) / cell_duration_units, 0.0, 1.0)
		_cells[i].set_enter_pose(origin * cell_profile.offset_at(progress), cell_profile.scale_at(progress), cell_profile.alpha_at(progress))

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_rotate(animation_name):
		_cancel_rotate()
	elif _anim.is_show_empty(animation_name):
		empty_cells_shown.emit()
	elif _anim.is_hide_empty(animation_name) and not _occupied:
		show_empty()

## Ghi vào log trạng thái Slot và từng ô (scale, size, mood, animation...). `reason` nói vì sao chụp.
func log_state(reason: String) -> void:
	GameLog.info("state", "%s [%s] selected=%s occupied=%s dragging=%s rotate_steps=%d rotate_progress=%.2f reveal=%.2f enter=%.2f size=%s anim=%s" % [
		name, reason, str(_plate_selected.visible), str(_occupied), str(_dragging), _rotate_steps, rotate_progress, cells_reveal, enter_progress, str(size), _anim.debug_state()])
	for i in _cells.size():
		GameLog.info("state", "  %s[%d] %s" % [name, i, _cells[i].debug_snapshot()])
