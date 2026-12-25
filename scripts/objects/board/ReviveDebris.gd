extends Control
class_name ReviveDebris
## View: một khối của ô viền bị hất văng ra ngoài khi Revive (mockup R4). Các thuộc tính travel/spin/grow/alpha do AnimationPlayer điều khiển.
##
## Scene contract
## Exports:  palette, fly_distance, spin_degrees, travel, spin, grow, alpha (AnimationPlayer điều khiển)
## Emits:    finished
## Handlers wired in scene: _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal finished

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5

@export var palette: BlockPalette
## Quãng bay tối đa (px) khi travel = 1.
@export var fly_distance: float = 330.0
## Góc xoay tối đa (độ) khi spin = 1; dấu do `setup` chọn theo thứ tự ô.
@export var spin_degrees: float = 220.0
@export_group("Animated (do AnimationPlayer điều khiển)")
@export var travel: float = 0.0:
	set(value):
		travel = value
		_apply()
@export var spin: float = 0.0:
	set(value):
		spin = value
		_apply()
@export var grow: float = 1.0:
	set(value):
		grow = value
		_apply()
@export var alpha: float = 1.0:
	set(value):
		alpha = value
		_apply()

@onready var _art: TextureRect = %Art
@onready var _art_top: TextureRect = %ArtTop
@onready var _anim: ReviveDebrisAnimationController = %AnimationController

var _origin: Vector2 = Vector2.ZERO
var _dir: Vector2 = Vector2.UP
var _spin_sign: float = 1.0
var _configured: bool = false
var _delay_left: float = 0.0

func _ready() -> void:
	set_process(false)

## `center` và `outward` theo toạ độ lớp chứa node này; `spin_sign` là +1/-1.
func setup(code: int, center: Vector2, cell_size: Vector2, outward: Vector2, spin_sign: float) -> void:
	size = cell_size
	pivot_offset = cell_size * HALF
	_origin = center - cell_size * HALF
	_dir = outward.normalized()
	_spin_sign = spin_sign
	StackArt.show_code(_art, _art_top, palette, code)
	_art.offset_top = -palette.body_extra_height
	_configured = true
	_apply()

func play(delay: float) -> void:
	_delay_left = delay
	if delay <= 0.0:
		_anim.play_fly()
	else:
		set_process(true)

func _process(delta: float) -> void:
	_delay_left -= delta
	if _delay_left <= 0.0:
		set_process(false)
		_anim.play_fly()

func _apply() -> void:
	if not _configured or not is_node_ready():
		return
	position = _origin + _dir * travel * fly_distance
	rotation_degrees = _spin_sign * spin * spin_degrees
	scale = Vector2(grow, grow)
	modulate.a = alpha

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_fly(animation_name):
		finished.emit()
