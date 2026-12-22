extends BaseAnimationController
class_name ReviveDebrisAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_FLY: StringName = &"fly"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_FLY]

## Lùi nhẹ lấy đà rồi bị hất văng ra ngoài, xoay và mờ dần (mockup R4).
func play_fly() -> void:
	_play(ANIM_FLY)

func is_fly(animation_name: StringName) -> bool:
	return animation_name == ANIM_FLY
