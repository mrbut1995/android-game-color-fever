extends BaseAnimationController
class_name FireLaneAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_RUN_LAND: StringName = &"run_land"
const ANIM_RUN_DESTROY: StringName = &"run_destroy"
const ANIM_RUN_BLOCKED: StringName = &"run_blocked"
const ANIM_RUN_STRIP: StringName = &"run_strip"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_RUN_LAND, ANIM_RUN_DESTROY, ANIM_RUN_BLOCKED, ANIM_RUN_STRIP]

## Bay + va chạm theo kiểu va chạm: FA (cùng màu), GA (bị chặn), HB (màu pha), hoặc chỉ đáp xuống.
func play_run(kind: LaneFx.Kind) -> void:
	match kind:
		LaneFx.Kind.DESTROY:
			_play(ANIM_RUN_DESTROY)
		LaneFx.Kind.BLOCKED:
			_play(ANIM_RUN_BLOCKED)
		LaneFx.Kind.STRIP:
			_play(ANIM_RUN_STRIP)
		_:
			_play(ANIM_RUN_LAND)

func is_run(animation_name: StringName) -> bool:
	return animation_name != ANIM_RESET
