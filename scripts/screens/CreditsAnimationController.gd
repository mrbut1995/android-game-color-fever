extends BaseAnimationController
class_name CreditsAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_IDLE: StringName = &"idle"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_IDLE]

## Danh sách credits cuộn lên liên tục; mascot nhảy nhẹ, chữ tiêu đề nhún sóng, ngôi sao lấp lánh (lặp).
func play_idle() -> void:
	_play(ANIM_IDLE)
