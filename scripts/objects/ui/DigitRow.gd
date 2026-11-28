extends HBoxContainer
class_name DigitRow
## View: hàng ô chữ số hiển thị một số nguyên (mỗi chữ số một ScoreDigit).
##
## Scene contract
## Exports:  digit_scene (ScoreDigit hoặc biến thể)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@export var digit_scene: PackedScene

var _digits: Array[ScoreDigit] = []

func set_value(value: int) -> void:
	var text: String = str(maxi(value, 0))
	while _digits.size() < text.length():
		var digit: ScoreDigit = digit_scene.instantiate() as ScoreDigit
		add_child(digit)
		_digits.append(digit)
	while _digits.size() > text.length():
		var extra: ScoreDigit = _digits.pop_back() as ScoreDigit
		extra.queue_free()
	for i in text.length():
		_digits[i].set_digit(text.unicode_at(i) - "0".unicode_at(0))
