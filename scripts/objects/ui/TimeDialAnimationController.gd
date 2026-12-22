extends BaseAnimationController
class_name TimeDialAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_URGENT: StringName = &"urgent"
const ANIM_REFILL: StringName = &"refill"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_URGENT, ANIM_REFILL]

## Rung và đập nhịp lặp lại khi sắp hết giờ.
func play_urgent() -> void:
	_play(ANIM_URGENT)

func stop_urgent() -> void:
	_player.stop()
	reset_pose()

## Vòng nạp đầy lại rồi toé vòng sáng.
func play_refill() -> void:
	_play(ANIM_REFILL)

func is_refill(animation_name: StringName) -> bool:
	return animation_name == ANIM_REFILL
