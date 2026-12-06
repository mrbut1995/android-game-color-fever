extends BaseAnimationController
class_name SettingsPopupAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_SHOW: StringName = &"show"
const ANIM_HIDE: StringName = &"hide"
const ANIM_IDLE: StringName = &"idle"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_SHOW, ANIM_HIDE, ANIM_IDLE]

## Hộp thoại nảy lên giữa màn (áp ngay khung đầu để không lộ khung đã hiện đủ).
func play_show() -> void:
	_play(ANIM_SHOW)
	_player.advance(0.0)

func play_hide() -> void:
	_play(ANIM_HIDE)

## Mascot nhún nhẹ (vòng lặp).
func play_idle() -> void:
	_play(ANIM_IDLE)

func is_show(animation_name: StringName) -> bool:
	return animation_name == ANIM_SHOW

func is_hide(animation_name: StringName) -> bool:
	return animation_name == ANIM_HIDE
