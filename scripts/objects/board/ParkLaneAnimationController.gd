extends BaseAnimationController
class_name ParkLaneAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_RUN: StringName = &"run"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_RUN]

## Lùi đà, lao vào Slot kèm vệt DF, ép dẹt khi chạm, vòng sóng + hạt (mockup IC).
func play_run() -> void:
	_play(ANIM_RUN)

func is_run(animation_name: StringName) -> bool:
	return animation_name == ANIM_RUN
