extends BaseScene
class_name RankingScene
## Màn Ranking (mockup RA): bục podium top 3, danh sách hạng 4–7, thẻ hạng của bạn, tab Day/Week/Month,
## nút Player. Mở từ nút BEST ở màn chính. Dữ liệu hiện là bảng mô phỏng offline (xem RankingBoard).
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_back_button_pressed, _on_player_button_pressed, _on_global_button_pressed, _on_achievements_button_pressed, _on_tab_pressed (binds: period), _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

const TEXT_NO_SCORE: String = "Play a game to get ranked"
const PODIUM_SLOTS: int = 3

@onready var _mini_mascot: BlockCell = %MiniMascot
@onready var _day_tab: Button = %DayTab
@onready var _podium_first: PodiumColumn = %PodiumFirst
@onready var _podium_second: PodiumColumn = %PodiumSecond
@onready var _podium_third: PodiumColumn = %PodiumThird
@onready var _list_box: VBoxContainer = %ListBox
@onready var _you_mascot: BlockCell = %YouMascot
@onready var _you_name: Label = %YouName
@onready var _you_sub: Label = %YouSub
@onready var _you_rank: Label = %YouRank
@onready var _you_delta_up: Label = %YouDeltaUp
@onready var _you_delta_down: Label = %YouDeltaDown
@onready var _anim: RankingAnimationController = %AnimationController

## Các kỳ đã xem trong lần mở này; rời màn thì lưu hạng để lần sau hiện mũi tên.
var _shown: Dictionary = {}
## Kỳ đang xem (để mở đúng bảng Google Play).
var _period: int = PlayerStats.Period.DAY

func _on_scene_ready() -> void:
	SaveManager.load_profile()
	_mini_mascot.set_code(SaveManager.profile.mascot_code)
	_day_tab.set_pressed_no_signal(true)
	_show_period(PlayerStats.Period.DAY)
	_anim.play_enter()

func _show_period(period: int) -> void:
	_period = period
	var profile: PlayerProfile = SaveManager.profile
	var board: RankingBoard = RankingBoard.build(profile, period, PlayerStats.now_unix())
	_shown[period] = board
	_podium_first.set_entry(board.entries[0])
	_podium_second.set_entry(board.entries[1])
	_podium_third.set_entry(board.entries[PODIUM_SLOTS - 1])
	var index: int = 0
	for row in _list_box.get_children():
		var entry: Dictionary = board.entries[PODIUM_SLOTS + index]
		(row as RankRow).set_entry(int(entry.rank), str(entry.name), int(entry.score), int(entry.code))
		index += 1
	_you_mascot.set_code(board.you_code)
	_you_name.text = board.you_name
	_you_rank.text = "#%d" % board.you_rank if board.you_rank > 0 else "#--"
	_you_sub.text = tr("Score %s") % NumberFormat.with_commas(board.you_score) if board.you_rank > 0 else TEXT_NO_SCORE
	_you_delta_up.text = "▲ %d" % board.you_delta if board.you_delta > 0 else ""
	_you_delta_down.text = "▼ %d" % absi(board.you_delta) if board.you_delta < 0 else ""

## Lưu hạng các kỳ đã xem rồi mới đổi màn.
func _leave_to(scene_id: StringName) -> void:
	for period in _shown:
		(_shown[period] as RankingBoard).remember(SaveManager.profile)
	SaveManager.save_profile()
	SceneManager.change_scene(scene_id)

func _on_back_button_pressed() -> void:
	_leave_to(SceneIds.MAIN_MENU)

func _on_player_button_pressed() -> void:
	_leave_to(SceneIds.PLAYER)

func _on_global_button_pressed() -> void:
	GameServices.show_leaderboard(_period)

func _on_achievements_button_pressed() -> void:
	GameServices.show_achievements()

func _on_tab_pressed(period: int) -> void:
	_show_period(period)

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_enter(animation_name):
		_anim.play_idle()
