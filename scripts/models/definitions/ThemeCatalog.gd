extends RefCounted
class_name ThemeCatalog
## Danh sách theme của game: id, tên hiển thị, hai màu nền (trên/dưới). Mới đổi màu nền; thêm theme chỉ cần thêm một dòng ở đây.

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

static func is_known(id: StringName) -> bool:
	return NAMES.has(id)

static func display_name(id: StringName) -> String:
	return str(NAMES.get(id, NAMES[CANDY]))

static func top_color(id: StringName) -> Color:
	return (BACKGROUNDS.get(id, BACKGROUNDS[CANDY]) as Array)[0] as Color

static func bottom_color(id: StringName) -> Color:
	return (BACKGROUNDS.get(id, BACKGROUNDS[CANDY]) as Array)[1] as Color
