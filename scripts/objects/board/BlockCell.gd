extends Control
class_name BlockCell
## View: một ô vuông (ô Board, ô Border Slot hoặc ô Dock) + lớp Ghost Preview phủ lên.
##
## Scene contract
## Exports:  palette (BlockPalette), stack_offset (px khối trên nhích lên so với khối dưới ở khối trộn), is_slot_cell (ô Slot/Dock dùng nền trống đậm hơn), landing_alpha, shift_alpha, destroy_alpha, lean, blink, breathe, glance, hop, shake, squash, drop, appear_alpha, gray (AnimationPlayer điều khiển)
## Emits:    (none)
## Handlers wired in scene: _on_resized, _on_mood_timer_timeout
## Subscribes in code (EventBus/Model): (none)

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5
## Ngưỡng cảnh báo méo hình (debug): tích squash*breathe ngoài khoảng này, hoặc scale/size của ô lệch quá nhiều.
const DISTORT_MIN: float = 0.8
const DISTORT_MAX: float = 1.2
## Độ cao nhảy tối đa (px) được vẽ; vượt thì cắt lại để ô không bay lên.
const HOP_MAX: float = 14.0
## Mỗi ô chỉ cảnh báo tối đa một lần mỗi chừng này mili giây.
const DISTORT_WARN_GAP_MSEC: int = 1000
## Cao độ tâm hai mắt theo tỉ lệ chiều cao ô (khớp SVG block: mắt ở y 35.5 trên 83.17), làm trục chớp mắt.
const EYE_CENTER_Y: float = 0.427

@export var palette: BlockPalette
@export var is_slot_cell: bool = false
## Khối trộn = hai khối chồng khít: khối trên nhích lên chừng này px so với khối dưới (tràn lên ô phía trên).
@export_range(0.0, 24.0, 1.0) var stack_offset: float = 12.0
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
## Mức xám hoá màu của khối (0 = nguyên màu, 1 = xám hẳn). Không nằm trong RESET: giữ nguyên khi animation khác chạy.
@export_range(0.0, 1.0, 0.01) var gray: float = 0.0:
	set(value):
		gray = value
		_set_gray(_under, gray)
		_set_gray(_art, gray)
		_set_gray(_face, gray)
		_set_gray(_eyes, gray)
## Độ cao (px) khối đang lơ lửng phía trên ô khi rơi vào (0 = đã nằm đúng ô).
@export var drop: float = 0.0:
	set(value):
		drop = value
		_apply_pose()
## Độ mờ riêng của thân khối khi xuất hiện (1 = rõ); không đụng `modulate` của cả ô vì animation vào màn đang dùng.
@export_range(0.0, 1.0, 0.01) var appear_alpha: float = 1.0:
	set(value):
		appear_alpha = value
		_apply_pose()
## Ép dọc khi nhảy (1 = bình thường).
@export var squash: float = 1.0:
	set(value):
		squash = value
		_apply_pose()

## Còn bao lâu nữa thì màu bắt đầu quay lại (giây); dùng bởi play_uncolor.
var _uncolor_delay: float = 0.0

@onready var _under: TextureRect = %Under
@onready var _art: TextureRect = %Art
@onready var _eye_rig: Control = %EyeRig
@onready var _face: TextureRect = %Face
@onready var _eyes: TextureRect = %Eyes
@onready var _anim: BlockCellAnimationController = %AnimationController
@onready var _mood_timer: Timer = %MoodTimer

const MOOD_NAMES: PackedStringArray = ["NORMAL", "HAPPY", "SCARED", "SAD", "DIZZY"]

## Cảm xúc của khối: bình thường (idle), vui (nhảy thấp), sợ (sắp nổ, rung).
enum Mood { NORMAL, HAPPY, SCARED, SAD, DIZZY }

var _code: int = BlockCodes.EMPTY
var _mood: Mood = Mood.NORMAL
var _pending_mood: Mood = Mood.NORMAL
## Cảm xúc đã bắt đầu phát animation (-1 = chưa): animation vui chỉ chạy lại khi đổi cảm xúc, không chạy lại mỗi lần vẽ lại ô.
var _last_warn_msec: int = -DISTORT_WARN_GAP_MSEC
var _applied_mood: int = -1
var _body_extra: float = 0.0
## Độ nhích lên của khối trên khi ô đang là khối trộn (0 nếu không).
var _stack_extra: float = 0.0
var _ghost_extra: float = 0.0
var _missing: bool = false
var _pose_offset: Vector2 = Vector2.ZERO
@onready var _ghost: TextureRect = %Ghost
@onready var _ghost_mark: TextureRect = %GhostMark
@onready var _blocked: TextureRect = %Blocked

