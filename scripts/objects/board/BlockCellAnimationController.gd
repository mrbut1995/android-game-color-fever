extends BaseAnimationController
class_name BlockCellAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_IDLE: StringName = &"idle"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_IDLE]

## Rung jelly + chớp mắt lặp mãi; `phase` (0..1) lệch pha để các block không rung cùng nhịp.
func play_idle(phase: float) -> void:
	if _player.current_animation == ANIM_IDLE and _player.is_playing():
		return
	_play(ANIM_IDLE)
	_player.seek(phase * _player.current_animation_length, true)

func stop_idle() -> void:
	if _player.current_animation == ANIM_IDLE:
		_player.stop()
		reset_pose()
