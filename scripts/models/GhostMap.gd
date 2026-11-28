extends RefCounted
class_name GhostMap
## Kết quả Ghost Preview: loại lớp hiển thị + mã màu cho từng ô board.
## Thứ tự số của Kind = độ ưu tiên (lớn hơn thắng), khớp GDD 1.3 mục 5.3.

enum Kind { NONE, BEAM, LANDING, SHIFT, DESTROY, WARN }

var kinds: PackedInt32Array = PackedInt32Array()
var colors: PackedInt32Array = PackedInt32Array()
## true nếu có ít nhất 1 làn tràn viền (cú bắn sẽ bị Reject).
var overflow: bool = false

func _init() -> void:
	kinds.resize(BoardSpec.CELL_COUNT)
	colors.resize(BoardSpec.CELL_COUNT)

## Ghi một lớp vào ô; chỉ nhận nếu ưu tiên cao hơn lớp đang có.
func apply(index: int, kind: Kind, color_code: int) -> void:
	if int(kind) > kinds[index]:
		kinds[index] = kind
		colors[index] = color_code