## Hiển thị khối `code` (0 = ô trống).
func set_code(code: int) -> void:
	if is_slot_cell and code != _code:
		GameLog.info("cell", "%s set_code %d -> %d" % [_tag(), _code, code])
	_code = code
	_missing = false
	_set_under(code)
	if code == BlockCodes.EMPTY:
		_art.texture = palette.slot_empty if is_slot_cell else palette.board_empty
		_show_face(false)
		return
	if code == BlockCodes.LOCK:
		_art.texture = palette.slot_lock
		_show_face(false)
		return
	var look: int = BlockCodes.stack_top(code)
	var body: Texture2D = palette.body_texture_for(look)
	if body == null or palette.eyes_texture_for(look) == null or palette.face_texture_for(look) == null:
		_set_under(BlockCodes.EMPTY)
		_art.texture = palette.texture_for(code)
		_show_face(false)
		return
	_art.texture = body
	_show_face(true)

## Ô của Slot chưa có thanh: khung nét đứt.
func set_missing() -> void:
	_code = BlockCodes.EMPTY
	_missing = true
	_set_under(BlockCodes.EMPTY)
	_art.texture = palette.slot_missing
	_show_face(false)

## Đổi cảm xúc sau `delay` giây (ô lần lượt nhảy theo thứ tự). Gọi lại sẽ huỷ lần chờ trước.
func set_mood(mood: Mood, delay: float = 0.0) -> void:
	var waiting: bool = not _mood_timer.is_stopped()
	if is_slot_cell:
		GameLog.info("mood", "%s set_mood %s delay=%.2f (đang=%s đã_áp=%d chờ=%s/%s)" % [_tag(), MOOD_NAMES[mood], delay, MOOD_NAMES[_mood], _applied_mood, str(waiting), MOOD_NAMES[_pending_mood]])
	if delay > 0.0 and waiting and _pending_mood == mood:
		return
	if not waiting and mood == _mood and _applied_mood == int(mood):
		return
	_mood_timer.stop()
	if delay <= 0.0:
		_mood = mood
		_refresh_face()
		return
	_pending_mood = mood
	_mood_timer.start(delay)

## Chạy lại animation vui từ đầu (sau khi kéo thả xong); chỉ có tác dụng khi đang vui.
func replay_happy(delay: float = 0.0) -> void:
	if _mood != Mood.HAPPY or _code == BlockCodes.EMPTY or not _eye_rig.visible:
		return
	_applied_mood = -1
	_mood_timer.stop()
	if delay <= 0.0:
		_refresh_face()
		return
	_pending_mood = Mood.HAPPY
	_mood_timer.start(delay)

## Mã màu đang hiển thị (0 = ô trống).
func get_code() -> int:
	return _code

func get_mood() -> Mood:
	return _mood

## Tư thế khi xuất hiện: lệch hình (Art/Ghost, không đụng vị trí do Container quản lý), co giãn quanh tâm và độ mờ của cả ô.
func set_enter_pose(offset: Vector2, pose_scale: Vector2, alpha: float) -> void:
	_pose_offset = offset
	_apply_ghost_offsets()
	_apply_pose()
	pivot_offset = size * HALF
	scale = pose_scale
	modulate.a = alpha
	if _code != BlockCodes.EMPTY and (pose_scale.x < DISTORT_MIN or pose_scale.y < DISTORT_MIN):
		_warn_distortion("set_enter_pose scale=%s" % str(pose_scale))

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
		if not _mood_timer.is_stopped():
			_mood_timer.stop()
			_mood = _pending_mood
		_anim.stop_idle()
		_neutral_pose()

## Ô trống/ô thiếu luôn ở tư thế gốc, không để hop/squash/shake của animation cũ còn kẹt lại.
func _neutral_pose() -> void:
	lean = 0.0
	blink = 1.0
	hop = 0.0
	shake = 0.0
	breathe = 1.0
	glance = 0.0
	squash = 1.0
	drop = 0.0
	appear_alpha = 1.0

## Chạy animation khối xuất hiện: `from_above` = rơi từ trên xuống (khối spawn), ngược lại chỉ bẹp khi đáp (khối bắn).
func play_appear(from_above: bool) -> void:
	if _code == BlockCodes.EMPTY or not _eye_rig.visible:
		return
	if from_above:
		_anim.play_drop()
	else:
		_anim.play_land()

## Rung chấn (Revive quét ô viền): ô đang có khối nảy lên rồi đáp xuống.
func play_quake() -> void:
	if _code == BlockCodes.EMPTY or not _eye_rig.visible:
		return
	_anim.play_quake()

## Khối cao hơn ô (kéo lên trên); ô trống giữ đúng kích thước ô.
func _layout_body(has_body: bool) -> void:
	_body_extra = palette.body_extra_height if has_body else 0.0
	_on_resized()
	_apply_pose()

