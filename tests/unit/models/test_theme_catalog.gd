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

func test_next_language_wraps_around() -> void:
	assert_eq(SettingsManager.next_language("en"), "vi")
	assert_eq(SettingsManager.next_language("vi"), "en")
	assert_eq(SettingsManager.next_language("zz"), "en")

func test_profile_roundtrip_keeps_ads_removed() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.ads_removed = true
	var q: PlayerProfile = PlayerProfile.new()
	q.from_dict(p.to_dict())
	assert_true(q.ads_removed)
