extends BaseAnimationController
class_name ScoreStampAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_STAMP: StringName = &"stamp"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_STAMP]

## Số điểm đóng xuống, màn hình rung nhẹ.
func play_stamp() -> void:
	_play(ANIM_STAMP)

func is_stamp(animation_name: StringName) -> bool:
	return animation_name == ANIM_STAMP
