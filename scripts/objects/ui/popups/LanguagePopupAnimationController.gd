extends BaseAnimationController
class_name LanguagePopupAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_SHOW: StringName = &"show"
const ANIM_HIDE: StringName = &"hide"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_SHOW, ANIM_HIDE]

## Thẻ thả từ trên xuống, nảy nhẹ rồi yên; nền mờ dần hiện (áp ngay khung đầu để không lộ khung cuối).
func play_show() -> void:
	_play(ANIM_SHOW)
	_player.advance(0.0)

## Thẻ rung xuống một chút rồi bay lên khỏi màn; nền tan dần.
func play_hide() -> void:
	_play(ANIM_HIDE)

func is_show(animation_name: StringName) -> bool:
	return animation_name == ANIM_SHOW

func is_hide(animation_name: StringName) -> bool:
	return animation_name == ANIM_HIDE
