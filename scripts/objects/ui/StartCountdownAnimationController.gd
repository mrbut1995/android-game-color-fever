extends BaseAnimationController
class_name StartCountdownAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_COUNT: StringName = &"count"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_COUNT]

## 3 → 2 → 1 → GO! rồi lỗ sáng bung rộng.
func play_count() -> void:
	_play(ANIM_COUNT)
	_player.advance(0.0)

func stop() -> void:
	_player.stop()
	reset_pose()

func is_count(animation_name: StringName) -> bool:
	return animation_name == ANIM_COUNT
