extends RefCounted
class_name AutoPlayBot
## DEV ONLY (scene autoplay): bot chơi game. Mỗi `next_move` trả về MỘT thao tác (đỗ / xoay một nấc / bắn).
## SMART: chọn (Slot, trạng thái xoay) cho điểm cao nhất, ưu tiên ít nấc xoay. CHAOS: thao tác ngẫu nhiên, cố ý
## xoay quá giới hạn, bắn bị từ chối... để thử các nhánh lỗi (Rotation cạn, Lock chạm mép, deadlock).

enum Mode { SMART, CHAOS }

const MIN_BARS_BEFORE_SHOOTING: int = 2
const ROTATE_STEP_PENALTY: float = 4.0
const PERFECT_VALUE: float = 50.0
const NOISE: float = 3.0
const CHAOS_PARK_PERCENT: int = 35
const CHAOS_ROTATE_PERCENT: int = 70

var mode: Mode = Mode.SMART
var _config: GameConfig
var _rng: RandomNumberGenerator
var _plan_side: int = -1
var _plan_bar: PackedInt32Array = PackedInt32Array()

func _init(p_config: GameConfig, p_rng: RandomNumberGenerator) -> void:
	_config = p_config
	_rng = p_rng

## Gọi khi bắt đầu ván mới.
func reset() -> void:
	_plan_side = -1

func next_move(state: GameState) -> AutoPlayMove:
	if mode == Mode.CHAOS:
		return _chaos(state)
	return _smart(state)

func _smart(state: GameState) -> AutoPlayMove:
	var follow: AutoPlayMove = _follow_plan(state)
	if follow != null:
		return follow
	var free: int = _first_free_slot(state)
	if free >= 0 and _bar_count(state) < MIN_BARS_BEFORE_SHOOTING:
		return AutoPlayMove.new(AutoPlayMove.Kind.PARK, free)
	if _make_plan(state):
		follow = _follow_plan(state)
		if follow != null:
			return follow
	if free >= 0:
		return AutoPlayMove.new(AutoPlayMove.Kind.PARK, free)
	return AutoPlayMove.new()

## Đang theo kế hoạch: đã đúng thanh thì bắn, chưa thì xoay thêm một nấc.
func _follow_plan(state: GameState) -> AutoPlayMove:
	if _plan_side < 0 or not state.has_bar(_plan_side):
		_plan_side = -1
		return null
	var bar: PackedInt32Array = state.slots[_plan_side]
	if bar == _plan_bar:
		if FireResolver.resolve(_config, state.board, _plan_side, bar).rejected:
			_plan_side = -1
			return null
		var side: int = _plan_side
		_plan_side = -1
		return AutoPlayMove.new(AutoPlayMove.Kind.FIRE, side)
	var direction: int = _direction_toward(bar, _plan_bar)
	if direction == 0 or state.rotation_left < _config.rotation_cost_per_step:
		_plan_side = -1
		return null
	return AutoPlayMove.new(AutoPlayMove.Kind.ROTATE, _plan_side, direction)

## Chọn (Slot, thanh sau khi xoay) tốt nhất trong các trạng thái còn tới được.
func _make_plan(state: GameState) -> bool:
	var best_value: float = -INF
	for side in BoardSpec.SLOT_COUNT:
		if not state.has_bar(side):
			continue
		var bar: PackedInt32Array = state.slots[side]
		var dist: PackedInt32Array = RotationRules.distances(bar)
		for offset in BoardSpec.BAR_SIZE:
			if dist[offset] < 0 or dist[offset] * _config.rotation_cost_per_step > state.rotation_left:
				continue
			var candidate: PackedInt32Array = LaneRules.rotate_bar(bar, offset)
			var result: FireResult = FireResolver.resolve(_config, state.board, side, candidate)
			if result.rejected:
				continue
			var value: float = float(result.hit_score) + float(LineClear.scan(_config, result.board).bonus)
			if result.is_perfect():
				value += PERFECT_VALUE
			value += _rng.randf() * NOISE - float(dist[offset]) * ROTATE_STEP_PENALTY
			if value > best_value:
				best_value = value
				_plan_side = side
				_plan_bar = candidate
	return best_value > -INF

## Hướng (+1 / -1) của nấc xoay đầu tiên trên đường ngắn nhất tới `target`; 0 nếu không tới được.
func _direction_toward(bar: PackedInt32Array, target: PackedInt32Array) -> int:
	var best_dir: int = 0
	var best_len: int = BoardSpec.BAR_SIZE
	for direction: int in [1, -1]:
		var current: PackedInt32Array = bar
		for n in range(1, BoardSpec.BAR_SIZE):
			if not RotationRules.can_step(current, direction):
				break
			current = RotationRules.step(current, direction)
			if current == target:
				if n < best_len:
					best_len = n
					best_dir = direction
				break
	return best_dir

func _chaos(state: GameState) -> AutoPlayMove:
	var free: int = _first_free_slot(state)
	var with_bar: Array[int] = []
	for side in BoardSpec.SLOT_COUNT:
		if state.has_bar(side):
			with_bar.append(side)
	if free >= 0 and (with_bar.is_empty() or _rng.randi_range(1, 100) <= CHAOS_PARK_PERCENT):
		return AutoPlayMove.new(AutoPlayMove.Kind.PARK, free)
	if with_bar.is_empty():
		return AutoPlayMove.new()
	var side: int = with_bar[_rng.randi_range(0, with_bar.size() - 1)]
	if _rng.randi_range(1, 100) <= CHAOS_ROTATE_PERCENT:
		return AutoPlayMove.new(AutoPlayMove.Kind.ROTATE, side, 1 if _rng.randi_range(0, 1) == 0 else -1)
	return AutoPlayMove.new(AutoPlayMove.Kind.FIRE, side)

func _first_free_slot(state: GameState) -> int:
	for side in BoardSpec.SLOT_COUNT:
		if not state.has_bar(side):
			return side
	return -1

func _bar_count(state: GameState) -> int:
	var count: int = 0
	for side in BoardSpec.SLOT_COUNT:
		if state.has_bar(side):
			count += 1
	return count
