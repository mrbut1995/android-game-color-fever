extends BaseAnimationController
class_name TransitionAnimationController
## Chạy 6 kiểu chuyển cảnh (mỗi kiểu có animation vào "<kiểu>_in" và ra "<kiểu>_out").
##
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

## Cột rơi, hàng trượt, thành phố khối, nở từ tâm, xếp khối, lật sóng.
const VARIANTS: Array[StringName] = [&"drop", &"slide", &"skyline", &"bloom", &"stack", &"wave"]
const SUFFIX_IN: String = "_in"
const SUFFIX_OUT: String = "_out"

static func in_name(variant: StringName) -> StringName:
	return StringName(String(variant) + SUFFIX_IN)

static func out_name(variant: StringName) -> StringName:
	return StringName(String(variant) + SUFFIX_OUT)

func _required_animations() -> Array[StringName]:
	var names: Array[StringName] = [ANIM_RESET]
	for variant in VARIANTS:
		names.append(in_name(variant))
		names.append(out_name(variant))
	return names

func has_variant(variant: StringName) -> bool:
	return _player.has_animation(in_name(variant)) and _player.has_animation(out_name(variant))

## Che kín màn hình theo kiểu `variant`.
func play_in(variant: StringName) -> void:
	_play(in_name(variant))
	_player.advance(0.0)

## Mở màn hình ra theo kiểu `variant`.
func play_out(variant: StringName) -> void:
	_play(out_name(variant))
	_player.advance(0.0)
