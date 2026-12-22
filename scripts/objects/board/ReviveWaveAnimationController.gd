extends BaseAnimationController
class_name ReviveWaveAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_SWEEP: StringName = &"sweep"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_SWEEP]

## Làn sáng quét từ trên xuống dưới.
func play_sweep() -> void:
	_play(ANIM_SWEEP)

func is_sweep(animation_name: StringName) -> bool:
	return animation_name == ANIM_SWEEP
