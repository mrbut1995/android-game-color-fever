extends RefCounted
class_name NumberFormat
## Định dạng số hiển thị.

## 3920 -> "3,920".
static func with_commas(value: int) -> String:
	var digits: String = str(absi(value))
	var out: String = ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			out += ","
		out += digits[i]
	return "-" + out if value < 0 else out
