extends Resource
class_name GameConfig
## Thông số cân bằng và điều khiển (GDD 1.3 mục 7, 8; UI Spec 1.3 mục 3). Chỉnh ở data/config/game_config.tres.

@export_group("Timer")
## Thời gian lượt đầu (giây).
@export_range(1.0, 60.0, 0.1) var t0: float = 13.5
## Thời gian lượt tối thiểu (giây).
@export_range(1.0, 60.0, 0.1) var t_min: float = 6.8
## Hệ số giảm thời gian mỗi lượt bắn.
@export_range(0.9, 1.0, 0.001) var decay: float = 0.99
## Trần thời gian một lượt = hệ số này x T(fireTurn).
@export_range(1.0, 2.0, 0.01) var max_time_cap_mult: float = 1.35
## Giây thưởng cho mỗi ô màu khi Perfect Bar.
@export_range(0.0, 2.0, 0.01) var perfect_sec_per_block: float = 0.35
## Ân hạn khi hết giờ lúc đang nhắm bắn (Coyote Time).
@export_range(0.0, 2.0, 0.05) var aim_coyote_sec: float = 0.4

@export_group("Score")
## Cộng thêm vào hệ số nhân cho mỗi streak.
@export_range(0.0, 1.0, 0.01) var streak_step: float = 0.15
## Streak tối đa được tính vào hệ số nhân.
@export_range(1, 20) var streak_cap: int = 10
@export var score_basic_match: int = 20
@export var score_strip_layer: int = 25
@export var score_mixed_match: int = 40
@export var score_white_vs_basic: int = 20
@export var score_white_vs_mixed: int = 30
@export var score_white_vs_black: int = 50
@export var score_white_vs_white: int = 20
@export var score_line4: int = 250
@export var score_line5: int = 400
@export var score_perfect_per_block: int = 30
## Số ô liền kề cùng chứa một màu tối thiểu để xoá lớp màu đó (theo hàng/cột).
@export_range(3, 5) var line_clear_min: int = 4

@export_group("Board clear")
## Thưởng khi xoá sạch board (chỉ còn khối Đen), cộng vào điểm của lượt trước khi nhân hệ số.
@export var board_clear_bonus: int = 400
## Streak cộng thêm khi xoá sạch board.
@export_range(0, 10) var board_clear_streak: int = 2
## Số khối cơ bản mới đặt lên board sau khi xoá sạch.
@export_range(1, 8) var board_clear_count: int = 4

@export_group("Revive")
## Số lần Revive tối đa mỗi ván.
@export var revive_max_per_run: int = 1
## Số ô Đen tối đa còn lại ở lõi 3x3 sau Border Sweep.
@export var revive_core_max_black: int = 1
## Đếm ngược 3-2-1 trước khi đồng hồ chạy lại (giây).
@export var revive_countdown_sec: float = 3.0

@export_group("Gesture")
## Tap: di chuyển tối đa (dp) và thời gian tối đa (ms).
@export var tap_max_move: float = 10.0
@export var tap_max_ms: int = 250
## Khoảng kéo tối thiểu (dp) để khoá cử chỉ.
@export var lock_distance: float = 12.0
## Trục chính phải lớn hơn trục phụ bấy nhiêu lần.
@export var axis_ratio: float = 1.5
## Kéo từ Slot vào Board: nhả sau khi kéo tối thiểu bấy nhiêu dp thì bắn.
@export var fire_inward: float = 24.0
## Quick Fire trong Board: kéo tối thiểu bấy nhiêu dp thì bắn.
@export var quick_fire_distance: float = 40.0
## Ghost Preview tắt lại khi kéo lùi quá ngưỡng bắn bấy nhiêu dp (tránh nhấp nháy khi tay run).
@export var ghost_hysteresis: float = 8.0
## Bước xoay vòng một nấc (dp).
@export var rotate_step: float = 46.0

@export_group("Hint")
## Hint tay hiện khi người chơi đứng yên bấy nhiêu phần của thời gian một lượt (1/3 thanh đếm ngược).
@export_range(0.1, 1.0, 0.01) var hint_idle_fraction: float = 0.33
## Hệ số tốc độ đồng hồ lượt khi hint đang hiện (nhỏ hơn 1 = chậm lại để người chơi kịp hiểu).
@export_range(0.1, 1.0, 0.05) var hint_time_scale: float = 0.3
## Hint kế tiếp (sau khi đã hiện hint đầu hoặc người chơi đã làm một thao tác) hiện sớm hơn: chỉ cần đứng yên bấy nhiêu phần thời gian lượt.
@export_range(0.05, 1.0, 0.01) var hint_followup_fraction: float = 0.2
## Người chơi đã cần hint trong ván này: đồng hồ lượt chạy chậm hệ số này suốt các lượt hướng dẫn (kể cả lúc hint chưa hiện).
@export_range(0.1, 1.0, 0.05) var hint_beginner_time_scale: float = 0.55
## Chỉ hiện hint trong bấy nhiêu lượt bắn đầu của ván (mỗi lượt hướng dẫn lại từ đầu).
@export_range(0, 20) var hint_max_turns: int = 5

@export_group("Rotation")
## Số đoạn thanh Rotation (cố định ở mọi giai đoạn); mỗi nấc xoay trừ `rotation_cost_per_step`.
@export_range(1, 20) var rotation_max: int = 10
## Nạp cố định mỗi cú bắn được chấp nhận (0 = không nạp theo lượt).
@export_range(0, 5) var rotation_refill_per_shot: int = 0
## Mỗi khối bị phá (DESTROY) trong cú bắn nạp thêm bấy nhiêu đoạn.
@export_range(0, 5) var rotation_refill_per_destroyed_block: int = 1
## Tổng đoạn nạp từ phá khối tối đa mỗi cú bắn.
@export_range(0, 10) var rotation_refill_cap_per_shot: int = 3
## Sau mỗi cú bắn được chấp nhận, Rotation luôn >= mức này (tránh kẹt chỉ vì hết Rotation).
@export_range(0, 10) var rotation_floor_after_shot: int = 1
@export_range(1, 5) var rotation_cost_per_step: int = 1

@export_group("Spawn")
## Board có từ bấy nhiêu ô trở lên thì không báo trước và bỏ qua lượt spawn.
@export_range(1, 25) var spawn_board_max_occupied: int = 20

@export_group("Difficulty")
@export var stages: Array[StageDefinition] = []

## Giai đoạn áp dụng cho lượt `fire_turn`. Chưa cấu hình thì dùng giai đoạn mặc định.
func stage_for(fire_turn: int) -> StageDefinition:
	for stage in stages:
		if stage.max_turn < 0 or fire_turn <= stage.max_turn:
			return stage
	return StageDefinition.new()
