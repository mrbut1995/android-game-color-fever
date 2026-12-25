extends RefCounted
class_name FireResolver
## Thực thi một cú bắn lên bản sao của board (GDD 1.3 mục 4.2). Không đổi board gốc.

static func resolve(config: GameConfig, board: PackedInt32Array, side: int, bar: PackedInt32Array) -> FireResult:
	var result: FireResult = FireResult.new()
	result.board = board.duplicate()
	var last: int = BoardSpec.GRID_SIZE - 1
	for lane in BoardSpec.BAR_SIZE:
		var a: int = bar[lane]
		if not BlockCodes.is_shootable(a):
			continue
		if a != BlockCodes.BLACK:
			result.color_blocks += 1
		var k: int = LaneRules.first_block_depth(board, side, lane)
		if k < 0:
			result.board[LaneRules.board_index(side, lane, last)] = a
			result.lanes.append(_lane_fx(lane, a, LaneFx.Kind.LAND, last, -1, BlockCodes.EMPTY, a))
			continue
		var hit_index: int = LaneRules.board_index(side, lane, k)
		var b: int = board[hit_index]
		var outcome: LaneRules.Outcome = LaneRules.resolve(a, b)
		if outcome == LaneRules.Outcome.BLOCKED:
			if k == 0:
				result.rejected = true
			else:
				result.board[LaneRules.board_index(side, lane, k - 1)] = a
				result.lanes.append(_lane_fx(lane, a, LaneFx.Kind.BLOCKED, k - 1, k, b, b))
			continue
		var after: int = LaneRules.value_after(a, b, outcome)
		if outcome == LaneRules.Outcome.SPLIT:
			## Cả hai bên còn phần dư: phần dư của `b` ở lại ô `k`, phần dư của `a` đứng ngay phía trước (ô k - 1). Ở hàng ngoài cùng thì cú bắn bị từ chối.
			if k == 0:
				result.rejected = true
				continue
			var residual: int = LaneRules.shot_residual(a, b)
			result.board[LaneRules.board_index(side, lane, k - 1)] = residual
			var split_fx: LaneFx = _lane_fx(lane, a, LaneFx.Kind.STRIP, k, k, b, after)
			split_fx.residual_code = residual
			result.lanes.append(split_fx)
			result.board[hit_index] = after
			result.hit_score += hit_score(config, a, b, outcome)
			result.hits += 1
			continue
		result.board[hit_index] = after
		var fx_kind: LaneFx.Kind = LaneFx.Kind.DESTROY if outcome == LaneRules.Outcome.DESTROY else LaneFx.Kind.STRIP
		result.lanes.append(_lane_fx(lane, a, fx_kind, k, k, b, after))
		result.hit_score += hit_score(config, a, b, outcome)
		if a != BlockCodes.BLACK:
			result.hits += 1
		if outcome == LaneRules.Outcome.DESTROY:
			result.destroyed += 1
	if result.rejected:
		result.board = board.duplicate()
		result.hit_score = 0
		result.hits = 0
		result.destroyed = 0
		result.lanes.clear()
	return result

static func _lane_fx(lane: int, code: int, kind: LaneFx.Kind, stop_depth: int, target_depth: int, target_code: int, result_code: int) -> LaneFx:
	var fx: LaneFx = LaneFx.new()
	fx.lane = lane
	fx.code = code
	fx.kind = kind
	fx.stop_depth = stop_depth
	fx.target_depth = target_depth
	fx.target_code = target_code
	fx.result_code = result_code
	return fx

## Điểm cơ bản của một va chạm thành công (GDD 1.3 mục 8.1).
static func hit_score(config: GameConfig, a: int, b: int, outcome: LaneRules.Outcome) -> int:
	if a == BlockCodes.WHITE or b == BlockCodes.WHITE:
		return _white_score(config, b if a == BlockCodes.WHITE else a)
	if outcome == LaneRules.Outcome.STRIP or outcome == LaneRules.Outcome.SPLIT:
		return config.score_strip_layer
	if BlockCodes.is_stack(a):
		return config.score_mixed_match
	return config.score_basic_match

static func _white_score(config: GameConfig, other: int) -> int:
	if other == BlockCodes.BLACK:
		return config.score_white_vs_black
	if other == BlockCodes.WHITE:
		return config.score_white_vs_white
	if BlockCodes.is_stack(other):
		return config.score_white_vs_mixed
	return config.score_white_vs_basic
