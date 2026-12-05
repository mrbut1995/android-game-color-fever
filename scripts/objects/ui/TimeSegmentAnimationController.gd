extends BaseAnimationController
class_name TimeSegmentAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_DRAIN: StringName = &"drain"
const ANIM_DRAIN_ALT: StringName = &"drain_alt"
const ANIM_WARN: StringName = &"warn"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_DRAIN, ANIM_DRAIN_ALT, ANIM_WARN]

## Đoạn vừa cạn (mockup TA): phồng cao lên, nghiêng rồi bật bay đi và mờ dần; `to_right` chọn hướng bay.
func play_drain(to_right: bool = false) -> void:
	_play(ANIM_DRAIN_ALT if to_right else ANIM_DRAIN)

## Sắp hết giờ: đoạn cuối còn lại đập nhịp liên tục.
func play_warn() -> void:
	_play(ANIM_WARN)
