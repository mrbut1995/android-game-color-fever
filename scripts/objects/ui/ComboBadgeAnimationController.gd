extends BaseAnimationController
class_name ComboBadgeAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_POP: StringName = &"pop"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_POP]

## Combo tăng (mockup CA): huy hiệu bật to xoay, vòng sóng, hạt sao, chữ COMBO!.
func play_pop() -> void:
	_play(ANIM_POP)
