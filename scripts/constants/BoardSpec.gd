extends RefCounted
class_name BoardSpec
## Hằng số hình học của bàn chơi (GDD 1.3 mục 3): lưới 5x5, thanh 1x5, 4 Border Slot.

const GRID_SIZE: int = 5
const CELL_COUNT: int = 25
const BAR_SIZE: int = 5
const SLOT_COUNT: int = 4

## Chỉ số 4 Border Slot. Thứ tự này cũng là thứ tự slot hiển thị trong CrossArena.
const TOP: int = 0
const RIGHT: int = 1
const BOTTOM: int = 2
const LEFT: int = 3
