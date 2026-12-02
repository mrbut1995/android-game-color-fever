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

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_IDLE, ANIM_HAPPY, ANIM_SCARED]

## Đung đưa phần trên + chớp mắt lặp mãi; `phase` (0..1) lệch pha để các block không đung đưa cùng nhịp.
func play_idle(phase: float) -> void:
	if _is_running(ANIM_IDLE):
		return
	_start(ANIM_IDLE)
	_player.seek(phase * _player.current_animation_length, true)

## Nhảy thấp lặp lại (mắt vui do BlockCell đổi).
func play_happy() -> void:
	if _is_running(ANIM_HAPPY):
		return
	_start(ANIM_HAPPY)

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

## Debug: tên animation đang chạy và vị trí hiện tại.
func debug_state() -> String:
	return "%s@%.2f" % [_player.current_animation, _player.current_animation_position]
