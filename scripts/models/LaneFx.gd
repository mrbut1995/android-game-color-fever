extends RefCounted
class_name LaneFx
## Số phận của một khối trên thanh khi bắn. Chỉ để View dựng animation, không ảnh hưởng luật.

enum Kind { LAND, DESTROY, STRIP, BLOCKED }

var lane: int = 0
## Mã khối được bắn.
var code: int = BlockCodes.EMPTY
var kind: Kind = Kind.LAND
## Độ sâu ô mà khối bay dừng lại (0 = sát cửa vào).
var stop_depth: int = 0
## Độ sâu ô bị va (-1 nếu làn trống hoàn toàn).
var target_depth: int = -1
var target_code: int = BlockCodes.EMPTY
## Giá trị ô bị va sau va chạm (0 nếu bị hủy, phần dư còn lại nếu bóc lớp, giữ nguyên nếu bị chặn).
var result_code: int = BlockCodes.EMPTY
## Cả hai bên còn phần dư (SPLIT): phần dư của khối bắn đứng ở ô phía trước ô bị va (độ sâu target_depth - 1). EMPTY nếu không có.
var residual_code: int = BlockCodes.EMPTY
