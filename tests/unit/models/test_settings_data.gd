extends TestCase

func test_defaults_are_sane() -> void:
	var data := SettingsData.new()
	assert_almost_eq(data.master_volume, 1.0)
	assert_false(data.fullscreen)

func test_dictionary_round_trip() -> void:
	var data := SettingsData.new()
	data.music_volume = 0.25
	data.fullscreen = true
	var copy := SettingsData.new()
	copy.from_dict(data.to_dict())
	assert_almost_eq(copy.music_volume, 0.25)
	assert_true(copy.fullscreen)

func test_missing_keys_keep_current_values() -> void:
	var data := SettingsData.new()
	data.from_dict({})
	assert_almost_eq(data.sfx_volume, 1.0)
