extends BaseAnimationController
class_name WorldVfxAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_EFFECT: StringName = &"effect"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_EFFECT]

func play_effect() -> void:
	_play(ANIM_EFFECT)
