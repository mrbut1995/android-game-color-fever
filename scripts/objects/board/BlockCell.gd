extends Control
class_name BlockCell
## View: một ô vuông (ô Board, ô Border Slot hoặc ô Dock) + lớp Ghost Preview phủ lên.
##
## Scene contract
## Exports:  palette (BlockPalette), is_slot_cell (ô Slot/Dock dùng nền trống đậm hơn), landing_alpha, shift_alpha, destroy_alpha
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5

@export var palette: BlockPalette
@export var is_slot_cell: bool = false
@export_group("Ghost block (mockup PA)")
## Độ mờ của khối ma: khối sẽ đáp xuống, khối màu mới sau khi đổi màu, khối đích sắp bị phá.
@export_range(0.0, 1.0, 0.05) var landing_alpha: float = 0.5
@export_range(0.0, 1.0, 0.05) var shift_alpha: float = 0.6
@export_range(0.0, 1.0, 0.05) var destroy_alpha: float = 0.8

@onready var _art: TextureRect = %Art
@onready var _ghost: TextureRect = %Ghost
@onready var _ghost_mark: TextureRect = %GhostMark
@onready var _blocked: TextureRect = %Blocked

## Hiển thị khối `code` (0 = ô trống).
func set_code(code: int) -> void:
	if code == BlockCodes.EMPTY:
		_art.texture = palette.slot_empty if is_slot_cell else palette.board_empty
	else:
		_art.texture = palette.texture_for(code)

## Ô của Slot chưa có thanh: khung nét đứt.
func set_missing() -> void:
	_art.texture = palette.slot_missing

## Tư thế khi xuất hiện: lệch hình (Art/Ghost, không đụng vị trí do Container quản lý), co giãn quanh tâm và độ mờ của cả ô.
func set_enter_pose(offset: Vector2, pose_scale: Vector2, alpha: float) -> void:
	_art.position = offset
	_ghost.position = offset
	pivot_offset = size * HALF
	scale = pose_scale
	modulate.a = alpha

## Phủ Ghost Preview (mockup PA): khối ma trong suốt của `color_code` + dấu hiệu (viền trắng, vết nứt, viền đỏ nét đứt).
## BEAM không vẽ gì trên ô: đường bắn do GhostLane vẽ.
func set_ghost(kind: GhostMap.Kind, color_code: int) -> void:
	_ghost.visible = false
	_ghost_mark.visible = false
	match kind:
		GhostMap.Kind.LANDING:
			_show_ghost_block(color_code, landing_alpha, kind)
		GhostMap.Kind.SHIFT:
			_show_ghost_block(color_code, shift_alpha, kind)
		GhostMap.Kind.DESTROY:
			_show_ghost_block(color_code, destroy_alpha, kind)
		GhostMap.Kind.WARN:
			_ghost_mark.texture = palette.ghost_texture(kind)
			_ghost_mark.visible = true

func _show_ghost_block(color_code: int, alpha: float, kind: GhostMap.Kind) -> void:
	_ghost.texture = palette.texture_for(color_code)
	_ghost.modulate = Color(1.0, 1.0, 1.0, alpha)
	_ghost.visible = true
	_ghost_mark.texture = palette.ghost_texture(kind)
	_ghost_mark.visible = true

## Khối bắn của làn này bị chặn: nền đỏ + ký hiệu cấm phủ lên ô.
func set_blocked(blocked: bool) -> void:
	_blocked.texture = palette.ghost_blocked
	_blocked.visible = blocked
