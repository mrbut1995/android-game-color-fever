extends Resource
class_name EnterProfile
## Đường cong "xuất hiện" của một phần tử UI (mockup JA/IC): lệch vị trí, co giãn và độ mờ theo tiến độ 0..1.
## Dữ liệu nằm trong data/config/enter/*.tres; View chỉ lấy mẫu rồi áp lên node.

## Các mốc tiến độ tăng dần, bắt đầu 0 và kết thúc 1.
@export var times: PackedFloat32Array = PackedFloat32Array([0.0, 1.0])
## Hệ số nhân vector lệch gốc (1 = đang ở điểm xuất phát, 0 = về chỗ) tại từng mốc.
@export var offset: PackedFloat32Array = PackedFloat32Array([0.0, 0.0])
@export var scale_x: PackedFloat32Array = PackedFloat32Array([1.0, 1.0])
@export var scale_y: PackedFloat32Array = PackedFloat32Array([1.0, 1.0])
## Độ nhanh hiện alpha so với tiến độ (2 = hiện đủ ở nửa đường).
@export var alpha_gain: float = 2.0

## Hợp lệ: các mảng cùng độ dài với `times`, mốc tăng dần từ 0 đến 1, tư thế cuối là nguyên trạng.
func is_valid() -> bool:
	var count: int = times.size()
	if count < 2 or offset.size() != count or scale_x.size() != count or scale_y.size() != count:
		return false
	if not is_equal_approx(times[0], 0.0) or not is_equal_approx(times[count - 1], 1.0):
		return false
	for k in range(1, count):
		if times[k] <= times[k - 1]:
			return false
	return is_zero_approx(offset[count - 1]) and is_equal_approx(scale_x[count - 1], 1.0) and is_equal_approx(scale_y[count - 1], 1.0)

func offset_at(progress: float) -> float:
	return _sample(offset, progress)

func scale_at(progress: float) -> Vector2:
	return Vector2(_sample(scale_x, progress), _sample(scale_y, progress))

func alpha_at(progress: float) -> float:
	return clampf(progress * alpha_gain, 0.0, 1.0)

## Nội suy tuyến tính `values` theo `times`.
func _sample(values: PackedFloat32Array, progress: float) -> float:
	var p: float = clampf(progress, 0.0, 1.0)
	for k in range(1, times.size()):
		if p <= times[k]:
			var span: float = times[k] - times[k - 1]
			return lerpf(values[k - 1], values[k], (p - times[k - 1]) / span)
	return values[values.size() - 1]
