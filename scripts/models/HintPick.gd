extends RefCounted
class_name HintPick
## Kết quả chọn hint tay: loại hướng dẫn và Slot cần chỉ vào.

enum Kind { NONE, PARK, ROTATE, FIRE }

## Khoá thao tác người chơi đã làm trong ván (HintDirector).
const KEY_PARK: String = "park"
const KEY_ROTATE: String = "rotate"
const KEY_FIRE: String = "fire"

var kind: Kind = Kind.NONE
var side: int = -1

func _init(p_kind: Kind = Kind.NONE, p_side: int = -1) -> void:
	kind = p_kind
	side = p_side

static func key_for(p_kind: Kind) -> String:
	match p_kind:
		Kind.PARK:
			return KEY_PARK
		Kind.ROTATE:
			return KEY_ROTATE
		Kind.FIRE:
			return KEY_FIRE
	return ""
