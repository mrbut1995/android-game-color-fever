extends BaseAnimationController
class_name SlotAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_SHAKE_H: StringName = &"shake_h"
const ANIM_SHAKE_V: StringName = &"shake_v"
const ANIM_SHOW_EMPTY: StringName = &"show_empty"
const ANIM_HIDE_EMPTY: StringName = &"hide_empty"
const ANIM_ROTATE: StringName = &"rotate"

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_SHAKE_H, ANIM_SHAKE_V, ANIM_SHOW_EMPTY, ANIM_HIDE_EMPTY, ANIM_ROTATE]

## Reject: rung thanh theo chiều dài Slot.
func play_shake(vertical: bool) -> void:
	_play(ANIM_SHAKE_V if vertical else ANIM_SHAKE_H)

## Các ô trống của Slot lần lượt hiện ra (trước khi Incoming Bar bay vào).
func play_show_empty() -> void:
	_play(ANIM_SHOW_EMPTY)

## Các ô trống lần lượt ẩn đi (sau khi bắn).
func play_hide_empty() -> void:
	_play(ANIM_HIDE_EMPTY)

## Xoay vòng một nấc (mockup RD): các khối trượt, kéo giãn rồi snap đàn hồi.
func play_rotate() -> void:
	_play(ANIM_ROTATE)

func is_show_empty(animation_name: StringName) -> bool:
	return animation_name == ANIM_SHOW_EMPTY

func is_hide_empty(animation_name: StringName) -> bool:
	return animation_name == ANIM_HIDE_EMPTY

func is_rotate(animation_name: StringName) -> bool:
	return animation_name == ANIM_ROTATE

## Animation xoay còn đang chạy.
func is_rotating() -> bool:
	return _player.is_playing() and _player.current_animation == ANIM_ROTATE
