extends BaseAnimationController
class_name CompanySplashAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_INTRO: StringName = &"intro"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_INTRO]

## Dây chuyền (CG4): bánh trên rơi, bánh trái lăn vào tông, bánh đứng lăn hai vòng tông tiếp làm cả cụm rung, chữ bị đẩy vào lần lượt, rồi mờ dần (một lần).
func play_intro() -> void:
	_play(ANIM_INTRO)
