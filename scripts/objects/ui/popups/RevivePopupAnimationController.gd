extends BaseAnimationController
class_name RevivePopupAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_SHOW: StringName = &"show"
const ANIM_HIDE: StringName = &"hide"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_SHOW, ANIM_HIDE]

## Hiện (mockup RD1): màn hồng rơi từ trên xuống, mascot rơi xuống rồi nảy bẹp, các phần tử bật lò xo lần lượt.
## Áp ngay khung đầu để không lộ một khung hình ở trạng thái đã hiện đủ.
func play_show() -> void:
	_play(ANIM_SHOW)
	_player.advance(0.0)

## Tắt: các phần tử thu nhỏ rồi chìm xuống, mascot và màn hồng bay lên.
func play_hide() -> void:
	_play(ANIM_HIDE)

func is_show(animation_name: StringName) -> bool:
	return animation_name == ANIM_SHOW

func is_hide(animation_name: StringName) -> bool:
	return animation_name == ANIM_HIDE
