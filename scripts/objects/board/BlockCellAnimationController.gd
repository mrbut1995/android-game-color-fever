extends BaseAnimationController
class_name BlockCellAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_IDLE: StringName = &"idle"
const ANIM_HAPPY: StringName = &"happy"
const ANIM_SCARED: StringName = &"scared"
const ANIM_DROP: StringName = &"drop"
const ANIM_LAND: StringName = &"land"
const ANIM_QUAKE: StringName = &"quake"
const ANIM_GRAY_ON: StringName = &"gray_on"
const ANIM_UNCOLOR: StringName = &"uncolor"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_IDLE, ANIM_HAPPY, ANIM_SCARED, ANIM_DROP, ANIM_LAND, ANIM_QUAKE, ANIM_GRAY_ON, ANIM_UNCOLOR]

## Đung đưa phần trên + chớp mắt lặp mãi; `phase` (0..1) lệch pha để các block không đung đưa cùng nhịp.
func play_idle(phase: float) -> void:
	if _is_running(ANIM_IDLE) or _is_running(ANIM_DROP) or _is_running(ANIM_LAND) or _is_running(ANIM_QUAKE) or _is_running(ANIM_GRAY_ON) or _is_running(ANIM_UNCOLOR):
		return
	_start(ANIM_IDLE)
	_player.seek(phase * _player.current_animation_length, true)

## Nhảy thấp lặp lại (mắt vui do BlockCell đổi).
func play_happy() -> void:
	if _is_running(ANIM_HAPPY):
		return
	_start(ANIM_HAPPY)

## Khối spawn rơi từ trên xuống, bẹp khi chạm ô rồi bật lên (mockup B); xong thì về idle.
func play_drop() -> void:
	_start(ANIM_DROP)
	_player.queue(ANIM_IDLE)

## Khối bắn vừa đáp xuống: chỉ bẹp và bật lại (không rơi).
func play_land() -> void:
	_start(ANIM_LAND)
	_player.queue(ANIM_IDLE)

## Rung chấn khi Revive quét ô viền: nảy lên rồi đáp xuống, xong thì về idle.
func play_quake() -> void:
	_start(ANIM_QUAKE)
	_player.queue(ANIM_IDLE)

## Hết giờ: màu của khối nhạt dần thành xám; xong thì về idle.
func play_gray_on() -> void:
	_start(ANIM_GRAY_ON)
	_player.queue(ANIM_IDLE)

## Hồi sinh khi hết giờ: màu quay lại khối (mockup V1); xong thì về idle.
func play_uncolor() -> void:
	_start(ANIM_UNCOLOR)
	_player.queue(ANIM_IDLE)

## Rung nhẹ liên tục (sắp nổ).
func play_scared() -> void:
	if _is_running(ANIM_SCARED):
		return
	_start(ANIM_SCARED)

## Về tư thế gốc trước khi chạy animation mới: tránh hop/squash/shake còn kẹt lại làm block lệch khi đổi trạng thái giữa chừng.
func _start(animation_name: StringName) -> void:
	_player.play(ANIM_RESET)
	_player.advance(0.0)
	_play(animation_name)

func stop_idle() -> void:
	_player.stop()
	reset_pose()

func _is_running(animation_name: StringName) -> bool:
	return _player.is_playing() and _player.current_animation == animation_name
