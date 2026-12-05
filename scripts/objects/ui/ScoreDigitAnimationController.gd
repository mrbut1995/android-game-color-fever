extends BaseAnimationController
class_name ScoreDigitAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_ROLL: StringName = &"roll"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_ROLL]

## Chữ số vừa đổi: cuộn lên như tay quay đồng hồ cơ, ô nảy bẹp (mockup SA).
func play_roll() -> void:
	_play(ANIM_ROLL)

func is_roll(animation_name: StringName) -> bool:
	return animation_name == ANIM_ROLL
