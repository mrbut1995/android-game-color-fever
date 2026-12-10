extends TestCase
## Màn hình chính (MD): định dạng BEST, nút Play, logo 10 chữ, nút âm thanh đổi icon theo cài đặt, animation lặp.

func _spawn() -> MainMenuScene:
	var node: Node = instantiate_scene("res://scenes/screens/main_menu.tscn")
	add_to_tree(node)
	await await_frames(2)
	return node as MainMenuScene

func test_format_score_groups_thousands() -> void:
	assert_eq(MainMenuScene.format_score(0), "0")
	assert_eq(MainMenuScene.format_score(999), "999")
	assert_eq(MainMenuScene.format_score(3120), "3,120")
	assert_eq(MainMenuScene.format_score(1234567), "1,234,567")

func test_logo_has_ten_letters_spelling_color_fever() -> void:
	var menu: MainMenuScene = await _spawn()
	var logo: Control = menu.get_node("Canvas/UI/Logo") as Control
	assert_eq(logo.get_child_count(), 10)
	var text: String = ""
	for child in logo.get_children():
		text += (child as LogoLetter).letter
	assert_eq(text, "COLORFEVER")
	menu.free()

func test_floaters_are_filled_with_blocks() -> void:
	var menu: MainMenuScene = await _spawn()
	var floaters: Control = menu.get_node("%Floaters") as Control
	assert_eq(floaters.get_child_count(), MainMenuScene.FLOATER_CODES.size())
	for child in floaters.get_children():
		assert_ne((child as BlockCell).get_code(), BlockCodes.EMPTY)
	menu.free()

func test_sound_icon_follows_setting() -> void:
	var menu: MainMenuScene = await _spawn()
	var button: Button = menu.get_node("%SoundButton") as Button
	var was_on: bool = SettingsManager.data.sound_enabled
	SettingsManager.data.sound_enabled = true
	SettingsManager.apply()
	assert_eq(button.icon, menu.sound_on_icon)
	SettingsManager.data.sound_enabled = false
	SettingsManager.apply()
	assert_eq(button.icon, menu.sound_off_icon)
	SettingsManager.data.sound_enabled = was_on
	SettingsManager.apply()
	menu.free()

func test_idle_animation_loops() -> void:
	var menu: MainMenuScene = await _spawn()
	var anim: MainMenuAnimationController = menu.get_node("%AnimationController") as MainMenuAnimationController
	assert_true(anim.debug_state().begins_with("idle@"))
	menu.free()

func test_best_button_press_gives_visual_feedback() -> void:
	var menu: MainMenuScene = await _spawn()
	var pill: Panel = menu.get_node("%BestPill") as Panel
	menu._on_best_button_down()
	assert_true(pill.scale.x < 1.0)
	menu._on_best_button_up()
	assert_eq(pill.scale, Vector2.ONE)
	menu.free()
