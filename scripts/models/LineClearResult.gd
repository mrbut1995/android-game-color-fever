extends RefCounted
class_name LineClearResult
## Kết quả quét dãy màu (xoá theo lớp màu).

## Các ô bị đổi (mỗi ô một lần), dùng để dựng hiệu ứng.
var cleared: PackedInt32Array = PackedInt32Array()
## Danh sách (ô, màu bị xoá khỏi ô đó) theo từng dãy; hai mảng song song cùng độ dài.
var removed_cells: PackedInt32Array = PackedInt32Array()
var removed_colors: PackedInt32Array = PackedInt32Array()
var bonus: int = 0
## Số dãy (mỗi dãy một màu trên một hàng hoặc cột).
var lines: int = 0
