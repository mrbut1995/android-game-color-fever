extends CanvasLayer
## Chuyển cảnh ngẫu nhiên giữa 6 kiểu (khối mascot che phần giữa màn, phần còn lại phủ lớp kem mờ).
## SceneManager gọi `await cover()` trước khi đổi scene và `await reveal()` sau khi scene mới đã vào cây.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _root: Control = %Root
@onready var _anim: TransitionAnimationController = %AnimationController

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _last_variant: StringName = &""
var _variant: StringName = &""

func _ready() -> void:
	_rng.randomize()
	_set_active(false)

## Chọn ngẫu nhiên một kiểu, không lặp lại kiểu vừa dùng.
func pick_variant() -> StringName:
	var pool: Array[StringName] = []
	for variant in TransitionAnimationController.VARIANTS:
		if variant != _last_variant:
			pool.append(variant)
	_last_variant = pool[_rng.randi_range(0, pool.size() - 1)]
	return _last_variant

## Che kín màn hình. Xong lúc nào thì scene bên dưới đổi được lúc đó.
func cover() -> void:
	_variant = pick_variant()
	_set_active(true)
	_anim.play_in(_variant)
	await _wait(TransitionAnimationController.in_name(_variant))

## Mở màn hình ra bằng đúng kiểu đã dùng lúc che.
func reveal() -> void:
	if _variant == &"":
		return
	_anim.play_out(_variant)
	await _wait(TransitionAnimationController.out_name(_variant))
	_anim.reset_pose()
	_set_active(false)
	_variant = &""

func is_covering() -> bool:
	return _root.visible

func _wait(animation_name: StringName) -> void:
	var finished: StringName = await _anim.animation_finished
	while finished != animation_name:
		finished = await _anim.animation_finished

func _set_active(active: bool) -> void:
	_root.visible = active
	_root.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
