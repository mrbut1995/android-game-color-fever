extends BaseAnimationController
class_name GameOverPopupAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_SHOW: StringName = &"show"
const ANIM_HIDE: StringName = &"hide"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_SHOW, ANIM_HIDE]

## Hiện (mockup TB): màn hồng mở tròn từ giữa bàn cờ, mascot xoay phóng to, vương miện rơi, các hàng trượt vào luân phiên, điểm chạy số.
## Áp ngay khung đầu để không lộ một khung hình ở trạng thái đã hiện đủ.
func play_show() -> void:
	_play(ANIM_SHOW)
	_player.advance(0.0)

## Tắt: nội dung thu nhỏ rồi màn hồng khép tròn lại.
func play_hide() -> void:
	_play(ANIM_HIDE)

func is_show(animation_name: StringName) -> bool:
	return animation_name == ANIM_SHOW

func is_hide(animation_name: StringName) -> bool:
	return animation_name == ANIM_HIDE
