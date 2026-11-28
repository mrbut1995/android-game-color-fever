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
## Tổng số ô Đen tối đa trên Board + Slot + Dock.
@export var black_cap: int = 0
