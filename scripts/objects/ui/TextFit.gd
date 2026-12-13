extends RefCounted
class_name TextFit
## Helper tĩnh: tìm cỡ chữ lớn nhất (không nhỏ hơn `min_size`) để `text` vừa trong `max_width`.
## Dùng bởi FitLabel / FitButton.
## Scene contract: không gắn vào scene.

const SHRINK_STEP: int = 1

static func fit_size(font: Font, text: String, base_size: int, min_size: int, max_width: float) -> int:
	if font == null or text.is_empty() or max_width <= 0.0:
		return base_size
	var size: int = base_size
	while size > min_size and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x > max_width:
		size -= SHRINK_STEP
	return size

## Bề rộng do designer đặt cho `control` (không phải bề rộng đã nở ra theo nội dung).
static func authored_width(control: Control) -> float:
	var area: Vector2 = control.get_parent_area_size()
	return area.x * (control.anchor_right - control.anchor_left) + (control.offset_right - control.offset_left)
