extends RefCounted
class_name BarGenerator
## Sinh Incoming Bar theo giai đoạn độ khó (GDD 1.3 mục 3.2, 3.5, 7.1). Chưa có White Pity Timer.

const BASIC_COLORS: Array[int] = [BlockCodes.RED, BlockCodes.BLUE, BlockCodes.YELLOW]
const MIXED_COLORS: Array[int] = [BlockCodes.PURPLE, BlockCodes.ORANGE, BlockCodes.GREEN]

## `black_in_play` = số ô Đen đang có trên Board + Slot (để áp trần Đen toàn cục).
static func generate(config: GameConfig, fire_turn: int, black_in_play: int, rng: RandomNumberGenerator) -> PackedInt32Array:
	var stage: StageDefinition = config.stage_for(fire_turn)
	var bar: PackedInt32Array = PackedInt32Array()
	bar.resize(BoardSpec.BAR_SIZE)
	var count: int = stage.k_low if rng.randi_range(1, 100) <= stage.k_low_weight else stage.k_high
	var lanes: Array[int] = []
	for i in BoardSpec.BAR_SIZE:
		lanes.append(i)
	_shuffle(lanes, rng)
	var blacks: int = black_in_play
	for i in mini(count, BoardSpec.BAR_SIZE):
		var code: int = _roll_code(stage, blacks < stage.black_cap, rng)
		if code == BlockCodes.BLACK:
			blacks += 1
		bar[lanes[i]] = code
	return bar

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
		return BASIC_COLORS[rng.randi_range(0, BASIC_COLORS.size() - 1)]
	roll -= stage.weight_basic
	if roll < stage.weight_mixed:
		return MIXED_COLORS[rng.randi_range(0, MIXED_COLORS.size() - 1)]
	roll -= stage.weight_mixed
	if roll < stage.weight_white:
		return BlockCodes.WHITE
	return BlockCodes.BLACK
