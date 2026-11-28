extends BaseAnimationController
class_name GhostLaneAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_SHOW: StringName = &"show"
const ANIM_IDLE: StringName = &"idle"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_SHOW, ANIM_IDLE]

## Dải mọc ra từ phía Slot.
func play_show() -> void:
	_play(ANIM_SHOW)

## Vệt sáng quét lặp (animation lặp, không bao giờ phát animation_finished).
func play_idle() -> void:
	_play(ANIM_IDLE)

func is_show(animation_name: StringName) -> bool:
	return animation_name == ANIM_SHOW
