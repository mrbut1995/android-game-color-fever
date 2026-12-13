extends Button
class_name FitButton
## Button tự thu nhỏ cỡ chữ khi nhãn (kể cả bản dịch dài) vượt bề rộng khả dụng.
## Scene contract: thay cho Button thường; không cần node con.

@export var min_font_size: int = 9

var _base_size: int = 0
var _last_key: String = ""

func _ready() -> void:
	_base_size = get_theme_font_size("font_size")
	resized.connect(_refit) # code-connect: runtime
	_refit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_last_key = ""
		_refit.call_deferred()

func _process(_delta: float) -> void:
	_refit()

func _refit() -> void:
	if _base_size == 0 or text.is_empty():
		return
	var shown: String = atr(text)
	var box: StyleBox = get_theme_stylebox("normal")
	var margins: float = box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT) if box != null else 0.0
	var icon_w: float = 0.0
	if icon != null:
		icon_w = minf(float(icon.get_width()), float(get_theme_constant("icon_max_width"))) if get_theme_constant("icon_max_width") > 0 else float(icon.get_width())
		icon_w += float(get_theme_constant("h_separation"))
	var width: float = TextFit.authored_width(self) - margins - icon_w
	var key: String = "%s|%d" % [shown, int(width)]
	if key == _last_key:
		return
	_last_key = key
	var size: int = TextFit.fit_size(get_theme_font("font"), shown, _base_size, min_font_size, width)
	add_theme_font_size_override("font_size", size) # EXCEPTION(R2): cỡ chữ phụ thuộc nội dung lúc chạy
