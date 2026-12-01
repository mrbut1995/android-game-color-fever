extends BaseAnimationController
class_name ClearCelebrationAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_CELEBRATE: StringName = &"celebrate"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_CELEBRATE]

## Pháo giấy nổ và chữ CLEAR! bật ra.
func play_celebrate() -> void:
	_play(ANIM_CELEBRATE)

func is_celebrate(animation_name: StringName) -> bool:
	return animation_name == ANIM_CELEBRATE
