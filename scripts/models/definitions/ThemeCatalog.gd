extends RefCounted
class_name ThemeCatalog
## Danh sách theme của game: id, tên hiển thị, hai màu nền (trên/dưới) và tông màu giao diện (accent).
## Mọi màu hồng/tím của giao diện Candy được chuyển sang tông của theme bằng recolor() (xem ThemeRecolor). Thêm theme = thêm một dòng ở BACKGROUNDS + ACCENTS.

const CANDY: StringName = &"candy"
const MINT: StringName = &"mint"
const NIGHT: StringName = &"night"
const SUNNY: StringName = &"sunny"
const ORDER: Array[StringName] = [CANDY, MINT, NIGHT, SUNNY]
const NAMES: Dictionary = {CANDY: "Candy", MINT: "Mint", NIGHT: "Night", SUNNY: "Sunny"}
const BACKGROUNDS: Dictionary = {
	CANDY: [Color(1, 0.8667, 0.9255, 1), Color(1, 0.9529, 0.8627, 1)],
	MINT: [Color(0.8431, 0.9804, 0.9216, 1), Color(1, 0.9804, 0.9059, 1)],
	NIGHT: [Color(0.2431, 0.1882, 0.4392, 1), Color(0.1569, 0.1216, 0.3137, 1)],
	SUNNY: [Color(1, 0.9137, 0.7059, 1), Color(1, 0.9765, 0.851, 1)],
}

## Tông giao diện: hue đích (0..1), nhân độ bão hòa, nhân độ sáng (chỉ tác động lên màu đậm). Candy = giữ nguyên.
const ACCENTS: Dictionary = {
	CANDY: {},
	MINT: {"hue": 0.4583, "sat": 0.9, "val": 0.82},
	NIGHT: {"hue": 0.75, "sat": 0.8, "val": 1.0},
	SUNNY: {"hue": 0.0778, "sat": 1.0, "val": 0.82},
}
## Họ màu của giao diện Candy được chuyển (hồng/tím): hue ~266..7 độ; hue gốc của màu nhấn là 340 độ.
## Theme nền tối: chữ đặt thẳng trên nền phải sáng.
const DARK_THEMES: Array[StringName] = [NIGHT]
const LIGHT_INK: Color = Color(0.9373, 0.9137, 1.0, 1)
const DARK_INK_MAX_VALUE: float = 0.55
const SOURCE_HUE: float = 0.9444
const FAMILY_MIN_HUE: float = 0.74
const FAMILY_MAX_HUE: float = 0.02
## Các màu trong họ giữ khoảng cách tương đối với hue gốc, thu nhỏ theo hệ số này (chữ tím đậm vẫn khác màu nhấn).
const HUE_SPREAD: float = 0.35
const MIN_SATURATION: float = 0.02
const MIN_VALUE: float = 0.05
const HALF_TURN: float = 0.5

static func is_known(id: StringName) -> bool:
	return NAMES.has(id)

static func display_name(id: StringName) -> String:
	return str(NAMES.get(id, NAMES[CANDY]))

static func top_color(id: StringName) -> Color:
	return (BACKGROUNDS.get(id, BACKGROUNDS[CANDY]) as Array)[0] as Color

static func bottom_color(id: StringName) -> Color:
	return (BACKGROUNDS.get(id, BACKGROUNDS[CANDY]) as Array)[1] as Color

## Chuyển một màu của giao diện Candy sang tông của theme. Màu ngoài họ hồng/tím (trắng, kem, xanh lá, vàng...) giữ nguyên.
static func recolor(color: Color, id: StringName) -> Color:
	var accent: Dictionary = ACCENTS.get(id, {})
	if accent.is_empty() or color.s < MIN_SATURATION or color.v < MIN_VALUE:
		return color
	var hue: float = color.h
	if hue < FAMILY_MIN_HUE and hue > FAMILY_MAX_HUE:
		return color
	var offset: float = wrapf(hue - SOURCE_HUE, -HALF_TURN, HALF_TURN)
	var new_hue: float = fposmod(float(accent["hue"]) + offset * HUE_SPREAD, 1.0)
	var new_sat: float = clampf(color.s * float(accent["sat"]), 0.0, 1.0)
	var new_val: float = clampf(color.v * lerpf(1.0, float(accent["val"]), color.s), 0.0, 1.0)
	return Color.from_hsv(new_hue, new_sat, new_val, color.a)

## Chữ đặt thẳng trên nền: ở theme nền tối, màu chữ tối được đổi sang sáng; màu sáng giữ nguyên.
static func on_background(color: Color, id: StringName) -> Color:
	if not DARK_THEMES.has(id) or color.v > DARK_INK_MAX_VALUE:
		return color
	var light: Color = LIGHT_INK
	light.a = color.a
	return light

## Màu của giao diện (đang theo theme người chơi chọn).
static func current(color: Color) -> Color:
	return recolor(color, StringName(SettingsManager.data.theme_id))
