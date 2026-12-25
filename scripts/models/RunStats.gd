extends RefCounted
class_name RunStats
## Số liệu của MỘT ván để xét thành tựu: số lần xoay/bắn, bắn hoàn hảo, đường xoá mỗi phát, khối bị bóc lớp theo màu,
## sạch board, hồi sinh, thời gian sống. GameActions cập nhật; cuối ván `apply_to` cộng dồn vào hồ sơ.

var score: int = 0
var best_streak: int = 0
var seconds: float = 0.0
var fires: int = 0
var rotates: int = 0
var perfect_shots: int = 0
var lines: int = 0
var best_lines_per_shot: int = 0
## Mã màu bị bóc lớp trong ván -> số lần (màu chung của khối bắn và khối bị bắn).
var strips: Dictionary = {}
var spawn_lines: int = 0
var board_cleared: bool = false
var revived: bool = false
var score_at_revive: int = 0

func add_time(delta: float) -> void:
	seconds += delta

func on_rotated(steps: int) -> void:
	if steps != 0:
		rotates += 1

## Gọi sau khi một phát bắn đã áp vào board (board_after = board sau khi xoá đường).
func on_fired(result: FireResult, line: LineClearResult, board_after: PackedInt32Array) -> void:
	fires += 1
	if result.is_perfect():
		perfect_shots += 1
	lines += line.lines
	best_lines_per_shot = maxi(best_lines_per_shot, line.lines)
	for fx in result.lanes:
		if fx.kind == LaneFx.Kind.STRIP:
			for color in BlockCodes.shared_colors(fx.code, fx.target_code):
				strips[color] = int(strips.get(color, 0)) + 1
	board_cleared = board_cleared or _is_empty(board_after)

func on_revived(current_score: int) -> void:
	revived = true
	score_at_revive = current_score

func strip_total() -> int:
	var total: int = 0
	for code in strips:
		total += int(strips[code])
	return total

## Cộng dồn số liệu ván vào hồ sơ (gọi một lần cuối ván).
func apply_to(profile: PlayerProfile) -> void:
	profile.fires_total += fires
	profile.rotates_total += rotates
	profile.perfect_total += perfect_shots
	profile.lines_total += lines
	profile.strips_total += strip_total()
	for code in strips:
		var key: String = str(code)
		profile.strip_counts[key] = int(profile.strip_counts.get(key, 0)) + int(strips[code])

static func _is_empty(board: PackedInt32Array) -> bool:
	for cell in board:
		if cell != BlockCodes.EMPTY:
			return false
	return true
