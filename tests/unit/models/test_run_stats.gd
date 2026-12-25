extends TestCase
## RunStats + thành tựu đợt 2: bóc lớp (trộn màu), bắn hoàn hảo, đường xoá mỗi phát, sạch board, hồi sinh, thời gian.

const NOW: float = 1796558400.0

func _result(kinds: Array, targets: Array, perfect: bool) -> FireResult:
	var result: FireResult = FireResult.new()
	result.color_blocks = kinds.size()
	result.hits = kinds.size() if perfect else 0
	for i in kinds.size():
		var fx: LaneFx = LaneFx.new()
		fx.kind = kinds[i]
		fx.target_code = targets[i]
		fx.code = BlockCodes.ORANGE if kinds[i] == LaneFx.Kind.STRIP else BlockCodes.RED
		result.lanes.append(fx)
	return result

func _line(count: int) -> LineClearResult:
	var line: LineClearResult = LineClearResult.new()
	line.lines = count
	return line

func _empty_board() -> PackedInt32Array:
	var board: PackedInt32Array = PackedInt32Array()
	board.resize(BoardSpec.CELL_COUNT)
	return board

func test_on_fired_counts_strips_perfect_and_lines() -> void:
	var run: RunStats = RunStats.new()
	var board: PackedInt32Array = _empty_board()
	board[0] = BlockCodes.RED
	run.on_fired(_result([LaneFx.Kind.STRIP, LaneFx.Kind.STRIP, LaneFx.Kind.DESTROY], [BlockCodes.make_stack(BlockCodes.ORANGE, BlockCodes.RED), BlockCodes.make_stack(BlockCodes.ORANGE, BlockCodes.RED), BlockCodes.RED], true), _line(3), board)
	assert_eq(run.fires, 1)
	assert_eq(run.perfect_shots, 1)
	assert_eq(run.best_lines_per_shot, 3)
	assert_eq(int(run.strips[BlockCodes.ORANGE]), 2)
	assert_eq(run.strip_total(), 2)
	assert_false(run.board_cleared)
	run.on_fired(_result([LaneFx.Kind.LAND], [BlockCodes.EMPTY], false), _line(1), _empty_board())
	assert_true(run.board_cleared)
	assert_eq(run.lines, 4)
	assert_eq(run.best_lines_per_shot, 3)

func test_apply_to_accumulates_into_profile() -> void:
	var run: RunStats = RunStats.new()
	run.fires = 4
	run.rotates = 2
	run.perfect_shots = 1
	run.lines = 5
	run.strips = {BlockCodes.GREEN: 3}
	var p: PlayerProfile = PlayerProfile.new()
	run.apply_to(p)
	run.apply_to(p)
	assert_eq(p.fires_total, 8)
	assert_eq(p.strips_total, 6)
	assert_eq(int(p.strip_counts[str(BlockCodes.GREEN)]), 6)
	var copy: PlayerProfile = PlayerProfile.new()
	copy.from_dict(p.to_dict())
	assert_eq(copy.lines_total, 10)
	assert_eq(int(copy.strip_counts[str(BlockCodes.GREEN)]), 6)

func test_wave_two_achievements() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.mascot_code = BlockCodes.BLUE
	var run: RunStats = RunStats.new()
	run.fires = 1
	run.rotates = 1
	run.lines = 4
	run.best_lines_per_shot = 4
	run.strips = {BlockCodes.ORANGE: 1, BlockCodes.GREEN: 1, BlockCodes.PURPLE: 1}
	run.seconds = 130.0
	run.board_cleared = true
	run.score = 6000
	run.apply_to(p)
	PlayerStats.record_run(p, 6000, 1.0, NOW)
	var got: Array[StringName] = AchievementRules.earned(p, run, NOW)
	for id in [&"first_rotate", &"first_fire", &"first_line", &"first_mix", &"lines_double", &"lines_triple", &"lines_quad",
			&"mix_orange", &"mix_green", &"mix_purple", &"mix_all_one_game", &"survive_2min", &"clear_board", &"no_revive_5000"]:
		assert_has(got, id)
	assert_false(got.has(&"survive_5min"))
	assert_false(got.has(&"comeback"))

func test_comeback_and_revive_block_no_revive() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	var run: RunStats = RunStats.new()
	run.score = 8000
	run.on_revived(5000)
	assert_has(AchievementRules.earned(p, run, NOW), &"comeback")
	assert_false(AchievementRules.earned(p, run, NOW).has(&"no_revive_5000"))
	run.score = 6500
	assert_false(AchievementRules.earned(p, run, NOW).has(&"comeback"))

func test_incremental_wave_two_progress() -> void:
	var p: PlayerProfile = PlayerProfile.new()
	p.perfect_total = 4
	p.lines_total = 700
	p.strips_total = 100
	var steps: Dictionary = AchievementRules.progress(p)
	assert_eq(int(steps[&"perfect_10"]), 4)
	assert_eq(int(steps[&"lines_total_500"]), 500)
	assert_eq(int(steps[&"mix_total_100"]), 100)
	assert_eq(int(steps[&"mix_total_1000"]), 100)
	var run: RunStats = RunStats.new()
	var got: Array[StringName] = AchievementRules.earned(p, run, NOW)
	assert_has(got, &"lines_total_500")
	assert_has(got, &"mix_total_100")
	assert_false(got.has(&"mix_total_1000"))
