extends Control
class_name BlockCell
## View: một ô vuông (ô Board, ô Border Slot hoặc ô Dock) + lớp Ghost Preview phủ lên.
##
## Scene contract
## Exports:  palette (BlockPalette), is_slot_cell (ô Slot/Dock dùng nền trống đậm hơn), landing_alpha, shift_alpha, destroy_alpha, jig_x/jig_y/jig_rot/blink (AnimationPlayer idle điều khiển)
## Emits:    (none)
## Handlers wired in scene: _on_resized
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

@export_group("Idle (do AnimationPlayer điều khiển)")
## Co giãn jelly của thân + mắt quanh đáy ô.
@export var jig_x: float = 1.0:
	set(value):
		jig_x = value
		_apply_idle()
@export var jig_y: float = 1.0:
	set(value):
		jig_y = value
		_apply_idle()
## Nghiêng nhẹ (độ).
@export var jig_rot: float = 0.0:
	set(value):
		jig_rot = value
		_apply_idle()
## Độ mở mắt: 1 = mở, ~0.08 = nhắm (chớp mắt).
@export var blink: float = 1.0:
	set(value):
		blink = value
		_apply_idle()

@onready var _art: TextureRect = %Art
@onready var _eye_rig: Control = %EyeRig
@onready var _eyes: TextureRect = %Eyes
@onready var _anim: BlockCellAnimationController = %AnimationController
@onready var _ghost: TextureRect = %Ghost
@onready var _ghost_mark: TextureRect = %GhostMark
@onready var _blocked: TextureRect = %Blocked

## Hiển thị khối `code` (0 = ô trống).
func set_code(code: int) -> void:
	if code == BlockCodes.EMPTY:
		_art.texture = palette.slot_empty if is_slot_cell else palette.board_empty
		_show_face(null)
		return
	var body: Texture2D = palette.body_texture_for(code)
	var eyes: Texture2D = palette.eyes_texture_for(code)
	if body == null or eyes == null:
		_art.texture = palette.texture_for(code)
		_show_face(null)
		return
	_art.texture = body
	_show_face(eyes)

## Ô của Slot chưa có thanh: khung nét đứt.
func set_missing() -> void:
	_art.texture = palette.slot_missing
	_show_face(null)

## Tư thế khi xuất hiện: lệch hình (Art/Ghost, không đụng vị trí do Container quản lý), co giãn quanh tâm và độ mờ của cả ô.
func set_enter_pose(offset: Vector2, pose_scale: Vector2, alpha: float) -> void:
	_art.position = offset
	_eye_rig.position = offset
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

## Có mắt thì bật lớp mắt + animation idle (lệch pha ngẫu nhiên); không có thì tắt và về tư thế gốc.
func _show_face(eyes: Texture2D) -> void:
	_eyes.texture = eyes
	_eye_rig.visible = eyes != null
	if eyes != null:
		_anim.play_idle(randf())
	else:
		_anim.stop_idle()

func _apply_idle() -> void:
	if not is_node_ready():
		return
	var squash: Vector2 = Vector2(jig_x, jig_y)
	var tilt: float = deg_to_rad(jig_rot)
	_art.scale = squash
	_art.rotation = tilt
	_eye_rig.scale = squash
	_eye_rig.rotation = tilt
	_eyes.scale = Vector2(1.0, blink)

func _on_resized() -> void:
	if not is_node_ready():
		return
	var bottom: Vector2 = Vector2(size.x * HALF, size.y)
	_art.pivot_offset = bottom
	_eye_rig.pivot_offset = bottom
	_eyes.pivot_offset = size * HALF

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