func _refresh_face() -> void:
	if _code == BlockCodes.EMPTY or not _eye_rig.visible:
		return
	var changed: bool = _applied_mood != int(_mood)
	_applied_mood = int(_mood)
	if is_slot_cell:
		GameLog.info("mood", "%s refresh_face %s đổi=%s anim=%s" % [_tag(), MOOD_NAMES[_mood], str(changed), _anim.debug_state()])
	# Vui/sợ: mặt đầy đủ (mắt nằm trong mặt) nên ẩn lớp mắt chấm; bình thường: mặt + mắt chấm để chớp/liếc.
	_eyes.visible = _mood == Mood.NORMAL
	match _mood:
		Mood.HAPPY:
			_face.texture = palette.happy_face_texture_for(BlockCodes.stack_top(_code))
			if changed:
				_anim.play_happy()
		Mood.SCARED:
			_face.texture = palette.scared_face_texture_for(BlockCodes.stack_top(_code))
			_anim.play_scared()
		Mood.SAD:
			_face.texture = palette.sad_face_texture_for(BlockCodes.stack_top(_code))
		Mood.DIZZY:
			_face.texture = palette.dizzy_face_texture_for(BlockCodes.stack_top(_code))
		_:
			_face.texture = palette.face_texture_for(BlockCodes.stack_top(_code))
			_eyes.texture = palette.eyes_texture_for(BlockCodes.stack_top(_code))
			_anim.play_idle(randf())

func _apply_pose() -> void:
	if not is_node_ready():
		return
	var live: bool = _code != BlockCodes.EMPTY
	var raw_y: float = squash * breathe
	var body_y: float = clampf(raw_y, DISTORT_MIN, DISTORT_MAX) if live else 1.0
	var hop_px: float = clampf(hop, 0.0, HOP_MAX)
	if live and (not is_equal_approx(raw_y, body_y) or not is_equal_approx(hop, hop_px)):
		_warn_distortion("squash*breathe=%.3f (squash=%.3f breathe=%.3f hop=%.2f)" % [raw_y, squash, breathe, hop])
	var squash_scale: Vector2 = Vector2(1.0 + (1.0 - squash) * HALF, body_y) if live else Vector2.ONE
	var offset: Vector2 = _pose_offset + (Vector2(shake, -hop_px - drop) if live else Vector2.ZERO)
	var body_offset: Vector2 = offset + Vector2(0.0, -_body_extra)
	var top_offset: Vector2 = body_offset + Vector2(0.0, -_stack_extra)
	_set_anchored_offsets(_under, body_offset, offset)
	_set_anchored_offsets(_art, top_offset, offset + Vector2(0.0, -_stack_extra))
	_set_anchored_offsets(_eye_rig, top_offset, offset + Vector2(0.0, -_stack_extra))
	_under.scale = squash_scale
	_under.modulate.a = appear_alpha
	_art.scale = squash_scale
	_art.modulate.a = appear_alpha
	_eye_rig.modulate.a = appear_alpha
	_eye_rig.scale = squash_scale
	_eyes.scale = Vector2(1.0, blink)
	_eyes.position = Vector2(glance * size.x, 0.0)
	_set_lean(_art, lean)
	_set_lean(_face, lean)
	_set_lean(_eyes, lean)

## Đặt một Control phủ kín ô (anchor 0..1) lệch `top_left` ở cạnh trên/trái và `bottom_right` ở cạnh dưới/phải.
## Chỉ dùng offset tuyệt đối, KHÔNG dùng `position`: `position` trên Control có anchor kéo theo cả offset trên lẫn dưới,
## nên khi nơi khác ghi đè riêng `offset_top` (ví dụ lúc đang nhảy) thì cạnh dưới còn lệch và khối bị co cao dần.
## Chiều cao khối = size.y + (bottom_right.y - top_left.y) = size.y + _body_extra, luôn cố định dù hop/pose là bao nhiêu.
func _set_anchored_offsets(node: Control, top_left: Vector2, bottom_right: Vector2) -> void:
	node.offset_left = top_left.x
	node.offset_top = top_left.y
	node.offset_right = bottom_right.x
	node.offset_bottom = bottom_right.y

## Khối ma cao hơn ô `_ghost_extra` px, dịch theo tư thế vào màn (`_pose_offset`).
func _apply_ghost_offsets() -> void:
	_set_anchored_offsets(_ghost, _pose_offset + Vector2(0.0, -_ghost_extra), _pose_offset)

