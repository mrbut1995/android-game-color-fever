extends Resource
class_name BlockPalette
## Bảng hình + màu cho khối và lớp Ghost Preview. Thay SVG placeholder bằng art thật ở data/config/block_palette.tres.

## Texture của mã 1..8 (index = mã - 1).
@export var block_textures: Array[Texture2D] = []
## Màu đại diện của mã 1..8 (dùng để nhuộm lớp ghost), cùng thứ tự.
@export var block_colors: Array[Color] = []
## Texture hư hại (nứt, méo, một mắt nheo) của mã 1..8, cùng thứ tự: dùng cho khối đích bị phá.
@export var damaged_textures: Array[Texture2D] = []
## Thân block không mắt và lớp mắt riêng của mã 1..8, cùng thứ tự: BlockCell ghép lại để chớp mắt và rung jelly.
@export var body_textures: Array[Texture2D] = []
@export var eye_textures: Array[Texture2D] = []
## Mắt vui (^ ^) và mắt sợ (to + giọt mồ hôi) của mã 1..8, cùng thứ tự.
@export var happy_eye_textures: Array[Texture2D] = []
@export var scared_eye_textures: Array[Texture2D] = []
## Khối cao hơn ô bao nhiêu px (kéo dài lên phía trên, đáy giữ nguyên); ô trống không bị ảnh hưởng.
@export var body_extra_height: float = 2.0
@export var board_empty: Texture2D
@export var slot_empty: Texture2D
@export var slot_missing: Texture2D
@export var ghost_beam: Texture2D
@export var ghost_landing: Texture2D
@export var ghost_shift: Texture2D
@export var ghost_destroy: Texture2D
@export var ghost_warn: Texture2D
## Khối bắn bị chặn: nền đỏ + ký hiệu cấm, phủ lên ô thanh đang kéo.
@export var ghost_blocked: Texture2D
## Màu làn đường bắn của mã 1..8 (khối Trắng/Đen đổi màu để nhìn rõ trên nền sáng), cùng thứ tự.
@export var path_colors: Array[Color] = []

func texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK:
		return null
	return block_textures[code - 1]

func damaged_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or damaged_textures.size() < BlockCodes.BLACK:
		return null
	return damaged_textures[code - 1]

func body_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or body_textures.size() < BlockCodes.BLACK:
		return null
	return body_textures[code - 1]

func eyes_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or eye_textures.size() < BlockCodes.BLACK:
		return null
	return eye_textures[code - 1]

func happy_eyes_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or happy_eye_textures.size() < BlockCodes.BLACK:
		return null
	return happy_eye_textures[code - 1]

func scared_eyes_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or scared_eye_textures.size() < BlockCodes.BLACK:
		return null
	return scared_eye_textures[code - 1]

func color_for(code: int) -> Color:
	if code < BlockCodes.RED or code > BlockCodes.BLACK:
		return Color.WHITE
	return block_colors[code - 1]

func path_color_for(code: int) -> Color:
	if code < BlockCodes.RED or code > BlockCodes.BLACK:
		return Color.WHITE
	return path_colors[code - 1]

func ghost_texture(kind: GhostMap.Kind) -> Texture2D:
	match kind:
		GhostMap.Kind.BEAM:
			return ghost_beam
		GhostMap.Kind.LANDING:
			return ghost_landing
		GhostMap.Kind.SHIFT:
			return ghost_shift
		GhostMap.Kind.DESTROY:
			return ghost_destroy
		GhostMap.Kind.WARN:
			return ghost_warn
		_:
			return null
