extends Node
## Phông chữ chung cho toàn game: Fredoka (mockup FB). Gán một Theme vào cửa sổ gốc nên mọi Control đều dùng.
## Theme (data/theme/ui_theme.tres) mặc định dùng Inter ExtraBold kèm sẵn; khi có file Fredoka.ttf trong
## assets/fonts thì đổi phông gốc sang Fredoka (phông biến thiên, giữ trục độ đậm đã khai báo trong theme).

const FONT_PATH: String = "res://assets/fonts/Fredoka.ttf"
const THEME_PATH: String = "res://data/theme/ui_theme.tres"

func _ready() -> void:
	var theme: Theme = load(THEME_PATH) as Theme
	if has_custom_font():
		(theme.default_font as FontVariation).base_font = load(FONT_PATH) as Font
	get_tree().root.theme = theme

func has_custom_font() -> bool:
	return ResourceLoader.exists(FONT_PATH)
