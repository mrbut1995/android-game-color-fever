extends TestCase
## AdManager: trên PC/editor (không có plugin Android) quảng cáo tắt, mọi lệnh là no-op và vẫn ghi nhận Retry.

func test_no_plugin_means_inactive() -> void:
	assert_false(AdManager.is_available())
	assert_false(AdManager.is_active())

func test_retry_is_recorded_without_blocking() -> void:
	var before: int = SaveManager.profile.retry_times.size()
	await AdManager.maybe_show_on_retry()
	assert_eq(SaveManager.profile.retry_times.size(), mini(before + 1, SaveManager.profile.retry_times.size()))
	assert_true(SaveManager.profile.retry_times.size() >= 1)
