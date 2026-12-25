extends Resource
class_name StageDefinition
## Một giai đoạn độ khó (GDD 1.3 mục 7.1). Giai đoạn áp dụng theo `fireTurn` lúc sinh thanh.

## Lượt cuối cùng của giai đoạn, -1 = không giới hạn.
@export var max_turn: int = 10
## Số khối mỗi thanh: `k_low` với xác suất `k_low_weight`%, ngược lại `k_high`.
@export var k_low: int = 1
@export var k_high: int = 2
@export_range(0, 100) var k_low_weight: int = 55
## Trọng số loại khối: Cơ bản / Pha / Trắng / Đen.
@export var weight_basic: int = 94
@export var weight_mixed: int = 0
@export var weight_white: int = 6
@export var weight_black: int = 0
## Số màu cơ bản dùng ở giai đoạn này (3..6), lấy theo thứ tự `BlockCodes.COLOR_ORDER`. Stack là hai màu khác nhau bất kỳ trong bảng màu này.
@export_range(3, 6) var color_count: int = 3
## Tổng số ô Đen tối đa trên Board + Slot + Dock.
@export var black_cap: int = 0

@export_group("Lock (thanh có ô khoá)")
## Xác suất (%) thanh sinh ra có Lock.
@export_range(0, 100) var lock_chance: int = 0
## Trọng số số Lock trên thanh: 1 / 2 / 3.
@export var lock_weight_1: int = 100
@export var lock_weight_2: int = 0
@export var lock_weight_3: int = 0
@export_group("Board spawn")
## Cứ N cú bắn được chấp nhận thì spawn một lần; 0 = giai đoạn này không spawn.
@export var spawn_every_n: int = 0
## Số khối mỗi lần spawn; `spawn_high_weight`% lần spawn sẽ có `spawn_count_high` khối.
@export var spawn_count: int = 1
@export var spawn_count_high: int = 2
@export_range(0, 100) var spawn_high_weight: int = 0
## Xác suất (%) khối spawn là khối pha / khối Đen.
@export_range(0, 100) var spawn_mixed_chance: int = 0
@export_range(0, 100) var spawn_black_chance: int = 0
