extends Control
class_name BarDock
## View: Dock chứa Incoming Bar (5 ô). Khi 4/4 Slot đầy thì LOCKED: mờ đi + icon khoá.
##
## Scene contract
## Exports:  cell_scene (BlockCell), locked_alpha (độ mờ khi LOCKED), enter_profile/enter_progress (thanh mới rơi kiểu IC), rise_profile/rise_progress (Dock trồi lên khi vào màn kiểu JA); AnimationPlayer điều khiển
## Emits:    (none)
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): GameState.dock_changed, GameState.slots_changed

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5

@export var cell_scene: PackedScene
@export_range(0.0, 1.0, 0.05) var locked_alpha: float = 0.4
@export_group("Enter (mockup IC: rơi từ trên xuống, nảy nhẹ)")
@export var enter_profile: EnterProfile
@export var enter_origin: Vector2 = Vector2(0.0, -30.0)
## Độ lệch giữa các ô (tỉ lệ của tiến độ); ô bên phải rơi trước.
@export var enter_stagger: float = 0.0875
## 0 = thanh chưa hiện, 1 = đã ổn định; do AnimationPlayer điều khiển.
@export var enter_progress: float = 1.0:
	set(value):
		enter_progress = value
		_apply_pose(enter_progress, enter_profile, enter_origin)
@export_group("Rise (mockup JA: Dock trồi từ dưới lên khi vào màn)")
@export var rise_profile: EnterProfile
@export var rise_origin: Vector2 = Vector2(0.0, 40.0)
## 0 = Dock chưa hiện, 1 = đã ổn định; do AnimationPlayer của màn chơi điều khiển.
@export var rise_progress: float = 1.0:
	set(value):
		rise_progress = value
		_apply_pose(rise_progress, rise_profile, rise_origin)

@onready var _cells_box: HBoxContainer = %Cells
@onready var _lock_icon: Control = %LockIcon
@onready var _anim: BarDockAnimationController = %AnimationController

var _state: GameState
var _cells: Array[BlockCell] = []
## Đang chờ animation Park xong: giấu thanh mới cho tới khi release().
var _holding: bool = false

func _ready() -> void:
	for i in BoardSpec.BAR_SIZE:
		var cell: BlockCell = cell_scene.instantiate() as BlockCell
		cell.is_slot_cell = true
		cell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_cells_box.add_child(cell)
		_cells.append(cell)

func bind(state: GameState) -> void:
	_state = state
	_state.dock_changed.connect(_refresh)  # code-connect: model
	_state.slots_changed.connect(_refresh)  # code-connect: model
	_refresh()

## Park bắt đầu: Dock tiếp tục hiện thanh cũ (bỏ qua cập nhật) cho tới khi khối bay đi.
func hold() -> void:
	GameLog.info("dock", "hold (đang rơi=%s)" % _anim.debug_state())
	_holding = true
	# Thanh cũ còn đang rơi dở thì dừng và đưa về tư thế gốc, tránh ô kẹt dẹt/lệch.
	_anim.stop_enter()
	enter_progress = 1.0

## Các ô trống của Slot đã hiện, khối bắt đầu bay: giấu thanh cũ trong Dock.
func begin_flight() -> void:
	_cells_box.modulate.a = 0.0

## Vào màn: Dock giấu thanh cho tới khi animation của màn chơi cho nó trồi lên.
func prepare_rise() -> void:
	_holding = false
	_cells_box.modulate.a = 1.0
	_set_codes()
	rise_progress = 0.0

## Park xong: thanh mới rơi vào theo animation IC.
func release() -> void:
	GameLog.info("dock", "release: thanh mới rơi vào")
	_holding = false
	_cells_box.modulate.a = 1.0
	_set_codes()
	enter_progress = 0.0
	_anim.play_enter()

## Tâm global của từng ô Dock (điểm xuất phát của khối bay).
func cell_global_centers() -> PackedVector2Array:
	var centers: PackedVector2Array = PackedVector2Array()
	for cell in _cells:
		centers.append(cell.get_global_transform() * (cell.size * HALF))
	return centers

func _set_codes() -> void:
	for i in BoardSpec.BAR_SIZE:
		_cells[i].set_code(_state.dock[i])

func _refresh() -> void:
	if _holding:
		return
	_set_codes()
	var locked: bool = _state.all_slots_full()
	_cells_box.modulate.a = locked_alpha if locked else 1.0
	_lock_icon.visible = locked

## Ô thứ i vào theo thứ tự từ phải sang trái, mỗi ô lệch `enter_stagger` so với ô bên phải nó.
func _apply_pose(progress: float, profile: EnterProfile, origin: Vector2) -> void:
	if not is_node_ready() or _cells.is_empty() or profile == null:
		return
	var span: float = 1.0 - float(BoardSpec.BAR_SIZE - 1) * enter_stagger
	for i in _cells.size():
		var order: int = BoardSpec.BAR_SIZE - 1 - i
		var cell_progress: float = clampf((progress - float(order) * enter_stagger) / span, 0.0, 1.0)
		_cells[i].set_enter_pose(origin * profile.offset_at(cell_progress), profile.scale_at(cell_progress), profile.alpha_at(cell_progress))

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_enter(animation_name):
		_cells_box.queue_sort()
		_refresh()
