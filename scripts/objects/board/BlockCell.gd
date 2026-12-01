extends Control
class_name BlockCell
## View: một ô vuông (ô Board, ô Border Slot hoặc ô Dock) + lớp Ghost Preview phủ lên.
##
## Scene contract
## Exports:  palette (BlockPalette), is_slot_cell (ô Slot/Dock dùng nền trống đậm hơn), landing_alpha, shift_alpha, destroy_alpha, lean, blink, breathe, glance, hop, shake, squash (AnimationPlayer điều khiển)
## Emits:    (none)
## Handlers wired in scene: _on_resized, _on_mood_timer_timeout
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

@export_group("Mood (animation)")
## Cách nhau bao lâu giữa hai ô liên tiếp khi cả thanh cùng vui (nhảy lần lượt).
@export_range(0.0, 0.5, 0.01) var happy_stagger: float = 0.12
@export_group("Idle (do AnimationPlayer điều khiển)")
## Đung đưa phần trên: độ lệch của đỉnh block theo tỉ lệ bề rộng ô (đáy đứng yên).
@export var lean: float = 0.0:
	set(value):
		lean = value
		_apply_pose()
## Độ mở mắt: 1 = mở, ~0.08 = nhắm (chớp mắt).
@export var blink: float = 1.0:
	set(value):
		blink = value
		_apply_pose()
## Nhảy thấp (px, dương = lên).
@export var hop: float = 0.0:
	set(value):
		hop = value
		_apply_pose()
## Rung ngang (px) khi sợ.
@export var shake: float = 0.0:
	set(value):
		shake = value
		_apply_pose()
## Phồng/xẹp nhẹ khi thở (nhân với `squash`, 1 = bình thường).
@export var breathe: float = 1.0:
	set(value):
		breathe = value
		_apply_pose()
## Mắt liếc ngang theo tỉ lệ bề rộng ô (âm = trái).
@export var glance: float = 0.0:
	set(value):
		glance = value
		_apply_pose()
## Ép dọc khi nhảy (1 = bình thường).
@export var squash: float = 1.0:
	set(value):
		squash = value
		_apply_pose()

@onready var _art: TextureRect = %Art
@onready var _eye_rig: Control = %EyeRig
@onready var _eyes: TextureRect = %Eyes
@onready var _anim: BlockCellAnimationController = %AnimationController
@onready var _mood_timer: Timer = %MoodTimer

## Cảm xúc của khối: bình thường (idle), vui (nhảy thấp), sợ (sắp nổ, rung).
enum Mood { NORMAL, HAPPY, SCARED }

var _code: int = BlockCodes.EMPTY
var _mood: Mood = Mood.NORMAL
var _pending_mood: Mood = Mood.NORMAL
## Cảm xúc đã bắt đầu phát animation (-1 = chưa): animation vui chỉ chạy lại khi đổi cảm xúc, không chạy lại mỗi lần vẽ lại ô.
var _applied_mood: int = -1
var _body_extra: float = 0.0
var _ghost_extra: float = 0.0
var _missing: bool = false
var _pose_offset: Vector2 = Vector2.ZERO
@onready var _ghost: TextureRect = %Ghost
@onready var _ghost_mark: TextureRect = %GhostMark
@onready var _blocked: TextureRect = %Blocked

## Hiển thị khối `code` (0 = ô trống).
func set_code(code: int) -> void:
	_code = code
	_missing = false
	if code == BlockCodes.EMPTY:
		_art.texture = palette.slot_empty if is_slot_cell else palette.board_empty
		_show_face(false)
		return
	var body: Texture2D = palette.body_texture_for(code)
	if body == null or palette.eyes_texture_for(code) == null:
		_art.texture = palette.texture_for(code)
		_show_face(false)
		return
	_art.texture = body
	_show_face(true)

## Ô của Slot chưa có thanh: khung nét đứt.
func set_missing() -> void:
	_code = BlockCodes.EMPTY
	_missing = true
	_art.texture = palette.slot_missing
	_show_face(false)

## Đổi cảm xúc sau `delay` giây (ô lần lượt nhảy theo thứ tự). Gọi lại sẽ huỷ lần chờ trước.
func set_mood(mood: Mood, delay: float = 0.0) -> void:
	_mood_timer.stop()
	if delay <= 0.0:
		_mood = mood
		_refresh_face()
		return
	_pending_mood = mood
	_mood_timer.start(delay)

func get_mood() -> Mood:
	return _mood

## Tư thế khi xuất hiện: lệch hình (Art/Ghost, không đụng vị trí do Container quản lý), co giãn quanh tâm và độ mờ của cả ô.
func set_enter_pose(offset: Vector2, pose_scale: Vector2, alpha: float) -> void:
	_pose_offset = offset
	_ghost.position = offset + Vector2(0.0, -_ghost_extra)
	_apply_pose()
	pivot_offset = size * HALF
	scale = pose_scale
	modulate.a = alpha

