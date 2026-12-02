extends BaseAnimationController
class_name BarDockAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_ENTER: StringName = &"enter"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_ENTER]

## Incoming Bar mới trồi lên từ dưới, bật nhẹ rồi ổn định (mockup IC).
func play_enter() -> void:
	_play(ANIM_ENTER)

## Dừng animation đang chạy (không reset tư thế; View tự đặt tiến độ về 1).
func stop_enter() -> void:
	_player.stop()

func is_enter(animation_name: StringName) -> bool:
	return animation_name == ANIM_ENTER
