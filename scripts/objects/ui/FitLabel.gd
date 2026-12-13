extends Label
class_name FitLabel
## Label tự thu nhỏ cỡ chữ khi nội dung (kể cả bản dịch dài) vượt bề rộng được đặt.
## Scene contract: thay cho Label thường; không cần node con.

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
	if _base_size == 0 or autowrap_mode != TextServer.AUTOWRAP_OFF:
		return
	var shown: String = atr(text)
	var width: float = TextFit.authored_width(self)
	var key: String = "%s|%d" % [shown, int(width)]
	if key == _last_key:
		return
	_last_key = key
	var size: int = TextFit.fit_size(get_theme_font("font"), shown, _base_size, min_font_size, width)
	add_theme_font_size_override("font_size", size) # EXCEPTION(R2): cỡ chữ phụ thuộc nội dung lúc chạy
