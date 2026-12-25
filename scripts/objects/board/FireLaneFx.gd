extends Control
class_name FireLaneFx
## View: animation bắn một làn (mockup DF + FA/GA/HB). Khối bay từ ô thanh tới ô board với vệt tàn ảnh và kéo giãn,
## rồi va chạm: cùng màu (FA vỡ mảnh), bị chặn (GA ép dẹt + bụi), màu pha (HB nhả mảnh + khối mới bật lên).
## Các thuộc tính travel/axis_scale/... do AnimationPlayer điều khiển (xem fire_lane_fx.tscn); script chỉ đổi chúng thành vị trí/kích thước.
##
## Scene contract
## Exports:  palette, white_tint, streak_*, shard_*, dust_*, chip_*, result_lift, travel, axis_scale, perp_scale, recoil, target_shake, streak_len, burst
## Emits:    finished
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal finished

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5
## Số màu xen kẽ của hạt nổ khi bóc tầng, và độ làm nhạt của màu thứ ba.
const CHIP_COLOR_COUNT: int = 3
const CHIP_LIGHTEN: float = 0.45
## Ngưỡng `hurt` để đổi sang ảnh hư hại.
const HURT_THRESHOLD: float = 0.5

@export var palette: BlockPalette
## Màu thay cho khối Trắng khi tô hiệu ứng (trắng trên nền sáng không nhìn thấy).
@export var white_tint: Color = Color(1.0, 0.7, 0.81, 1.0)
@export_group("Streak")
@export var streak_height: float = 36.0
@export var streak_base_length: float = 34.0
@export var streak_cell_length: float = 30.0
@export var streak_max_length: float = 110.0
@export_group("Shards (FA)")
@export var shard_count: int = 12
@export var shard_radius: float = 26.0
@export var shard_radius_step: float = 11.0
@export var shard_gravity: float = 60.0
@export var shard_size_min: float = 11.0
@export var shard_size_step: float = 5.0
@export var shard_phase: float = 0.3
@export var shard_spin_deg: float = 220.0
@export_group("Dust (GA)")
@export var dust_count: int = 3
@export var dust_radius: float = 22.0
@export var dust_size: float = 14.0
@export var dust_color: Color = Color(0.84, 0.63, 0.72, 0.8)
@export_group("Chips (HB)")
@export var chip_count: int = 8
@export var chip_radius: float = 58.0
@export var chip_gravity: float = 24.0
@export var chip_size: float = 20.0
@export var chip_fan_deg: float = 40.0
@export var chip_spin_deg: float = 240.0
@export_group("Animated (do AnimationPlayer điều khiển)")
## 0 = ở ô thanh, 1 = tại ô dừng.
@export var travel: float = 0.0:
	set(value):
		travel = value
		_apply()
## Tỉ lệ kéo giãn dọc theo hướng bay.
@export var axis_scale: float = 1.0:
	set(value):
		axis_scale = value
		_apply()
## Tỉ lệ vuông góc với hướng bay.
@export var perp_scale: float = 1.0:
	set(value):
		perp_scale = value
		_apply()
## Lùi lại (px) ngược hướng bay; âm = lao tiếp vào trong.
@export var recoil: float = 0.0:
	set(value):
		recoil = value
		_apply()
## Khối bị va rung (px) dọc hướng bay.
@export var target_shake: float = 0.0:
	set(value):
		target_shake = value
		_apply()
## Độ dài vệt tàn ảnh, 0..1 của độ dài tối đa.
@export var streak_len: float = 0.0:
	set(value):
		streak_len = value
		_apply()
## 0 = khối đích còn nguyên, >= 0.5 = đã bị va trúng nên hiện ảnh hư hại (animation bật ngay lúc va chạm).
@export var hurt: float = 0.0:
	set(value):
		hurt = value
		_apply_hurt()
## Khối còn lại sau khi bóc (HB): 1 = còn ở vị trí tầng cũ (cao hơn ô `stack_offset` px nếu là tầng trên), 0 = đã hạ xuống đúng ô.
@export var result_lift: float = 1.0:
	set(value):
		result_lift = value
		_apply()
## Tiến độ hạt văng ra, 0..1.
@export var burst: float = 0.0:
	set(value):
		burst = value
		_apply()

@onready var _flier: Control = %Flier
@onready var _art: TextureRect = %Art
@onready var _art_top: TextureRect = %ArtTop
@onready var _target_top: TextureRect = %TargetTop
@onready var _result_top: TextureRect = %ResultTop
@onready var _streak: TextureRect = %Streak
@onready var _target: TextureRect = %Target
@onready var _result: TextureRect = %Result
@onready var _flash: Control = %Flash
@onready var _ring: Control = %Ring
@onready var _particles: Control = %Particles
@onready var _anim: FireLaneAnimationController = %AnimationController

