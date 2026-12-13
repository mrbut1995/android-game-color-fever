extends TestCase
## FitLabel / FitButton / TextFit: chữ dài tự thu nhỏ, chữ ngắn giữ nguyên.

func test_short_text_keeps_base_size() -> void:
	var font: Font = ThemeDB.fallback_font
	assert_eq(TextFit.fit_size(font, "OK", 20, 9, 500.0), 20)

func test_long_text_shrinks_but_not_below_min() -> void:
	var font: Font = ThemeDB.fallback_font
	var size: int = TextFit.fit_size(font, "A very very long label that cannot fit", 20, 9, 60.0)
	assert_true(size < 20)
	assert_true(size >= 9)

func test_fit_label_and_button_exist_with_min_size() -> void:
	var label: FitLabel = FitLabel.new()
	var button: FitButton = FitButton.new()
	assert_eq(label.min_font_size, 9)
	assert_eq(button.min_font_size, 9)
	label.free()
	button.free()
