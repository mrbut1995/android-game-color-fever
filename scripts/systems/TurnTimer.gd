extends RefCounted
class_name TurnTimer
## Công thức đồng hồ mỗi lượt (GDD 1.3 mục 7.2 và 6.2 bước 5). Hàm thuần.

## T(fireTurn) = max(t_min, t0 * decay^fireTurn)
static func turn_time(config: GameConfig, fire_turn: int) -> float:
	return maxf(config.t_min, config.t0 * pow(config.decay, float(fire_turn)))

## Thời gian nạp lại sau một cú bắn: min(cap x T, T + bonus).
static func refill(config: GameConfig, fire_turn: int, bonus_sec: float) -> float:
	var base: float = turn_time(config, fire_turn)
	return minf(config.max_time_cap_mult * base, base + bonus_sec)