## Tên ngắn của ô cho log: 3 đoạn cuối của đường dẫn node (ví dụ TopSlot/Cells/@BlockCell@12).
func _tag() -> String:
	var parts: PackedStringArray = str(get_path()).split("/")
	return "/".join(parts.slice(maxi(parts.size() - 3, 0)))

## Một dòng mô tả toàn bộ tư thế hiện tại của ô (để log).
func debug_snapshot() -> String:
	return "code=%d mood=%s applied=%d anim=%s cell_scale=%s size=%s mod_a=%.2f art_scale=%s art_pos=%s squash=%.3f breathe=%.3f hop=%.2f blink=%.2f shake=%.2f pose_off=%s" % [
		_code, MOOD_NAMES[_mood], _applied_mood, _anim.debug_state(), str(scale), str(size), modulate.a,
		str(_art.scale), str(_art.position), squash, breathe, hop, blink, shake, str(_pose_offset)]

## Debug: ghi cảnh báo (Output/Debugger) khi một ô bị méo, kèm animation đang chạy để lần ra nguyên nhân.
func _warn_distortion(what: String) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_warn_msec < DISTORT_WARN_GAP_MSEC:
		return
	_last_warn_msec = now
	GameLog.warn("méo", "%s %s | %s" % [_tag(), what, debug_snapshot()])
	push_warning("BlockCell méo hình: %s | code=%d mood=%d anim=%s scale=%s size=%s path=%s" % [what, _code, int(_mood), _anim.debug_state(), str(scale), str(size), str(get_path())])

func _set_gray(node: TextureRect, amount: float) -> void:
	if node == null:
		return
	var mat: ShaderMaterial = node.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("gray", amount)

## Hết giờ: khối xám dần (đứng hình).
func play_gray_on() -> void:
	if _code != BlockCodes.EMPTY and _eye_rig.visible:
		_anim.play_gray_on()
	else:
		gray = 1.0

## Hồi sinh: sau `delay` giây màu quay lại khối.
func play_uncolor(delay: float) -> void:
	_uncolor_delay = delay
	if delay > 0.0:
		set_process(true)
	else:
		_run_uncolor()

func _ready() -> void:
	set_process(false)

func _process(delta: float) -> void:
	_uncolor_delay -= delta
	if _uncolor_delay <= 0.0:
		set_process(false)
		_run_uncolor()

func _run_uncolor() -> void:
	if _code != BlockCodes.EMPTY and _eye_rig.visible:
		_anim.play_uncolor()
	else:
		gray = 0.0

func _set_lean(node: TextureRect, amount: float) -> void:
	var mat: ShaderMaterial = node.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("lean", amount)

func _on_mood_timer_timeout() -> void:
	if is_slot_cell:
		GameLog.info("mood", "%s hết giờ chờ -> %s" % [_tag(), MOOD_NAMES[_pending_mood]])
	_mood = _pending_mood
	_refresh_face()

func _on_resized() -> void:
	if not is_node_ready():
		return
	var body_size: Vector2 = Vector2(size.x, size.y + _body_extra)
	if _code != BlockCodes.EMPTY and size.y < custom_minimum_size.y * DISTORT_MIN:
		_warn_distortion("ô bị ép thấp: size=%s" % str(size))
	var bottom: Vector2 = Vector2(body_size.x * HALF, body_size.y)
	_under.pivot_offset = bottom
	_art.pivot_offset = bottom
	_eye_rig.pivot_offset = bottom
	_eyes.pivot_offset = Vector2(body_size.x * HALF, body_size.y * EYE_CENTER_Y)
	for node in [_under, _art, _face, _eyes]:
		var mat: ShaderMaterial = (node as TextureRect).material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("span", size.x)

func _show_ghost_block(color_code: int, alpha: float, kind: GhostMap.Kind) -> void:
	_ghost_extra = palette.body_extra_height
	_apply_ghost_offsets()
	_ghost.texture = palette.texture_for(color_code)
	_ghost.modulate = Color(1.0, 1.0, 1.0, alpha)
	_ghost.visible = true
	_ghost_mark.texture = palette.ghost_texture(kind)
	_ghost_mark.visible = true

## Khối bắn của làn này bị chặn: nền đỏ + ký hiệu cấm phủ lên ô.
func set_blocked(blocked: bool) -> void:
	_blocked.texture = palette.ghost_blocked
	_blocked.visible = blocked

## Khối trộn: bật khối dưới (màu cơ bản thứ nhất) nằm trong ô, khối trên nhích lên `stack_offset`; mã khác tắt khối dưới.
func _set_under(code: int) -> void:
	var mixed: bool = BlockCodes.is_mixed(code)
	_under.visible = mixed
	_stack_extra = stack_offset if mixed else 0.0
	if mixed:
		_under.texture = palette.texture_for(BlockCodes.stack_bottom(code))
