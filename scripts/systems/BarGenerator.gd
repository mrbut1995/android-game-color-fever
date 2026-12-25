extends RefCounted
class_name BarGenerator
## Sinh Incoming Bar theo giai đoạn độ khó (GDD 1.3 mục 3.2, 3.5, 7.1) với bảng màu tăng dần theo giai đoạn; khối "pha" là stack hai màu. Chưa có White Pity Timer.

## Bảng màu cơ bản của giai đoạn: `color_count` màu đầu của `BlockCodes.COLOR_ORDER`.
static func stage_colors(stage: StageDefinition) -> Array[int]:
	var count: int = clampi(stage.color_count, 1, BlockCodes.COLOR_ORDER.size())
	var colors: Array[int] = []
	for i in count:
		colors.append(BlockCodes.COLOR_ORDER[i])
	return colors

## Khối cơ bản ngẫu nhiên trong bảng màu.
static func random_basic(colors: Array[int], rng: RandomNumberGenerator) -> int:
	return colors[rng.randi_range(0, colors.size() - 1)]

## Stack hai màu khác nhau bất kỳ trong bảng màu (bảng chỉ có một màu thì trả về khối cơ bản).
static func random_stack(colors: Array[int], rng: RandomNumberGenerator) -> int:
	if colors.size() < 2:
		return colors[0]
	var first: int = rng.randi_range(0, colors.size() - 1)
	var second: int = rng.randi_range(0, colors.size() - 2)
	if second >= first:
		second += 1
	return BlockCodes.make_stack(colors[first], colors[second])

## `black_in_play` = số ô Đen đang có trên Board + Slot (để áp trần Đen toàn cục).
## Thứ tự: Lock (xác suất + số lượng + vị trí) → k = min(k, 5 - L), tối thiểu 1 → bốc khối cho các làn còn lại → luôn có >= 1 khối màu.
static func generate(config: GameConfig, fire_turn: int, black_in_play: int, rng: RandomNumberGenerator) -> PackedInt32Array:
	var stage: StageDefinition = config.stage_for(fire_turn)
	var bar: PackedInt32Array = PackedInt32Array()
	bar.resize(BoardSpec.BAR_SIZE)
	var lanes: Array[int] = []
	for i in BoardSpec.BAR_SIZE:
		lanes.append(i)
	_shuffle(lanes, rng)
	var locks: int = _roll_lock_count(stage, rng)
	for i in locks:
		bar[lanes[i]] = BlockCodes.LOCK
	var count: int = stage.k_low if rng.randi_range(1, 100) <= stage.k_low_weight else stage.k_high
	count = maxi(1, mini(count, BoardSpec.BAR_SIZE - locks))
	var blacks: int = black_in_play
	for i in count:
		var code: int = _roll_code(stage, blacks < stage.black_cap, rng)
		if code == BlockCodes.BLACK:
			blacks += 1
		bar[lanes[locks + i]] = code
	_ensure_color(bar, lanes[locks], stage, rng)
	return bar

## Số Lock của thanh: 0 nếu không trúng `lock_chance`, ngược lại 1..3 theo trọng số.
static func _roll_lock_count(stage: StageDefinition, rng: RandomNumberGenerator) -> int:
	if stage.lock_chance <= 0 or rng.randi_range(1, 100) > stage.lock_chance:
		return 0
	var total: int = stage.lock_weight_1 + stage.lock_weight_2 + stage.lock_weight_3
	if total <= 0:
		return 1
	var roll: int = rng.randi_range(0, total - 1)
	if roll < stage.lock_weight_1:
		return 1
	if roll < stage.lock_weight_1 + stage.lock_weight_2:
		return 2
	return 3

## Thanh chỉ toàn Trắng/Đen thì đổi một ô thành khối cơ bản.
static func _ensure_color(bar: PackedInt32Array, fallback_lane: int, stage: StageDefinition, rng: RandomNumberGenerator) -> void:
	for code in bar:
		if BlockCodes.is_color(code):
			return
	bar[fallback_lane] = random_basic(stage_colors(stage), rng)

static func _shuffle(items: Array[int], rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: int = items[i]
		items[i] = items[j]
		items[j] = tmp

static func _roll_code(stage: StageDefinition, allow_black: bool, rng: RandomNumberGenerator) -> int:
	var black_weight: int = stage.weight_black if allow_black else 0
	var total: int = stage.weight_basic + stage.weight_mixed + stage.weight_white + black_weight
	if total <= 0:
		return BlockCodes.RED
	var roll: int = rng.randi_range(0, total - 1)
	if roll < stage.weight_basic:
		return random_basic(stage_colors(stage), rng)
	roll -= stage.weight_basic
	if roll < stage.weight_mixed:
		return random_stack(stage_colors(stage), rng)
	roll -= stage.weight_mixed
	if roll < stage.weight_white:
		return BlockCodes.WHITE
	return BlockCodes.BLACK
