extends BaseAnimationController
class_name BootAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_INTRO: StringName = &"intro"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_INTRO]

## Ba vòng đỏ, vàng, lam trượt vào rồi chập lại, chữ bật ra lần lượt, dòng khẩu hiệu hiện, ba chấm nhảy (một lần).
func play_intro() -> void:
	_play(ANIM_INTRO)
