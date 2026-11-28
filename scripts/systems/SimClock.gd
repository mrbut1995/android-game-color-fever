extends RefCounted
class_name SimClock
## Đồng hồ mô phỏng thuần (không cần Node): cộng dồn delta và phát tick đều đặn.
## Dùng cho game quản lý / idle / độ khó tăng theo thời gian. Có thể tạm dừng, chỉnh tốc độ và lưu/nạp.
##
## Dùng: var clock := SimClock.new(tick_seconds_from_an_export); mỗi frame `clock.advance(delta)`.

signal ticked(tick_index: int)

var tick_seconds: float
## Hệ số tốc độ mô phỏng (1 = thời gian thật).
var speed: float = 1.0
var paused: bool = false
## Tổng thời gian mô phỏng đã trôi qua (giây).
var elapsed: float = 0.0
var tick_count: int = 0

var _accumulator: float = 0.0

func _init(p_tick_seconds: float = 1.0) -> void:
	assert(p_tick_seconds > 0.0, "SimClock: tick_seconds must be > 0")
	tick_seconds = p_tick_seconds

## Tiến thời gian `delta` giây thật. Trả về số tick đã phát.
func advance(delta: float) -> int:
	if paused or delta <= 0.0:
		return 0
	var scaled: float = delta * speed
	elapsed += scaled
	_accumulator += scaled
	var produced: int = 0
	while _accumulator >= tick_seconds:
		_accumulator -= tick_seconds
		tick_count += 1
		produced += 1
		ticked.emit(tick_count)
	return produced

func reset() -> void:
	elapsed = 0.0
	tick_count = 0
	_accumulator = 0.0

func to_dict() -> Dictionary:
	return {"elapsed": elapsed, "tick_count": tick_count, "accumulator": _accumulator}

func from_dict(data: Dictionary) -> void:
	elapsed = float(data.get("elapsed", elapsed))
	tick_count = int(data.get("tick_count", tick_count))
	_accumulator = float(data.get("accumulator", _accumulator))