var _target_code: int = BlockCodes.EMPTY
## Toạ độ ô của khối còn lại sau khi bóc, và độ cao (px) nó nằm trên ô lúc chưa hạ xuống.
var _result_base: Vector2 = Vector2.ZERO
var _result_lift_px: float = 0.0
## Độ cao (px) của khối bị bóc so với ô (khối tầng trên nằm cao hơn ô).
var _target_lift_px: float = 0.0
var _kind: LaneFx.Kind = LaneFx.Kind.LAND
var _start: Vector2 = Vector2.ZERO
var _stop: Vector2 = Vector2.ZERO
var _target_pos: Vector2 = Vector2.ZERO
var _impact: Vector2 = Vector2.ZERO
var _dir: Vector2 = Vector2.RIGHT
var _horizontal: bool = true
var _cell_size: Vector2 = Vector2.ZERO
var _streak_max: float = 0.0
var _configured: bool = false
var _delay_left: float = 0.0
var _burst_nodes: Array[Control] = []
var _burst_angles: Array[float] = []
var _burst_radii: Array[float] = []
var _burst_spins: Array[float] = []
var _burst_gravity: float = 0.0

func _ready() -> void:
	set_process(false)
	for child in _particles.get_children():
		_burst_nodes.append(child as Control)

## Tâm ô tính theo toạ độ của lớp chứa node này. `target` bỏ qua nếu làn trống.
func setup(fx: LaneFx, start: Vector2, stop: Vector2, target: Vector2, cell_size: Vector2) -> void:
	_kind = fx.kind
	_start = start
	_stop = stop
	_target_pos = target
	_cell_size = cell_size
	_dir = (stop - start).normalized()
	_horizontal = absf(_dir.x) > absf(_dir.y)
	_streak_max = minf(streak_max_length, streak_base_length + float(fx.stop_depth + 1) * streak_cell_length)
	_impact = stop
	if fx.kind == LaneFx.Kind.BLOCKED:
		_impact = (stop + target) * HALF
	elif fx.kind != LaneFx.Kind.LAND:
		_impact = target
	_setup_art(fx)
	_setup_static_nodes(fx)
	_setup_particles(fx)
	_configured = true
	_apply()

## Bắt đầu sau `delay` giây (làn lệch nhau một nhịp ngắn như mockup).
func play(delay: float) -> void:
	_delay_left = delay
	if delay <= 0.0:
		_anim.play_run(_kind)
	else:
		set_process(true)

func _process(delta: float) -> void:
	_delay_left -= delta
	if _delay_left <= 0.0:
		set_process(false)
		_anim.play_run(_kind)

func _setup_art(fx: LaneFx) -> void:
	StackArt.show_code(_art, _art_top, palette, fx.code)
	var tint: Color = _effect_color(fx.code)
	_streak.modulate = Color(tint.r, tint.g, tint.b, _streak.modulate.a)
	var has_target: bool = fx.kind != LaneFx.Kind.LAND
	_target.visible = has_target
	_target_lift_px = 0.0
	_result_lift_px = 0.0
	_target.z_index = 0
	if has_target and fx.kind == LaneFx.Kind.STRIP:
		_setup_strip_art(fx)
	elif has_target:
		StackArt.show_code(_target, _target_top, palette, fx.target_code)
		_target_code = fx.target_code
	_result.visible = fx.kind == LaneFx.Kind.STRIP
	if _result.visible:
		StackArt.show_code(_result, _result_top, palette, fx.result_code)

## Bóc một tầng khỏi khối trộn: `_target` là tầng bị bóc (nổ ra), `_result` là tầng còn lại (hạ xuống/ở nguyên chỗ).
func _setup_strip_art(fx: LaneFx) -> void:
	_target_top.visible = false
	if not BlockCodes.is_stack(fx.target_code):
		## Đích là khối một màu: cả khối nổ ra, phần dư (của khối bắn) hiện tại ô, không hạ xuống.
		_target.texture = palette.texture_for(fx.target_code)
		return
	var popped: int = _popped_color(fx)
	var popped_is_top: bool = popped == BlockCodes.stack_top(fx.target_code)
	_target.texture = palette.texture_for(popped)
	if popped_is_top:
		_target_lift_px = palette.stack_offset
		_target.z_index = 1
	else:
		_result_lift_px = palette.stack_offset

## Màu bị phá ở va chạm bóc tầng: màu chung đầu tiên của khối bắn và khối bị bắn.
func _popped_color(fx: LaneFx) -> int:
	var shared: Array[int] = BlockCodes.shared_colors(fx.code, fx.target_code)
	return shared[0] if not shared.is_empty() else BlockCodes.stack_top(fx.code)

