extends RefCounted
class_name FireResult
## Kết quả mô phỏng một cú bắn (chưa áp dụng vào GameState).

var board: PackedInt32Array = PackedInt32Array()
## true nếu có làn tràn viền: cú bắn bị Reject và board không đổi.
var rejected: bool = false
var hit_score: int = 0
## Số khối trên thanh đã hủy hoặc bóc lớp thành công (không tính khối Đen).
var hits: int = 0
## Số khối bị phá (DESTROY: hai khối cùng màu triệt tiêu, hoặc khối Trắng phá). Không tính bóc lớp (STRIP), bị chặn, hay khối xoá do đường.
var destroyed: int = 0
## Số ô màu (1..7, không tính Đen) trên thanh.
var color_blocks: int = 0
## Mô tả từng khối trên thanh (theo thứ tự làn) để dựng animation. Rỗng nếu bị Reject.
var lanes: Array[LaneFx] = []

## Perfect Bar: mọi ô màu đều hủy/bóc lớp thành công (GDD 1.3 mục 8.1).
func is_perfect() -> bool:
	return color_blocks > 0 and hits == color_blocks
