extends RefCounted
class_name RunSummary
## Dữ liệu cho popup Revive và Game Over: điểm, kỷ lục, lượt, combo, lý do thua.

var score: int = 0
var best: int = 0
## Kỷ lục trước ván này (để hiện "+N so với kỷ lục cũ").
var previous_best: int = 0
var turns: int = 0
var best_multiplier: float = 1.0
var lines: int = 0
var title: String = ""
var is_new_best: bool = false

## `previous_best` = kỷ lục trước ván này. Kỷ lục hiển thị là max(previous_best, score).
static func build(state: GameState, p_title: String, previous_best: int) -> RunSummary:
	var summary: RunSummary = RunSummary.new()
	summary.score = state.score
	summary.is_new_best = state.score > previous_best
	summary.best = maxi(previous_best, state.score)
	summary.previous_best = previous_best
	summary.turns = state.turns_played()
	summary.best_multiplier = state.best_multiplier()
	summary.lines = state.lines_cleared
	summary.title = p_title
	return summary

## Số điểm còn thiếu để chạm kỷ lục, 0 nếu đã vượt.
func gap_to_best() -> int:
	return 0 if is_new_best else best - score

## Số điểm vượt kỷ lục cũ, 0 nếu chưa vượt.
func gain_over_previous() -> int:
	return score - previous_best if is_new_best else 0

func share_text() -> String:
	return "Block Color: I scored %d in %d turns!" % [score, turns]
