extends RefCounted
class_name AutoPlayMove
## DEV ONLY (scene autoplay): một thao tác bot muốn làm ở lượt suy nghĩ này.

enum Kind { NONE, PARK, ROTATE, FIRE }

var kind: Kind = Kind.NONE
var side: int = -1
## Chỉ dùng cho ROTATE: +1 / -1 (mỗi lần một nấc, giống một sự kiện quẹt).
var steps: int = 0

func _init(p_kind: Kind = Kind.NONE, p_side: int = -1, p_steps: int = 0) -> void:
	kind = p_kind
	side = p_side
	steps = p_steps
