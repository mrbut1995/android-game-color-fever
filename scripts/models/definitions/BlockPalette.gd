extends Resource
class_name BlockPalette
## Bảng hình + màu cho khối và lớp Ghost Preview. Thay SVG placeholder bằng art thật ở data/config/block_palette.tres.

## Texture của mã 1..8 (index = mã - 1).
@export var block_textures: Array[Texture2D] = []
## Màu đại diện của mã 1..8 (dùng để nhuộm lớp ghost), cùng thứ tự.
@export var block_colors: Array[Color] = []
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
