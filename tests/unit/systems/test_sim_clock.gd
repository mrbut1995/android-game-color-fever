extends TestCase

func test_advance_returns_the_number_of_ticks() -> void:
	var clock := SimClock.new(0.5)
	assert_eq(clock.advance(1.2), 2)
	assert_eq(clock.tick_count, 2)
	assert_almost_eq(clock.elapsed, 1.2)

func test_fractions_accumulate_across_calls() -> void:
	var clock := SimClock.new(0.5)
	assert_eq(clock.advance(0.3), 0)
	assert_eq(clock.advance(0.3), 1)

func test_paused_clock_does_not_advance() -> void:
	var clock := SimClock.new(0.5)
	clock.paused = true
	assert_eq(clock.advance(10.0), 0)
	assert_almost_eq(clock.elapsed, 0.0)

func test_speed_scales_simulated_time() -> void:
	var clock := SimClock.new(0.5)
	clock.speed = 2.0
	assert_eq(clock.advance(0.5), 2)

func test_ticked_signal_reports_increasing_indexes() -> void:
	var clock := SimClock.new(1.0)
	var seen: Array[int] = []
	clock.ticked.connect(func(index: int) -> void: seen.append(index))
	clock.advance(3.0)
	assert_eq(seen, [1, 2, 3])

func test_dictionary_round_trip_keeps_progress() -> void:
	var clock := SimClock.new(1.0)
	clock.advance(2.5)
	var copy := SimClock.new(1.0)
	copy.from_dict(clock.to_dict())
	assert_eq(copy.tick_count, 2)
	assert_almost_eq(copy.elapsed, 2.5)
