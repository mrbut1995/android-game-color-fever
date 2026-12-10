extends BaseScene
class_name PlayerScene
## Màn Player (mockup PB): hồ sơ gọn (mascot, tên sửa được, Lv, quốc gia, XP), hạng Day/Week/Month,
## biểu đồ điểm 7 ngày và thống kê. Mở từ nút Player ở màn Ranking.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_back_button_pressed, _on_edit_button_pressed, _on_name_edit_text_submitted
## Subscribes in code (EventBus/Model): (none)

const CHART_DAYS: int = 7
const COMBO_PREFIX: String = "×"

@onready var _mascot: BlockCell = %Mascot
@onready var _name_label: Label = %NameLabel
@onready var _name_edit: LineEdit = %NameEdit
@onready var _level_label: Label = %LevelLabel
@onready var _country_label: Label = %CountryLabel
@onready var _xp_bar: ProgressBar = %XpBar
@onready var _xp_label: Label = %XpLabel
@onready var _day_card: RankCard = %DayCard
@onready var _week_card: RankCard = %WeekCard
@onready var _month_card: RankCard = %MonthCard
@onready var _chart_best: Label = %ChartBest
@onready var _bars: HBoxContainer = %BarsRow
@onready var _games_row: StatRow = %GamesRow
@onready var _average_row: StatRow = %AverageRow
@onready var _combo_row: StatRow = %ComboRow

func _on_scene_ready() -> void:
	SaveManager.load_profile()
	_name_edit.visible = false
	_refresh()

func _refresh() -> void:
	var profile: PlayerProfile = SaveManager.profile
	var now: float = PlayerStats.now_unix()
	_mascot.set_code(profile.mascot_code)
	_name_label.text = profile.player_name
	_level_label.text = tr("Lv %d") % PlayerStats.level(profile.xp)
	_country_label.text = profile.country
	_xp_bar.max_value = PlayerStats.XP_PER_LEVEL
	_xp_bar.value = PlayerStats.xp_in_level(profile.xp)
	_xp_label.text = "%s XP" % NumberFormat.with_commas(profile.xp)
	_day_card.set_board(RankingBoard.build(profile, PlayerStats.Period.DAY, now))
	_week_card.set_board(RankingBoard.build(profile, PlayerStats.Period.WEEK, now))
	_month_card.set_board(RankingBoard.build(profile, PlayerStats.Period.MONTH, now))
	_refresh_chart(profile, now)
	_games_row.set_value(NumberFormat.with_commas(profile.games_played))
	_average_row.set_value(NumberFormat.with_commas(PlayerStats.average_score(profile)))
	_combo_row.set_value("%s%d" % [COMBO_PREFIX, roundi(profile.best_combo)])

func _refresh_chart(profile: PlayerProfile, now: float) -> void:
	var days: Array[Dictionary] = PlayerStats.last_days(profile, now, CHART_DAYS)
	var best: int = 0
	for day in days:
		best = maxi(best, int(day.score))
	_chart_best.text = tr("Best %s") % NumberFormat.with_commas(best)
	var index: int = 0
	for bar in _bars.get_children():
		var day: Dictionary = days[index]
		var ratio: float = 0.0 if best <= 0 else float(int(day.score)) / float(best)
		(bar as ChartBar).set_value(ratio, str(day.label), best > 0 and int(day.score) == best)
		index += 1

func _on_back_button_pressed() -> void:
	SceneManager.change_scene(SceneIds.RANKING)

## Bấm bút: mở ô nhập tên; bấm lần nữa thì lưu.
func _on_edit_button_pressed() -> void:
	if _name_edit.visible:
		_commit_name(_name_edit.text)
		return
	_name_edit.text = SaveManager.profile.player_name
	_name_edit.visible = true
	_name_label.visible = false
	_name_edit.grab_focus()

func _on_name_edit_text_submitted(text: String) -> void:
	_commit_name(text)

func _commit_name(text: String) -> void:
	var clean: String = text.strip_edges()
	if not clean.is_empty():
		SaveManager.profile.player_name = clean
		SaveManager.save_profile()
	_name_edit.visible = false
	_name_label.visible = true
	_refresh()