## Phủ Ghost Preview (mockup PA): khối ma trong suốt của `color_code` + dấu hiệu (viền trắng, vết nứt, viền đỏ nét đứt).
## BEAM không vẽ gì trên ô: đường bắn do GhostLane vẽ.
func set_ghost(kind: GhostMap.Kind, color_code: int) -> void:
	_ghost.visible = false
	_ghost_mark.visible = false
	_ghost_extra = 0.0
	_react_to_ghost(kind)
	match kind:
		GhostMap.Kind.LANDING:
			_show_ghost_block(color_code, landing_alpha, kind)
		GhostMap.Kind.SHIFT:
			_show_ghost_block(color_code, shift_alpha, kind)
		GhostMap.Kind.DESTROY:
			# Khối đích tự đổi mặt sợ nên không phủ khối ma lên (che mất mặt), chỉ giữ viền + vết nứt.
			_ghost_mark.texture = palette.ghost_texture(kind)
			_ghost_mark.visible = true
		GhostMap.Kind.WARN:
			_ghost_mark.texture = palette.ghost_texture(kind)
			_ghost_mark.visible = true

## Ghost Preview báo khối đích sắp bị phá thì mặt sợ; hết báo thì về bình thường (không đụng cảm xúc vui của Slot).
func _react_to_ghost(kind: GhostMap.Kind) -> void:
	if kind == GhostMap.Kind.DESTROY and _code != BlockCodes.EMPTY:
		if _mood != Mood.SCARED:
			set_mood(Mood.SCARED)
	elif _mood == Mood.SCARED:
		set_mood(Mood.NORMAL)

## Có mắt thì bật lớp mắt + animation theo cảm xúc; không có thì tắt và về tư thế gốc.
func _show_face(has_eyes: bool) -> void:
	_eye_rig.visible = has_eyes
	_layout_body(has_eyes)
	if has_eyes:
		_refresh_face()
	else:
		_applied_mood = -1
		_anim.stop_idle()

## Khối cao hơn ô (kéo lên trên); ô trống giữ đúng kích thước ô.
func _layout_body(has_body: bool) -> void:
	_body_extra = palette.body_extra_height if has_body else 0.0
	_art.offset_top = -_body_extra
	_eye_rig.offset_top = -_body_extra
	_on_resized()
	_apply_pose()

func _refresh_face() -> void:
	if _code == BlockCodes.EMPTY or not _eye_rig.visible:
		return
	var changed: bool = _applied_mood != int(_mood)
	_applied_mood = int(_mood)
	match _mood:
		Mood.HAPPY:
			_eyes.texture = palette.happy_eyes_texture_for(_code)
			if changed:
				_anim.play_happy()
		Mood.SCARED:
			_eyes.texture = palette.scared_eyes_texture_for(_code)
			_anim.play_scared()
		_:
			_eyes.texture = palette.eyes_texture_for(_code)
			_anim.play_idle(randf())

func _apply_pose() -> void:
	if not is_node_ready():
		return
	var body_y: float = squash * breathe
	var squash_scale: Vector2 = Vector2(1.0 + (1.0 - squash) * HALF, body_y)
	var offset: Vector2 = _pose_offset + Vector2(shake, -hop)
	var body_offset: Vector2 = offset + Vector2(0.0, -_body_extra)
	_art.position = body_offset
	_eye_rig.position = body_offset
	_art.scale = squash_scale
	_eye_rig.scale = squash_scale
	_eyes.scale = Vector2(1.0, blink)
	_eyes.position = Vector2(glance * size.x, 0.0)
	_set_lean(_art, lean)
	_set_lean(_eyes, lean)

func _set_lean(node: TextureRect, amount: float) -> void:
	var mat: ShaderMaterial = node.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("lean", amount)

func _on_mood_timer_timeout() -> void:
	_mood = _pending_mood
	_refresh_face()

func _on_resized() -> void:
	if not is_node_ready():
		return
	var body_size: Vector2 = Vector2(size.x, size.y + _body_extra)
	var bottom: Vector2 = Vector2(body_size.x * HALF, body_size.y)
	_art.pivot_offset = bottom
	_eye_rig.pivot_offset = bottom
	_eyes.pivot_offset = body_size * HALF
	for node in [_art, _eyes]:
		var mat: ShaderMaterial = (node as TextureRect).material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("span", size.x)

func _show_ghost_block(color_code: int, alpha: float, kind: GhostMap.Kind) -> void:
	_ghost_extra = palette.body_extra_height
	_ghost.offset_top = -_ghost_extra
	_ghost.position = _pose_offset + Vector2(0.0, -_ghost_extra)
	_ghost.texture = palette.texture_for(color_code)
	_ghost.modulate = Color(1.0, 1.0, 1.0, alpha)
	_ghost.visible = true
	_ghost_mark.texture = palette.ghost_texture(kind)
	_ghost_mark.visible = true

## Khối bắn của làn này bị chặn: nền đỏ + ký hiệu cấm phủ lên ô.
func set_blocked(blocked: bool) -> void:
	_blocked.texture = palette.ghost_blocked
	_blocked.visible = blocked
