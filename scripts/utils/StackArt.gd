extends RefCounted
class_name StackArt
## Vẽ khối trộn thành hai khối chồng khít cho các node hiệu ứng (khối bay, khối đích, khối ma, mảnh văng).
## `bottom` là TextureRect chính (khối màu dưới), `top` là TextureRect con phủ kín `bottom` (khối màu trên, nhích lên `palette.stack_offset`).

## Hiện khối `code`: khối trộn dùng cả hai lớp, mã khác chỉ dùng `bottom` và ẩn `top`.
static func show_code(bottom: TextureRect, top: TextureRect, palette: BlockPalette, code: int) -> void:
	bottom.texture = palette.texture_for(BlockCodes.stack_bottom(code))
	var mixed: bool = BlockCodes.is_stack(code)
	top.visible = mixed
	if mixed:
		top.texture = palette.texture_for(BlockCodes.stack_top(code))
		top.offset_top = -palette.stack_offset
		top.offset_bottom = -palette.stack_offset

## Đổi giữa hình nguyên và hình nứt của khối đích (với khối trộn chỉ lớp trên nứt).
static func show_hurt(bottom: TextureRect, top: TextureRect, palette: BlockPalette, code: int, hurt: bool) -> void:
	var part: int = BlockCodes.stack_top(code)
	var texture: Texture2D = palette.damaged_texture_for(part) if hurt else palette.texture_for(part)
	if texture == null:
		return
	if top.visible:
		top.texture = texture
	else:
		bottom.texture = texture
