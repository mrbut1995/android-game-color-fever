extends RefCounted
class_name RankingBoard
## Bảng xếp hạng một kỳ (Day/Week/Month). Chưa có server: đối thủ là bot mô phỏng, cố định theo ngày.
## Khi có server thật, thay phần sinh bot trong `build` bằng dữ liệu tải về, giữ nguyên các trường bên dưới.

const POOL_SIZE: int = 300
const TOP_COUNT: int = 7
const PERCENT: int = 100
## Điểm của hạng 1 theo kỳ (thứ tự enum PlayerStats.Period).
const TOP_SCORES: Array[int] = [4800, 13000, 38000]
## Mỗi hạng thấp hơn còn chừng này so với hạng trên.
const DECAY: float = 0.985
const JITTER_MIN: float = 0.92
const JITTER_MAX: float = 1.0
const NAMES: Array[String] = ["Luna", "Kiwi", "Nova", "Tofu", "Pixel", "Bao", "Miso", "Coco", "Nori", "Mochi2", "Panda", "Yuzu"]
const BOT_CODES: Array[int] = [BlockCodes.PURPLE, BlockCodes.GREEN, BlockCodes.ORANGE, BlockCodes.RED, BlockCodes.YELLOW, BlockCodes.WHITE]

var period: int = PlayerStats.Period.DAY
## [{rank, name, code, score}] cho TOP_COUNT người đầu.
var entries: Array[Dictionary] = []
## 0 = chưa có điểm nên chưa có hạng.
var you_rank: int = 0
var you_score: int = 0
var you_name: String = ""
var you_code: int = BlockCodes.BLUE
## Dương = lên hạng so với lần xem trước.
var you_delta: int = 0

static func build(profile: PlayerProfile, p_period: int, end_unix: float) -> RankingBoard:
	var board: RankingBoard = RankingBoard.new()
	board.period = p_period
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("%s|%d" % [PlayerStats.day_key(end_unix), p_period])
	var bots: Array[Dictionary] = []
	for i in POOL_SIZE:
		var score: int = int(float(TOP_SCORES[p_period]) * pow(DECAY, float(i)) * rng.randf_range(JITTER_MIN, JITTER_MAX))
		var label: String = NAMES[rng.randi() % NAMES.size()]
		bots.append({"name": label if i < NAMES.size() else "%s%d" % [label, rng.randi_range(1, 99)], "code": BOT_CODES[rng.randi() % BOT_CODES.size()], "score": score})
	bots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.score) > int(b.score))
	for i in TOP_COUNT:
		board.entries.append({"rank": i + 1, "name": bots[i].name, "code": bots[i].code, "score": bots[i].score})
	board.you_name = profile.player_name
	board.you_code = profile.mascot_code
	board.you_score = PlayerStats.period_score(profile, p_period, end_unix)
	if board.you_score > 0:
		var ahead: int = 0
		for bot in bots:
			if int(bot.score) > board.you_score:
				ahead += 1
		board.you_rank = ahead + 1
		var before: int = int(profile.last_ranks.get(str(p_period), board.you_rank))
		board.you_delta = before - board.you_rank
	return board

## Lưu hạng hiện tại để lần xem sau so sánh.
func remember(profile: PlayerProfile) -> void:
	if you_rank > 0:
		profile.last_ranks[str(period)] = you_rank

## "Top 14%" theo nhóm người chơi mô phỏng; 0 nếu chưa có hạng.
func top_percent() -> int:
	if you_rank <= 0:
		return 0
	return maxi(1, (PERCENT * you_rank + POOL_SIZE - 1) / POOL_SIZE)
