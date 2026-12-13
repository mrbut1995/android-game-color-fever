extends TestCase
## GameServices: trên PC/editor (không có plugin Android) mọi lệnh là no-op, không lỗi.

func test_no_plugin_means_unavailable_and_calls_are_safe() -> void:
	assert_false(GameServices.is_available())
	assert_false(GameServices.is_signed_in())
	GameServices.submit_score(1000)
	GameServices.show_leaderboard(PlayerStats.Period.DAY)
	GameServices.show_achievements()
	GameServices.sign_in()
	assert_false(GameServices.is_signed_in())

func test_period_maps_to_google_time_span() -> void:
	assert_eq(GameServices._time_span(PlayerStats.Period.DAY), PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_DAILY)
	assert_eq(GameServices._time_span(PlayerStats.Period.WEEK), PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_WEEKLY)
	assert_eq(GameServices._time_span(PlayerStats.Period.MONTH), PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_ALL_TIME)
