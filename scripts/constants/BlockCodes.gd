extends RefCounted
class_name BlockCodes
## Mã khối (bitmask 3 màu cơ bản). Khớp GDD 1.3 mục 2.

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

static func is_basic(code: int) -> bool:
	return code == RED or code == BLUE or code == YELLOW

static func is_mixed(code: int) -> bool:
	return code == PURPLE or code == ORANGE or code == GREEN

static func is_lock(code: int) -> bool:
	return code == LOCK

## Ô có khối thật để bắn (không trống, không phải Lock).
static func is_shootable(code: int) -> bool:
	return code != EMPTY and code != LOCK

## Khối trộn vẽ thành hai khối chồng: khối nằm dưới là màu cơ bản có bit thấp nhất (đỏ cho tím/cam, xanh dương cho lục).
## Khối cơ bản/trắng/đen trả về chính nó.
static func stack_bottom(code: int) -> int:
	if not is_mixed(code):
		return code
	return code & -code

## Khối nằm trên của chồng (màu còn lại của khối trộn); khối không trộn trả về chính nó.
static func stack_top(code: int) -> int:
	if not is_mixed(code):
		return code
	return code ^ stack_bottom(code)
