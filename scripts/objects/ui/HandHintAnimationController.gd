extends BaseAnimationController
class_name HandHintAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_TAP: StringName = &"tap"
const ANIM_SWIPE_ROTATE: StringName = &"swipe_rotate"
const ANIM_SWIPE_FIRE: StringName = &"swipe_fire"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_TAP, ANIM_SWIPE_ROTATE, ANIM_SWIPE_FIRE]

## Chạm vào Slot trống (lặp lại).
func play_tap() -> void:
	_play(ANIM_TAP)

## Vuốt ngang trên thanh để xoay (lặp lại).
func play_swipe_rotate() -> void:
	_play(ANIM_SWIPE_ROTATE)

## Vuốt từ thanh vào board để bắn (lặp lại).
func play_swipe_fire() -> void:
	_play(ANIM_SWIPE_FIRE)

func stop() -> void:
	_player.stop()
	reset_pose()

func current_animation() -> StringName:
	return _player.current_animation
