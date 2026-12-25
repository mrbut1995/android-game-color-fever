extends RefCounted
class_name BlockCodes
## Mã khối. Mỗi màu cơ bản có một mã riêng (1..6), Trắng/Đen/Lock là mã đặc biệt (7..9).
## Khối stack = hai màu khác nhau chồng lên nhau, mã = màu dưới | (màu trên << 4) với màu dưới < màu trên (>= 17, không trùng mã nào ở trên).

const EMPTY: int = 0
const RED: int = 1
const BLUE: int = 2
const PURPLE: int = 3
const YELLOW: int = 4
const ORANGE: int = 5
const GREEN: int = 6
const WHITE: int = 7
const BLACK: int = 8
## Ô khoá: chỉ tồn tại trên thanh (Slot/Dock), không bao giờ nằm trên board. Trong luật bắn coi như ô trống.
const LOCK: int = 9

## Thứ tự thêm màu theo giai đoạn: 3 màu đầu, rồi Cam, Lục, Tím.
const COLOR_ORDER: Array[int] = [RED, BLUE, YELLOW, ORANGE, GREEN, PURPLE]
## Dịch bit để cất màu trên của stack.
const STACK_SHIFT: int = 4
const STACK_LOW_MASK: int = 15

## Khối một màu (1..6).
static func is_basic(code: int) -> bool:
	return code >= RED and code <= GREEN and code != WHITE and code != BLACK

## Khối stack hai màu.
static func is_stack(code: int) -> bool:
	return code > LOCK and (code & STACK_LOW_MASK) != 0 and (code >> STACK_SHIFT) != 0

## Khối có màu (một màu hoặc stack).
static func is_color(code: int) -> bool:
	return is_basic(code) or is_stack(code)

static func is_lock(code: int) -> bool:
	return code == LOCK

## Ô có khối thật để bắn (không trống, không phải Lock).
static func is_shootable(code: int) -> bool:
	return code != EMPTY and code != LOCK

## Tạo stack từ hai màu cơ bản khác nhau (thứ tự tuỳ ý).
static func make_stack(first: int, second: int) -> int:
	return mini(first, second) | (maxi(first, second) << STACK_SHIFT)

## Màu nằm dưới của stack; khối khác trả về chính nó.
static func stack_bottom(code: int) -> int:
	if not is_stack(code):
		return code
	return code & STACK_LOW_MASK

## Màu nằm trên của stack; khối khác trả về chính nó.
static func stack_top(code: int) -> int:
	if not is_stack(code):
		return code
	return code >> STACK_SHIFT

## Các màu của khối (rỗng với ô trống, Trắng, Đen, Lock).
static func colors_of(code: int) -> Array[int]:
	var result: Array[int] = []
	if is_basic(code):
		result.append(code)
	elif is_stack(code):
		result.append(stack_bottom(code))
		result.append(stack_top(code))
	return result

static func has_color(code: int, color: int) -> bool:
	return colors_of(code).has(color)

## Khối còn lại sau khi bỏ màu `color`: stack còn màu kia thành khối cơ bản, khối cơ bản cùng màu thành ô trống; khối không có màu đó giữ nguyên.
static func without_color(code: int, color: int) -> int:
	var rest: Array[int] = colors_of(code)
	if not rest.has(color):
		return code
	rest.erase(color)
	return EMPTY if rest.is_empty() else rest[0]

## Các màu chung của hai khối.
static func shared_colors(a: int, b: int) -> Array[int]:
	var result: Array[int] = []
	var other: Array[int] = colors_of(b)
	for color in colors_of(a):
		if other.has(color):
			result.append(color)
	return result
