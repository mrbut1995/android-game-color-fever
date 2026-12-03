extends TestCase

func test_add_item_accumulates_quantity() -> void:
	var profile := PlayerProfile.new()
	profile.add_item(&"potion", 2)
	profile.add_item(&"potion")
	assert_eq(int(profile.inventory["potion"]), 3)

func test_dictionary_round_trip_keeps_everything() -> void:
	var profile := PlayerProfile.new()
	profile.player_name = "Ada"
	profile.add_item(&"potion", 2)
	profile.achievements.append("first_pickup")
	var copy := PlayerProfile.new()
	copy.from_dict(profile.to_dict())
	assert_eq(copy.player_name, "Ada")
	assert_eq(int(copy.inventory["potion"]), 2)
	assert_has(copy.achievements, "first_pickup")

func test_submit_score_tracks_best_and_round_trips() -> void:
	var profile: PlayerProfile = PlayerProfile.new()
	assert_true(profile.submit_score(100))
	assert_false(profile.submit_score(100))
	assert_false(profile.submit_score(50))
	assert_eq(profile.best_score, 100)
	var copy: PlayerProfile = PlayerProfile.new()
	copy.from_dict(profile.to_dict())
	assert_eq(copy.best_score, 100)

func test_hints_learned_mark_once_and_round_trip() -> void:
	var profile: PlayerProfile = PlayerProfile.new()
	assert_false(profile.has_learned(HintPick.KEY_PARK))
	assert_true(profile.mark_learned(HintPick.KEY_PARK))
	assert_false(profile.mark_learned(HintPick.KEY_PARK))
	var copy: PlayerProfile = PlayerProfile.new()
	copy.from_dict(profile.to_dict())
	assert_true(copy.has_learned(HintPick.KEY_PARK))
	assert_false(copy.has_learned(HintPick.KEY_FIRE))
