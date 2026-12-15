extends TestCase
## AdPolicy: 5 lần Retry trong 8 giờ thì lần sau hiện quảng cáo; cooldown 45 giây sau mỗi quảng cáo.

const T0: float = 1796558400.0

func _retry_n(p: PlayerProfile, n: int, start: float, step: float) -> float:
	var t: float = start
	for i in n:
		AdPolicy.record_retry(p, t)
		t += step
	return t

func test_no_ad_until_five_retries() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	for i in 5:
		assert_false(AdPolicy.should_show(p, T0 + float(i) * 10.0), "retry %d" % (i + 1))
		AdPolicy.record_retry(p, T0 + float(i) * 10.0)
	assert_true(AdPolicy.should_show(p, T0 + 60.0))

func test_old_retries_fall_out_of_eight_hour_window() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	_retry_n(p, 5, T0, 1.0)
	assert_true(AdPolicy.should_show(p, T0 + 7.0 * 3600.0))
	assert_false(AdPolicy.should_show(p, T0 + 8.0 * 3600.0 + 10.0))
	AdPolicy.record_retry(p, T0 + 9.0 * 3600.0)
	assert_eq(p.retry_times.size(), 1)

func test_cooldown_blocks_retries_for_45_seconds_after_an_ad() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	_retry_n(p, 5, T0, 1.0)
	var shown_at: float = T0 + 20.0
	assert_true(AdPolicy.should_show(p, shown_at))
	AdPolicy.mark_ad_shown(p, shown_at)
	AdPolicy.record_retry(p, shown_at)
	assert_false(AdPolicy.should_show(p, shown_at + 10.0))
	assert_false(AdPolicy.should_show(p, shown_at + 44.0))
	assert_true(AdPolicy.should_show(p, shown_at + 45.0))

func test_profile_round_trip_keeps_retry_state() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	_retry_n(p, 3, T0, 5.0)
	AdPolicy.mark_ad_shown(p, T0 + 30.0)
	var copy: PlayerProfile = PlayerProfile.new()
	copy.from_dict(p.to_dict())
	assert_eq(copy.retry_times.size(), 3)
	assert_eq(copy.last_ad_unix, T0 + 30.0)