func _setup_static_nodes(fx: LaneFx) -> void:
	_flier.size = _cell_size
	_flier.pivot_offset = _cell_size * HALF
	_art.offset_top = -palette.body_extra_height
	_target.size = _body_size()
	_target.pivot_offset = _body_size() * HALF
	_result.size = _body_size()
	_result.pivot_offset = Vector2(_body_size().x * HALF, _body_size().y)
	_ring.size = _cell_size
	_ring.pivot_offset = _cell_size * HALF
	_ring.position = _impact - _cell_size * HALF
	_flash.pivot_offset = _flash.size * HALF
	_flash.position = _impact - _flash.size * HALF
	_result_base = _target_pos - _cell_size * HALF - _body_lift()
	var ring_color: Color = _effect_color(_popped_color(fx) if fx.kind == LaneFx.Kind.STRIP else fx.code)
	_ring.modulate = Color(ring_color.r, ring_color.g, ring_color.b, _ring.modulate.a)

func _setup_particles(fx: LaneFx) -> void:
	_burst_angles.clear()
	_burst_radii.clear()
	_burst_spins.clear()
	var count: int = 0
	var size: float = 0.0
	var color: Color = _effect_color(fx.code)
	match fx.kind:
		LaneFx.Kind.DESTROY:
			count = mini(shard_count, _burst_nodes.size())
			_burst_gravity = shard_gravity
			for i in count:
				_burst_angles.append(TAU * float(i) / float(count) + shard_phase)
				_burst_radii.append(shard_radius + float(i % 3) * shard_radius_step)
				_burst_spins.append(deg_to_rad(shard_spin_deg) * (1.0 if i % 2 == 0 else -1.0))
		LaneFx.Kind.BLOCKED:
			count = mini(dust_count, _burst_nodes.size())
			size = dust_size
			color = dust_color
			_burst_gravity = 0.0
			var sideways: float = _dir.orthogonal().angle()
			var angles: Array[float] = [sideways, sideways + PI, (-_dir).angle()]
			for i in count:
				_burst_angles.append(angles[i % angles.size()])
				_burst_radii.append(dust_radius)
				_burst_spins.append(0.0)
		LaneFx.Kind.STRIP:
			count = mini(chip_count, _burst_nodes.size())
			size = chip_size
			_burst_gravity = chip_gravity
			for i in count:
				_burst_angles.append(-PI * HALF + (float(i) - float(count - 1) * HALF) * deg_to_rad(chip_fan_deg))
				_burst_radii.append(chip_radius)
				_burst_spins.append(deg_to_rad(chip_spin_deg) * (1.0 if i % 2 == 0 else -1.0))
	for i in _burst_nodes.size():
		var node: Control = _burst_nodes[i]
		node.visible = i < count
		if i >= count:
			continue
		var node_size: float = size if size > 0.0 else shard_size_min + float(i % 2) * shard_size_step
		node.size = Vector2(node_size, node_size)
		node.pivot_offset = node.size * HALF
		if node is TextureRect:
			(node as TextureRect).self_modulate = _chip_color(fx, i) if fx.kind == LaneFx.Kind.STRIP else color

## Khối cao hơn ô `body_extra_height` px về phía trên (khớp BlockCell).
func _body_lift() -> Vector2:
	return Vector2(0.0, palette.body_extra_height)

func _body_size() -> Vector2:
	return _cell_size + _body_lift()

## Hạt nổ của khối trộn bị bóc xen kẽ màu tầng bị bóc, màu tầng còn lại và màu tầng bị bóc nhạt hơn.
func _chip_color(fx: LaneFx, index: int) -> Color:
	var popped: Color = _effect_color(_popped_color(fx))
	match index % CHIP_COLOR_COUNT:
		1:
			return _effect_color(fx.result_code)
		2:
			return popped.lightened(CHIP_LIGHTEN)
		_:
			return popped

func _effect_color(code: int) -> Color:
	if code == BlockCodes.WHITE:
		return white_tint
	return palette.color_for(code)

func _apply_hurt() -> void:
	if not is_node_ready() or _target_code == BlockCodes.EMPTY:
		return
	StackArt.show_hurt(_target, _target_top, palette, _target_code, hurt >= HURT_THRESHOLD)

func _apply() -> void:
	if not _configured or not is_node_ready():
		return
	var center: Vector2 = _start.lerp(_stop, travel) - _dir * recoil
	_flier.position = center - _cell_size * HALF
	_flier.scale = Vector2(axis_scale, perp_scale) if _horizontal else Vector2(perp_scale, axis_scale)
	_streak.size = Vector2(streak_len * _streak_max, streak_height)
	_streak.pivot_offset = Vector2(0.0, streak_height * HALF)
	_streak.position = center - _streak.pivot_offset
	_streak.rotation = (-_dir).angle()
	_target.position = _target_pos - _cell_size * HALF - _body_lift() + _dir * target_shake - Vector2(0.0, _target_lift_px)
	_result.position = _result_base - Vector2(0.0, _result_lift_px * result_lift)
	for i in _burst_angles.size():
		var node: Control = _burst_nodes[i]
		var offset: Vector2 = Vector2.from_angle(_burst_angles[i]) * _burst_radii[i] * burst
		offset.y += _burst_gravity * burst * burst
		node.position = _impact + offset - node.size * HALF
		node.rotation = _burst_spins[i] * burst

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_run(animation_name):
		finished.emit()
