extends TestCase
## ThemeRecolor: đổi theme thì StyleBox/chữ của giao diện đổi tông theo, đổi lại Candy thì trả đúng màu gốc.

const PINK: Color = Color(0.8784, 0.2706, 0.4824, 1.0)

var _saved_theme: String = ""

func before_each() -> void:
	_saved_theme = SettingsManager.data.theme_id

func after_each() -> void:
	SettingsManager.data.theme_id = _saved_theme
	EventBus.settings_changed.emit()

func test_theme_change_recolors_panel_style_and_font_and_restores_on_candy() -> void:
	SettingsManager.data.theme_id = "candy"
	EventBus.settings_changed.emit()
	var panel: Panel = Panel.new()
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = PINK
	panel.add_theme_stylebox_override("panel", box)
	var label: Label = Label.new()
	label.add_theme_color_override("font_color", PINK)
	panel.add_child(label)
	add_to_tree(panel)
	SettingsManager.data.theme_id = "sunny"
	EventBus.settings_changed.emit()
	assert_ne(box.bg_color, PINK)
	assert_ne(label.get_theme_color("font_color"), PINK)
	assert_true(box.bg_color.h < 0.12)
	SettingsManager.data.theme_id = "candy"
	EventBus.settings_changed.emit()
	assert_true(box.bg_color.is_equal_approx(PINK))
	assert_true(label.get_theme_color("font_color").is_equal_approx(PINK))
	panel.free()

func test_nodes_added_after_theme_change_are_recolored() -> void:
	SettingsManager.data.theme_id = "mint"
	EventBus.settings_changed.emit()
	var rect: ColorRect = ColorRect.new()
	rect.color = PINK
	add_to_tree(rect)
	assert_true(absf(rect.color.h - 0.4583) < 0.05)
	rect.free()
