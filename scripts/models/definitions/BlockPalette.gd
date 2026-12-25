extends Resource
class_name BlockPalette
## Bảng hình + màu cho khối và lớp Ghost Preview. Thay SVG placeholder bằng art thật ở data/config/block_palette.tres.

## Texture của mã 1..8 (index = mã - 1).
@export var block_textures: Array[Texture2D] = []
## Màu đại diện của mã 1..8 (dùng để nhuộm lớp ghost), cùng thứ tự.
@export var block_colors: Array[Color] = []
## Texture hư hại (nứt, méo, một mắt nheo) của mã 1..8, cùng thứ tự: dùng cho khối đích bị phá.
@export var damaged_textures: Array[Texture2D] = []
## Các lớp của mã 1..8, cùng thứ tự, chung một viewBox vuông để xếp khít trong ô (BlockCell ghép lại để chớp mắt, liếc và nghiêng đầu):
## thân (không mặt), mắt chấm riêng (chớp/liếc), mặt bình thường (lông mày + miệng), mặt vui đầy đủ, mặt sợ đầy đủ (có giọt mồ hôi), mặt buồn đầy đủ (có giọt nước mắt).
@export var body_textures: Array[Texture2D] = []
@export var eye_textures: Array[Texture2D] = []
@export var face_textures: Array[Texture2D] = []
@export var happy_face_textures: Array[Texture2D] = []
@export var scared_face_textures: Array[Texture2D] = []
@export var sad_face_textures: Array[Texture2D] = []
@export var dizzy_face_textures: Array[Texture2D] = []
## Khối cao hơn ô bao nhiêu px (kéo dài lên phía trên, đáy giữ nguyên); ô trống không bị ảnh hưởng.
@export var body_extra_height: float = 0.0
## Khối trộn = hai khối chồng khít: khối trên nhích lên chừng này px so với khối dưới (tràn lên phía trên ô).
@export_range(0.0, 24.0, 1.0) var stack_offset: float = 12.0
@export var board_empty: Texture2D
@export var slot_empty: Texture2D
@export var slot_missing: Texture2D
## Ô Lock trên thanh (Slot/Dock).
@export var slot_lock: Texture2D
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

func face_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or face_textures.size() < BlockCodes.BLACK:
		return null
	return face_textures[code - 1]

func happy_face_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or happy_face_textures.size() < BlockCodes.BLACK:
		return null
	return happy_face_textures[code - 1]

func scared_face_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or scared_face_textures.size() < BlockCodes.BLACK:
		return null
	return scared_face_textures[code - 1]

func sad_face_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or sad_face_textures.size() < BlockCodes.BLACK:
		return null
	return sad_face_textures[code - 1]

## Màu đại diện; stack lấy màu của lớp trên.
func color_for(code: int) -> Color:
	var look: int = BlockCodes.stack_top(code)
	if look < BlockCodes.RED or look > BlockCodes.BLACK:
		return Color.WHITE
	return block_colors[look - 1]

func path_color_for(code: int) -> Color:
	var look: int = BlockCodes.stack_top(code)
	if look < BlockCodes.RED or look > BlockCodes.BLACK:
		return Color.WHITE
	return path_colors[look - 1]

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

func dizzy_face_texture_for(code: int) -> Texture2D:
	if code < BlockCodes.RED or code > BlockCodes.BLACK or dizzy_face_textures.size() < BlockCodes.BLACK:
		return null
	return dizzy_face_textures[code - 1]
