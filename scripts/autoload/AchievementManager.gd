extends Node
## Quản lý thành tựu. Lưu vào SaveManager.profile.achievements.

const DEFINITIONS: Dictionary = {
	&"first_game": "Tia lửa đầu tiên", &"first_pickup": "May mắn",
	&"score_1000": "Khởi động", &"score_5000": "Vào guồng", &"score_10000": "Năm chữ số",
	&"score_25000": "Tay chơi lớn", &"score_50000": "Sốt cao", &"score_100000": "Sáu chữ số",
	&"score_250000": "Huyền thoại Color Fever",
	&"combo_3": "Hat-trick", &"combo_5": "Cháy rực", &"combo_8": "Không thể cản",
	&"combo_12": "Cuồng combo", &"combo_20": "Thần combo",
	&"lines_one_game_5": "Dọn gọn", &"lines_one_game_15": "Vũ công hàng",
	&"games_10": "Khách quen", &"games_50": "Tận tâm", &"games_1000": "Không dừng được",
	&"total_1m": "Triệu phú",
	&"streak_3days": "Thành thói quen", &"streak_7days": "Chiến binh tuần", &"streak_30days": "Bậc thầy tháng",
	&"level_5": "Ngôi sao mới nổi", &"level_15": "Kỳ cựu", &"level_30": "Lão làng",
	&"pick_mascot": "Chọn khối của bạn",
	&"all_themes": "Thợ săn phong cách", &"top_10_daily": "Top 10 ngày", &"rank_one": "Số một",
	&"first_rotate": "Bác sĩ xoay", &"first_fire": "Khai hoả", &"first_line": "Thẳng hàng", &"first_mix": "Nhà hoá học màu",
	&"perfect_10": "Xạ thủ", &"lines_double": "Một được hai", &"lines_triple": "Bộ ba", &"lines_quad": "Cú đại thắng",
	&"lines_total_500": "Nhà sưu tầm hàng",
	&"mix_orange": "Hoàng hôn", &"mix_green": "Lá xanh", &"mix_purple": "Chạm hoàng gia", &"mix_all_one_game": "Đủ bảng màu",
	&"mix_total_100": "Học việc pha màu", &"mix_total_1000": "Bậc thầy pha màu",
	&"survive_2min": "Trụ vững", &"survive_5min": "Marathon", &"clear_board": "Sạch bong",
	&"no_revive_5000": "Không phao cứu sinh", &"comeback": "Hơi thở thứ hai",
}

func _ready() -> void:
	EventBus.item_picked_up.connect(_on_item_picked_up)
	EventBus.settings_changed.connect(_record_theme)  # code-connect: EventBus
	_record_theme()

func is_unlocked(id: StringName) -> bool:
	return String(id) in SaveManager.profile.achievements

func unlock(id: StringName) -> void:
	if is_unlocked(id):
		return
	SaveManager.profile.achievements.append(String(id))
	GameLog.info("achievement", "mở %s (%d/%d)" % [id, SaveManager.profile.achievements.size(), DEFINITIONS.size()])
	EventBus.achievement_unlocked.emit(id)

func _on_item_picked_up(_model: ItemModel, _by: WorldEntity) -> void:
	unlock(&"first_pickup")

## Sau một ván (hồ sơ đã ghi nhận ván này): mở thành tựu đạt được và báo tiến độ các thành tựu tăng dần.
func unlock_for_run(profile: PlayerProfile, run: RunStats, unix: float) -> void:
	for id in AchievementRules.earned(profile, run, unix):
		unlock(id)
	report_progress(profile)

func report_progress(profile: PlayerProfile) -> void:
	var steps: Dictionary = AchievementRules.progress(profile)
	for id in steps:
		EventBus.achievement_progress.emit(id, int(steps[id]))

## Ghi nhận theme đang dùng (thành tựu all_themes); đủ cả bốn theme thì mở.
func _record_theme() -> void:
	var id: String = SettingsManager.data.theme_id
	if id.is_empty() or id in SaveManager.profile.themes_used:
		return
	SaveManager.profile.themes_used.append(id)
	report_progress(SaveManager.profile)
	if SaveManager.profile.themes_used.size() >= ThemeCatalog.ORDER.size():
		unlock(&"all_themes")
	SaveManager.save_profile()
