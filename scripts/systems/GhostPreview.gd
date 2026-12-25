extends RefCounted
class_name GhostPreview
## Mô phỏng một cú bắn để dựng Ghost Preview (GDD 1.3 mục 4.2 và 5.3). Không thay đổi board.

## `bar` là 5 ô của thanh trên Slot `side` ở offset hiện tại.
static func build(board: PackedInt32Array, side: int, bar: PackedInt32Array) -> GhostMap:
	var map: GhostMap = GhostMap.new()
	for lane in BoardSpec.BAR_SIZE:
		var a: int = bar[lane]
		if not BlockCodes.is_shootable(a):
			continue
		_preview_lane(map, board, side, lane, a)
	return map

static func _preview_lane(map: GhostMap, board: PackedInt32Array, side: int, lane: int, a: int) -> void:
	var last: int = BoardSpec.GRID_SIZE - 1
	var k: int = LaneRules.first_block_depth(board, side, lane)
	var beam_end: int = last if k < 0 else k
	for depth in beam_end:
		map.apply(LaneRules.board_index(side, lane, depth), GhostMap.Kind.BEAM, a)
	if k < 0:
		map.apply(LaneRules.board_index(side, lane, last), GhostMap.Kind.LANDING, a)
		return
	var hit_index: int = LaneRules.board_index(side, lane, k)
	var b: int = board[hit_index]
	var outcome: LaneRules.Outcome = LaneRules.resolve(a, b)
	if outcome == LaneRules.Outcome.DESTROY:
		map.apply(hit_index, GhostMap.Kind.DESTROY, b)
	elif outcome == LaneRules.Outcome.STRIP:
		map.apply(hit_index, GhostMap.Kind.SHIFT, LaneRules.value_after(a, b, outcome))
	elif outcome == LaneRules.Outcome.SPLIT:
		if k == 0:
			map.apply(hit_index, GhostMap.Kind.WARN, a)
			map.overflow = true
		else:
			map.apply(hit_index, GhostMap.Kind.SHIFT, LaneRules.value_after(a, b, outcome))
			map.apply(LaneRules.board_index(side, lane, k - 1), GhostMap.Kind.LANDING, LaneRules.shot_residual(a, b))
	elif k == 0:
		map.apply(hit_index, GhostMap.Kind.WARN, a)
		map.overflow = true
	else:
		map.apply(LaneRules.board_index(side, lane, k - 1), GhostMap.Kind.LANDING, a)
