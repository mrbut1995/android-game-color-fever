extends TestCase

const PROFILE_DIR: String = "res://data/config/enter/"
const PROFILE_FILES: Array[String] = [
	"enter_hud_item.tres", "enter_board_frame.tres", "enter_board_cell.tres",
	"enter_slot_rod.tres", "enter_slot_cell.tres", "dock_ic.tres", "dock_rise.tres",
]

func _profile(times: Array, offset: Array, sx: Array, sy: Array) -> EnterProfile:
	var profile: EnterProfile = EnterProfile.new()
	profile.times = PackedFloat32Array(times)
	profile.offset = PackedFloat32Array(offset)
	profile.scale_x = PackedFloat32Array(sx)
	profile.scale_y = PackedFloat32Array(sy)
	return profile

func test_every_shipped_profile_is_valid() -> void:
	for file in PROFILE_FILES:
		var profile: EnterProfile = load(PROFILE_DIR + file) as EnterProfile
		assert_not_null(profile, file)
		assert_true(profile.is_valid(), file)

func test_profile_starts_at_origin_and_ends_in_place() -> void:
	var profile: EnterProfile = _profile([0.0, 0.5, 1.0], [1.0, -0.2, 0.0], [0.5, 1.1, 1.0], [0.5, 0.9, 1.0])
	assert_almost_eq(profile.offset_at(0.0), 1.0)
	assert_almost_eq(profile.offset_at(1.0), 0.0)
	assert_eq(profile.scale_at(0.0), Vector2(0.5, 0.5))
	assert_eq(profile.scale_at(1.0), Vector2.ONE)

func test_profile_interpolates_between_keys() -> void:
	var profile: EnterProfile = _profile([0.0, 0.5, 1.0], [1.0, -0.2, 0.0], [0.5, 1.1, 1.0], [0.5, 0.9, 1.0])
	assert_almost_eq(profile.offset_at(0.25), 0.4)
	assert_almost_eq(profile.scale_at(0.5).y, 0.9)
	assert_almost_eq(profile.scale_at(0.75).x, 1.05)

func test_profile_clamps_progress_outside_range() -> void:
	var profile: EnterProfile = _profile([0.0, 1.0], [1.0, 0.0], [0.5, 1.0], [0.5, 1.0])
	assert_almost_eq(profile.offset_at(-3.0), 1.0)
	assert_almost_eq(profile.offset_at(7.0), 0.0)

func test_alpha_reaches_full_at_half_progress_with_default_gain() -> void:
	var profile: EnterProfile = EnterProfile.new()
	assert_almost_eq(profile.alpha_at(0.0), 0.0)
	assert_almost_eq(profile.alpha_at(0.25), 0.5)
	assert_almost_eq(profile.alpha_at(0.5), 1.0)
	assert_almost_eq(profile.alpha_at(1.0), 1.0)

func test_invalid_profiles_are_rejected() -> void:
	assert_false(_profile([0.0, 1.0], [1.0], [1.0, 1.0], [1.0, 1.0]).is_valid(), "length mismatch")
	assert_false(_profile([0.0, 0.5, 0.5, 1.0], [1.0, 0.5, 0.2, 0.0], [1.0, 1.0, 1.0, 1.0], [1.0, 1.0, 1.0, 1.0]).is_valid(), "times not increasing")
	assert_false(_profile([0.0, 1.0], [1.0, 0.5], [1.0, 1.0], [1.0, 1.0]).is_valid(), "does not end in place")
	assert_false(_profile([0.0, 1.0], [1.0, 0.0], [1.0, 1.2], [1.0, 1.0]).is_valid(), "does not end at scale 1")
