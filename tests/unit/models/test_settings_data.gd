extends TestCase

func test_defaults_are_sane() -> void:
	var data := SettingsData.new()
	assert_almost_eq(data.master_volume, 1.0)
	assert_false(data.fullscreen)
	assert_true(data.sound_enabled)
	assert_true(data.haptic_enabled)

func test_dictionary_round_trip() -> void:
	var data := SettingsData.new()
	data.music_volume = 0.25
	data.fullscreen = true
	data.sound_enabled = false
	data.haptic_enabled = false
	var copy := SettingsData.new()
	copy.from_dict(data.to_dict())
	assert_almost_eq(copy.music_volume, 0.25)
	assert_true(copy.fullscreen)
	assert_false(copy.sound_enabled)
	assert_false(copy.haptic_enabled)

func test_missing_keys_keep_current_values() -> void:
	var data := SettingsData.new()
	data.from_dict({})
	assert_almost_eq(data.sfx_volume, 1.0)
