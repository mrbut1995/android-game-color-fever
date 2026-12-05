extends BaseAnimationController
class_name HudFlashAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_FLASH: StringName = &"flash"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_FLASH]

## Chip điểm vừa tới: viền vàng loé ra quanh ô điểm và cả hàng điểm phồng nhẹ (mockup SA).
func play_flash() -> void:
	_play(ANIM_FLASH)
