extends Control
class_name ParkLaneFx
## View: một khối của Incoming Bar bay từ Dock vào ô Slot (mockup IC "hút nam châm"): lùi đà, lao nhanh dần kèm vệt tàn ảnh,
## ép dẹt khi chạm Slot, vòng sóng hồng + hạt màu khối. Thuộc tính animated do AnimationPlayer điều khiển (park_lane_fx.tscn).
##
## Scene contract
## Exports:  palette, white_tint, ring_color, streak_length, streak_height, particle_*, travel, tilt, axis_scale, perp_scale, streak_len, burst
## Emits:    finished
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal finished

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5

@export var palette: BlockPalette
@export var white_tint: Color = Color(1.0, 0.83, 0.89, 1.0)
@export var ring_color: Color = Color(0.8784, 0.2706, 0.4824, 1.0)
@export_group("Streak")
@export var streak_length: float = 76.0
@export var streak_height: float = 28.0
@export_group("Particles")
@export var particle_radius: float = 28.0
@export var particle_size: float = 6.0
@export var particle_phase: float = 0.3
@export_group("Animated (do AnimationPlayer điều khiển)")
## 0 = ở ô Dock, 1 = tại ô Slot; âm = lùi đà.
@export var travel: float = 0.0:
	set(value):
		travel = value
		_apply()
## 1 = khối xoay theo hướng bay (đang lao), 0 = thẳng hàng.
@export var tilt: float = 0.0:
	set(value):
		tilt = value
		_apply()
@export var axis_scale: float = 1.0:
	set(value):
		axis_scale = value
		_apply()
@export var perp_scale: float = 1.0:
	set(value):
		perp_scale = value
		_apply()
## Độ dài vệt, 0..1 của streak_length.
@export var streak_len: float = 0.0:
	set(value):
		streak_len = value
		_apply()
## Tiến độ hạt văng ra, 0..1.
@export var burst: float = 0.0:
	set(value):
		burst = value
		_apply()

@onready var _flier: Control = %Flier
@onready var _art: TextureRect = %Art
@onready var _art_top: TextureRect = %ArtTop
@onready var _streak: TextureRect = %Streak
@onready var _ring: Control = %Ring
@onready var _particles: Control = %Particles
@onready var _anim: ParkLaneAnimationController = %AnimationController

var _start: Vector2 = Vector2.ZERO
var _stop: Vector2 = Vector2.ZERO
var _dir: Vector2 = Vector2.RIGHT
var _cell_size: Vector2 = Vector2.ZERO
var _configured: bool = false
var _delay_left: float = 0.0
var _nodes: Array[Control] = []

func _ready() -> void:
	set_process(false)
	for child in _particles.get_children():
		_nodes.append(child as Control)

## Toạ độ tính theo lớp chứa node này.
func setup(code: int, start: Vector2, stop: Vector2, cell_size: Vector2) -> void:
	_start = start
	_stop = stop
	_cell_size = cell_size
	_dir = (stop - start).normalized()
	var tint: Color = white_tint if code == BlockCodes.WHITE else palette.color_for(code)
	StackArt.show_code(_art, _art_top, palette, code)
	_streak.modulate = Color(tint.r, tint.g, tint.b, _streak.modulate.a)
	var accent: Color = ThemeCatalog.current(ring_color)
	_ring.modulate = Color(accent.r, accent.g, accent.b, _ring.modulate.a)
	_flier.size = cell_size
	_art.offset_top = -palette.body_extra_height
	_flier.pivot_offset = cell_size * HALF
	_ring.size = cell_size
	_ring.pivot_offset = cell_size * HALF
	_ring.position = stop - cell_size * HALF
	for node in _nodes:
		node.size = Vector2(particle_size, particle_size)
		node.pivot_offset = node.size * HALF
		if node is TextureRect:
			(node as TextureRect).self_modulate = tint
	_configured = true
	_apply()

func play(delay: float) -> void:
	_delay_left = delay
	if delay <= 0.0:
		_anim.play_run()
	else:
		set_process(true)

func _process(delta: float) -> void:
	_delay_left -= delta
	if _delay_left <= 0.0:
		set_process(false)
		_anim.play_run()

func _apply() -> void:
	if not _configured or not is_node_ready():
		return
	var center: Vector2 = _start.lerp(_stop, travel)
	_flier.position = center - _cell_size * HALF
	_flier.rotation = _dir.angle() * tilt
	_flier.scale = Vector2(axis_scale, perp_scale)
	_streak.size = Vector2(streak_len * streak_length, streak_height)
	_streak.pivot_offset = Vector2(0.0, streak_height * HALF)
	_streak.position = center - _streak.pivot_offset
	_streak.rotation = (-_dir).angle()
	var count: int = _nodes.size()
	for i in count:
		var angle: float = TAU * float(i) / float(count) + particle_phase
		var node: Control = _nodes[i]
		node.position = _stop + Vector2.from_angle(angle) * particle_radius * burst - node.size * HALF

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_run(animation_name):
		finished.emit()
