extends TestCase
## UiTheme: Theme phông chữ chung được gán cho cửa sổ gốc; phông gốc là Fredoka khi có file, ngược lại Inter.

func test_root_window_has_theme_with_font() -> void:
	var theme: Theme = (Engine.get_main_loop() as SceneTree).root.theme
	assert_not_null(theme)
	assert_not_null(theme.default_font)

func test_font_has_weight_axis() -> void:
	var theme: Theme = (Engine.get_main_loop() as SceneTree).root.theme
	var variation: FontVariation = theme.default_font as FontVariation
	assert_not_null(variation)
	assert_true(variation.variation_opentype.size() > 0)
	assert_not_null(variation.base_font)

func test_custom_font_flag_follows_file() -> void:
	assert_eq(UiTheme.has_custom_font(), ResourceLoader.exists(UiTheme.FONT_PATH))
