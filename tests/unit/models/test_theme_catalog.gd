extends TestCase
## ThemeCatalog + SettingsData: theme/ngôn ngữ/công tắc mới được lưu và có giá trị mặc định đúng.

func test_every_theme_has_name_and_two_colors() -> void:
	for id in ThemeCatalog.ORDER:
		assert_true(ThemeCatalog.is_known(id))
		assert_ne(ThemeCatalog.display_name(id), "")
		assert_ne(ThemeCatalog.top_color(id), ThemeCatalog.bottom_color(id))

func test_unknown_theme_falls_back_to_candy() -> void:
	assert_eq(ThemeCatalog.display_name(&"nope"), "Candy")
	assert_eq(ThemeCatalog.top_color(&"nope"), ThemeCatalog.top_color(ThemeCatalog.CANDY))

func test_settings_roundtrip_keeps_new_fields() -> void:
	var a: SettingsData = SettingsData.new()
	a.music_enabled = false
	a.sfx_enabled = false
	a.hints_enabled = false
	a.language = "vi"
	a.theme_id = "night"
	var b: SettingsData = SettingsData.new()
	b.from_dict(a.to_dict())
	assert_false(b.music_enabled)
	assert_false(b.sfx_enabled)
	assert_false(b.hints_enabled)
	assert_eq(b.language, "vi")
	assert_eq(b.theme_id, "night")

func test_defaults_are_all_on_candy_english() -> void:
	var d: SettingsData = SettingsData.new()
	assert_true(d.music_enabled and d.sfx_enabled and d.hints_enabled)
	assert_eq(d.language, "en")
	assert_eq(d.theme_id, "candy")

func test_profile_roundtrip_keeps_ads_removed() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.ads_removed = true
	var q: PlayerProfile = PlayerProfile.new()
	q.from_dict(p.to_dict())
	assert_true(q.ads_removed)

func test_candy_recolor_keeps_every_color() -> void:
	var pink: Color = Color(0.8784, 0.2706, 0.4824, 1.0)
	assert_eq(ThemeCatalog.recolor(pink, ThemeCatalog.CANDY), pink)

func test_sunny_recolor_turns_pink_accent_orange_but_keeps_neutrals_and_other_hues() -> void:
	var pink: Color = Color(0.8784, 0.2706, 0.4824, 1.0)
	var sunny: Color = ThemeCatalog.recolor(pink, ThemeCatalog.SUNNY)
	assert_true(sunny.h > 0.04 and sunny.h < 0.12, "hue cam, nhận %f" % sunny.h)
	assert_eq(ThemeCatalog.recolor(Color.WHITE, ThemeCatalog.SUNNY), Color.WHITE)
	var green: Color = Color(0.1843, 0.6588, 0.4, 1.0)
	assert_eq(ThemeCatalog.recolor(green, ThemeCatalog.SUNNY), green)
	var faded: Color = Color(pink.r, pink.g, pink.b, 0.4)
	assert_eq(ThemeCatalog.recolor(faded, ThemeCatalog.SUNNY).a, 0.4)

func test_mint_and_night_recolor_move_the_accent_hue() -> void:
	var pink: Color = Color(0.8784, 0.2706, 0.4824, 1.0)
	assert_true(absf(ThemeCatalog.recolor(pink, ThemeCatalog.MINT).h - 0.4583) < 0.02)
	assert_true(absf(ThemeCatalog.recolor(pink, ThemeCatalog.NIGHT).h - 0.75) < 0.02)

func test_dark_ink_becomes_light_on_night_only() -> void:
	var ink: Color = Color(0.2902, 0.1686, 0.3686, 1)
	assert_true(ThemeCatalog.on_background(ink, ThemeCatalog.NIGHT).v > 0.9)
	assert_eq(ThemeCatalog.on_background(ink, ThemeCatalog.CANDY), ink)
	var white: Color = Color(1, 1, 1, 1)
	assert_eq(ThemeCatalog.on_background(white, ThemeCatalog.NIGHT), white)
