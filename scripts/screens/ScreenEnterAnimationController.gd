extends BaseAnimationController
class_name ScreenEnterAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_ENTER: StringName = &"enter"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_ENTER]

## Màn chơi hiện ra kiểu JA: HUD rơi → Board gợn chéo → Slot trượt ra → Dock trồi lên.
## Áp ngay khung đầu để không lộ một khung hình ở trạng thái đã hiện đủ.
func play_enter() -> void:
	_play(ANIM_ENTER)
	_player.advance(0.0)

func is_enter(animation_name: StringName) -> bool:
	return animation_name == ANIM_ENTER
