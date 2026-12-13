extends RefCounted
class_name GestureTracker
## Máy trạng thái cử chỉ trên CrossArena (UI Spec 1.3 mục 3). Nhận press/drag/release theo toạ độ cục bộ của arena
## và phát signal ý định; không biết gì về GameState.

signal park_requested(side: int)
signal select_toggled(side: int)
signal rotated(side: int, steps: int)
signal aim_started(side: int)
signal fire_requested(side: int)
signal aim_cancelled(side: int)
## Đang kéo từ Slot vào Board: `offset` = vị trí ngón tay so với lúc bấm.
signal aim_moved(side: int, offset: Vector2)
## Ghost Preview bật/tắt: bật khi kéo qua ngưỡng bắn, tắt khi kéo lùi dưới ngưỡng trừ độ trễ.
signal ghost_changed(side: int, is_visible: bool)

enum Phase { IDLE, EMPTY_SLOT_PENDING, SLOT_PENDING, BOARD_PENDING, ROTATING, AIMING, QUICK_FIRING }

var _config: GameConfig
var _board_rect: Rect2 = Rect2()
var _slot_rects: Array[Rect2] = []
var _occupied: Array[bool] = []
var _phase: Phase = Phase.IDLE
var _side: int = -1
var _start: Vector2 = Vector2.ZERO
var _start_ms: int = 0
const ROTATE_ADVANCE: float = 0.8

var _rotation_applied: int = 0
var _ghost_visible: bool = false

## `slot_rects` theo thứ tự BoardSpec.TOP..LEFT.
func setup(config: GameConfig, board_rect: Rect2, slot_rects: Array[Rect2]) -> void:
	_config = config
	_board_rect = board_rect
	_slot_rects = slot_rects
	_occupied = [false, false, false, false]
	_phase = Phase.IDLE

func set_occupied(occupied: Array[bool]) -> void:
	_occupied = occupied

func press(pos: Vector2, time_ms: int) -> void:
	_start = pos
	_start_ms = time_ms
	_phase = Phase.IDLE
	_ghost_visible = false
	for side in BoardSpec.SLOT_COUNT:
		if _slot_rects[side].has_point(pos):
			_side = side
			_phase = Phase.SLOT_PENDING if _occupied[side] else Phase.EMPTY_SLOT_PENDING
			return
	if _board_rect.has_point(pos):
		_phase = Phase.BOARD_PENDING

func drag(pos: Vector2) -> void:
	var d: Vector2 = pos - _start
	match _phase:
		Phase.SLOT_PENDING:
			_lock_from_slot(d)
		Phase.ROTATING:
			_update_rotation(d)
		Phase.BOARD_PENDING:
			_lock_from_board(d)
		Phase.AIMING, Phase.QUICK_FIRING:
			_update_aim(d)

func release(pos: Vector2, time_ms: int) -> void:
	var d: Vector2 = pos - _start
	match _phase:
		Phase.EMPTY_SLOT_PENDING:
			if d.length() <= _config.tap_max_move:
				park_requested.emit(_side)
		Phase.SLOT_PENDING:
			if d.length() <= _config.tap_max_move and time_ms - _start_ms <= _config.tap_max_ms:
				select_toggled.emit(_side)
		Phase.AIMING, Phase.QUICK_FIRING:
			_update_aim(d)
			_finish_aim(_ghost_visible)
	_phase = Phase.IDLE

## Huỷ cử chỉ đang giữ (ví dụ khi bị Pause).
func cancel() -> void:
	if _phase == Phase.AIMING or _phase == Phase.QUICK_FIRING:
		_set_ghost(false)
		aim_cancelled.emit(_side)
	_phase = Phase.IDLE

## Bắn khi nhả tay lúc Ghost Preview đang hiện: thấy gì bắn nấy.
func _finish_aim(should_fire: bool) -> void:
	_set_ghost(false)
	if should_fire:
		fire_requested.emit(_side)
	else:
		aim_cancelled.emit(_side)

func _update_aim(d: Vector2) -> void:
	if _phase == Phase.AIMING:
		aim_moved.emit(_side, d)
	var trigger: float = _config.fire_inward if _phase == Phase.AIMING else _config.quick_fire_distance
	var inward: float = _inward(d)
	if not _ghost_visible and inward >= trigger:
		_set_ghost(true)
	elif _ghost_visible and inward < trigger - _config.ghost_hysteresis:
		_set_ghost(false)

func _set_ghost(is_visible: bool) -> void:
	if _ghost_visible == is_visible:
		return
	_ghost_visible = is_visible
	ghost_changed.emit(_side, is_visible)

func _lock_from_slot(d: Vector2) -> void:
	if d.length() < _config.lock_distance:
		return
	var along: float = _along(d)
	var inward: float = _inward(d)
	if absf(along) >= _config.axis_ratio * absf(inward):
		_phase = Phase.ROTATING
		_rotation_applied = 0
		_update_rotation(d)
	elif inward > 0.0 and inward >= _config.axis_ratio * absf(along):
		_phase = Phase.AIMING
		aim_started.emit(_side)
		_update_aim(d)

## Xoay từng nấc một: mỗi sự kiện tối đa 1 nấc, và phải kéo đủ `ROTATE_ADVANCE` bước tính
## từ nấc hiện tại mới sang nấc kế (tránh nhảy đôi khi tay run quanh ngưỡng).
func _update_rotation(d: Vector2) -> void:
	var progress: float = _along(d) / _config.rotate_step - float(_rotation_applied)
	var step: int = 0
	if progress >= ROTATE_ADVANCE:
		step = 1
	elif progress <= -ROTATE_ADVANCE:
		step = -1
	if step == 0:
		return
	_rotation_applied += step
	rotated.emit(_side, step)

## Quick Fire: kéo theo hướng nào thì bắn từ Slot đối diện hướng đó (kéo xuống = Slot TOP).
func _lock_from_board(d: Vector2) -> void:
	if d.length() < _config.lock_distance:
		return
	var side: int = -1
	if absf(d.x) >= _config.axis_ratio * absf(d.y):
		side = BoardSpec.LEFT if d.x > 0.0 else BoardSpec.RIGHT
	elif absf(d.y) >= _config.axis_ratio * absf(d.x):
		side = BoardSpec.TOP if d.y > 0.0 else BoardSpec.BOTTOM
	if side < 0 or not _occupied[side]:
		return
	_side = side
	_phase = Phase.QUICK_FIRING
	aim_started.emit(_side)
	_update_aim(d)

## Thành phần của `d` dọc theo chiều dài thanh của Slot `_side`.
func _along(d: Vector2) -> float:
	if _side == BoardSpec.TOP or _side == BoardSpec.BOTTOM:
		return d.x
	return d.y

## Thành phần của `d` hướng vào Board từ Slot `_side`.
func _inward(d: Vector2) -> float:
	match _side:
		BoardSpec.TOP:
			return d.y
		BoardSpec.BOTTOM:
			return -d.y
		BoardSpec.LEFT:
			return d.x
		_:
			return -d.x
