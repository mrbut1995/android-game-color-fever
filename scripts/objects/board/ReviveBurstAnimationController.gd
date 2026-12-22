extends BaseAnimationController
class_name ReviveBurstAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_BURST: StringName = &"burst"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_BURST]

## Quầng sáng nở từ tâm ra rồi tan.
func play_burst() -> void:
	_play(ANIM_BURST)

func is_burst(animation_name: StringName) -> bool:
	return animation_name == ANIM_BURST
