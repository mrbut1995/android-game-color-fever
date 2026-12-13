extends Node
## Cho TOÀN BỘ giao diện đi theo theme người chơi chọn: các màu hồng/tím của giao diện Candy (StyleBox, màu chữ/icon,
## modulate, ColorRect, gradient nền popup) được chuyển sang tông của theme qua ThemeCatalog.recolor().
## Chạy khi đổi theme và với mọi node mới vào cây (popup, màn mới). Bỏ qua khối game, logo, thanh thời gian (giữ màu riêng).
## Gốc của mỗi màu được nhớ lại để đổi theme qua lại không bị chồng màu.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): EventBus.settings_changed, SceneTree.node_added

const STYLEBOX_NAMES: PackedStringArray = ["panel", "normal", "hover", "pressed", "disabled", "focus", "hover_pressed", "fill", "background", "grabber", "grabber_highlight", "grabber_pressed", "scroll"]
const STYLEBOX_COLOR_PROPS: PackedStringArray = ["bg_color", "border_color", "shadow_color"]
const THEME_COLOR_NAMES: PackedStringArray = ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_disabled_color", "font_focus_color", "font_outline_color", "font_shadow_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color", "icon_disabled_color", "icon_focus_color"]
const MODULATE_PROPS: PackedStringArray = ["modulate", "self_modulate"]
## Hai màu coi là giống nhau khi tổng lệch RGB nhỏ hơn mức này.
const SAME_COLOR_EPSILON: float = 0.002
## Control trong nhóm này nằm thẳng trên nền (không có thẻ trắng), nên chữ phải đọc được trên nền tối.
const BG_INK_GROUP: StringName = &"bg_ink"

var _theme_id: StringName = ThemeCatalog.CANDY
## Gốc màu của StyleBox: {instance_id: {prop: Color}}.
var _style_originals: Dictionary = {}
## Gốc các Gradient: {instance_id: PackedColorArray}.
var _gradient_originals: Dictionary = {}
## Màu gắn trên node: {"id:prop": [gốc, đã ghi]}.
var _records: Dictionary = {}

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)  # code-connect: runtime
	EventBus.settings_changed.connect(_on_settings_changed)  # code-connect: EventBus
	_on_settings_changed()

func _on_settings_changed() -> void:
	var id: StringName = StringName(SettingsManager.data.theme_id)
	if id == _theme_id:
		return
	_theme_id = id
	_recolor_tree(get_tree().root)

func _on_node_added(node: Node) -> void:
	if _theme_id == ThemeCatalog.CANDY and _records.is_empty() and _style_originals.is_empty():
		return
	if not _is_skipped(node):
		_recolor_node(node)

## Khối game, logo, thanh thời gian và emblem tiêu đề giữ màu riêng.
func _is_skipped(node: Node) -> bool:
	var current: Node = node
	while current != null:
		if current is BlockCell or current is LogoLetter or current is TimeSegment or current is TitleFx or current is SplashEmblem:
			return true
		current = current.get_parent()  # EXCEPTION(R2): duyệt ngược cây UI để bỏ qua khối game/logo
	return false

func _recolor_tree(node: Node) -> void:
	if node is BlockCell or node is LogoLetter or node is TimeSegment or node is TitleFx or node is SplashEmblem:
		return
	_recolor_node(node)
	for child in node.get_children():
		_recolor_tree(child)

func _recolor_node(node: Node) -> void:
	if not node is CanvasItem:
		return
	var item: CanvasItem = node as CanvasItem
	for prop in MODULATE_PROPS:
		_recolor_property(item, prop)
	if node is ColorRect:
		_recolor_property(node, "color")
	if node is Control:
		_recolor_control(node as Control)
	if node is TextureRect:
		var texture: Texture2D = (node as TextureRect).texture
		if texture is GradientTexture2D and not node is ThemedBackground:
			_recolor_gradient((texture as GradientTexture2D).gradient)

func _recolor_control(control: Control) -> void:
	for style_name in STYLEBOX_NAMES:
		if control.has_theme_stylebox_override(style_name):
			var box: StyleBox = control.get_theme_stylebox(style_name)
			if box is StyleBoxFlat:
				_recolor_stylebox(box as StyleBoxFlat)
	for color_name in THEME_COLOR_NAMES:
		if control.has_theme_color_override(color_name):
			var key: String = "%d:%s" % [control.get_instance_id(), color_name]
			var current: Color = control.get_theme_color(color_name)
			var mapped: Color = _next_color(key, current, control.is_in_group(BG_INK_GROUP) and color_name == "font_color")
			if not mapped.is_equal_approx(current):
				control.add_theme_color_override(color_name, mapped)  # EXCEPTION(R2): đổi màu giao diện theo theme lúc chạy

func _recolor_stylebox(box: StyleBoxFlat) -> void:
	var id: int = box.get_instance_id()
	if not _style_originals.has(id):
		var originals: Dictionary = {}
		for prop in STYLEBOX_COLOR_PROPS:
			originals[prop] = box.get(prop)
		_style_originals[id] = originals
	var saved: Dictionary = _style_originals[id]
	for prop in STYLEBOX_COLOR_PROPS:
		box.set(prop, ThemeCatalog.recolor(saved[prop] as Color, _theme_id))

func _recolor_gradient(gradient: Gradient) -> void:
	if gradient == null:
		return
	var id: int = gradient.get_instance_id()
	if not _gradient_originals.has(id):
		_gradient_originals[id] = gradient.colors.duplicate()
	var source: PackedColorArray = _gradient_originals[id]
	var colors: PackedColorArray = PackedColorArray()
	for color in source:
		colors.append(ThemeCatalog.recolor(color, _theme_id))
	gradient.colors = colors

## Màu trên node (modulate, ColorRect.color): nếu code/animation chỉ đổi độ trong suốt thì giữ gốc; đổi màu khác thì lấy màu mới làm gốc.
func _recolor_property(obj: Object, prop: String) -> void:
	var key: String = "%d:%s" % [obj.get_instance_id(), prop]
	var current: Color = obj.get(prop)
	var mapped: Color = _next_color(key, current)
	if not mapped.is_equal_approx(current):
		obj.set(prop, mapped)

func _next_color(key: String, current: Color, on_background: bool = false) -> Color:
	var original: Color = current
	if _records.has(key):
		var record: Array = _records[key]
		var written: Color = record[1]
		if absf(written.r - current.r) + absf(written.g - current.g) + absf(written.b - current.b) < SAME_COLOR_EPSILON:
			original = record[0]
	var mapped: Color = ThemeCatalog.recolor(original, _theme_id)
	if on_background:
		mapped = ThemeCatalog.on_background(mapped, _theme_id)
	mapped.a = current.a
	_records[key] = [original, mapped]
	return mapped
