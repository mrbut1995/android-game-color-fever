extends BaseAnimationController
class_name PausePopupAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_SHOW: StringName = &"show"
const ANIM_HIDE: StringName = &"hide"
const ANIM_SLEEP: StringName = &"sleep"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_SHOW, ANIM_HIDE, ANIM_SLEEP]

## Hiện (mockup SB): vòng tròn mở từ nút Pause che bàn cờ, nội dung nổi lên trễ nhịp.
## Áp ngay khung đầu để không lộ một khung hình ở trạng thái đã hiện đủ.
func play_show() -> void:
	_play(ANIM_SHOW)
	_player.advance(0.0)

## Tắt: nội dung thu nhỏ rồi vòng tròn thu về nút Pause.
func play_hide() -> void:
	_play(ANIM_HIDE)

## Khối mascot thở chậm, chữ Zzz nhấp nhô (vòng lặp).
func play_sleep() -> void:
	_play(ANIM_SLEEP)

func is_show(animation_name: StringName) -> bool:
	return animation_name == ANIM_SHOW

func is_hide(animation_name: StringName) -> bool:
	return animation_name == ANIM_HIDE
