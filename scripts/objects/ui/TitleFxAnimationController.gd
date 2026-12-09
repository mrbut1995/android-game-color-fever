extends BaseAnimationController
class_name TitleFxAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_IDLE: StringName = &"idle"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_IDLE]

## Ba vòng màu xoay chậm và phập phồng, ngôi sao lấp lánh (lặp).
func play_idle() -> void:
	_play(ANIM_IDLE)
