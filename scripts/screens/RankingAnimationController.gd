extends BaseAnimationController
class_name RankingAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_ENTER: StringName = &"enter"
const ANIM_IDLE: StringName = &"idle"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_ENTER, ANIM_IDLE]

## Ba cột podium trồi lên lần lượt: hạng 2, hạng 1, hạng 3.
func play_enter() -> void:
	_play(ANIM_ENTER)
	_player.advance(0.0)

## Vương miện lắc nhẹ trên đầu hạng 1 (lặp).
func play_idle() -> void:
	_play(ANIM_IDLE)

func is_enter(animation_name: StringName) -> bool:
	return animation_name == ANIM_ENTER
