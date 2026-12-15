extends Node
## Cầu nối Google Play Games Services (addon GodotPlayGameServices): đăng nhập, bảng xếp hạng, thành tựu.
## Chỉ hoạt động trên Android có plugin; trên PC/editor mọi hàm là no-op an toàn (is_available() = false).
## ID thật nằm ở PlayGamesIds. Mục còn "REPLACE_..." bị bỏ qua.
##
## Scene contract (scenes/autoload/game_services.tscn)
## Exports:  (none)
## Emits:    status_changed
## Handlers wired in scene: _on_sign_in_user_authenticated, _on_leaderboards_score_submitted, _on_leaderboards_score_loaded
## Subscribes in code (EventBus/Model): EventBus.achievement_unlocked, EventBus.achievement_progress

signal status_changed

const ANDROID_OS: String = "Android"
const LOG_TAG: String = "play"

@onready var _sign_in: PlayGamesSignInClient = %SignIn
@onready var _achievements: PlayGamesAchievementsClient = %Achievements
@onready var _leaderboards: PlayGamesLeaderboardsClient = %Leaderboards

var _available: bool = false
var _signed_in: bool = false
## Điểm ván chờ gửi (khi chưa đăng nhập).
var _pending_score: int = 0
## Các kỳ còn phải hỏi hạng (TimeSpan); phần tử đầu là kỳ đang chờ Google trả lời.
var _rank_queue: Array[int] = []

func _enter_tree() -> void:
	# Phải khởi tạo plugin trước khi các client con chạy _ready.
	if OS.get_name() == ANDROID_OS:
		_available = GodotPlayGameServices.initialize() == GodotPlayGameServices.PlayGamesPluginError.OK
		GameLog.info(LOG_TAG, "initialize plugin available=%s" % _available)
	else:
		GameLog.info(LOG_TAG, "bỏ qua: không phải Android (os=%s)" % OS.get_name())

func _ready() -> void:
	EventBus.achievement_unlocked.connect(_on_achievement_unlocked)  # code-connect: EventBus
	EventBus.achievement_progress.connect(_on_achievement_progress)  # code-connect: EventBus
	if _available:
		_sign_in.is_authenticated()

func is_available() -> bool:
	return _available

func is_signed_in() -> bool:
	return _signed_in

## Đăng nhập thủ công (nút người chơi bấm).
func sign_in() -> void:
	if _available:
		GameLog.info(LOG_TAG, "sign_in yêu cầu đăng nhập thủ công")
		_sign_in.sign_in()

## Gửi điểm một ván lên bảng xếp hạng. Chưa đăng nhập thì giữ điểm cao nhất và gửi sau khi đăng nhập.
func submit_score(score: int) -> void:
	if not _available or score <= 0:
		return
	if not PlayGamesIds.is_configured(PlayGamesIds.LEADERBOARD_BEST):
		GameLog.warn(LOG_TAG, "submit_score bỏ qua: chưa điền ID leaderboard (PlayGamesIds.LEADERBOARD_BEST)")
		return
	if _signed_in:
		GameLog.info(LOG_TAG, "submit_score score=%d" % score)
		_leaderboards.submit_score(PlayGamesIds.LEADERBOARD_BEST, score)
	else:
		_pending_score = maxi(_pending_score, score)
		GameLog.info(LOG_TAG, "submit_score chờ đăng nhập pending=%d" % _pending_score)

## Mở bảng xếp hạng Google Play theo kỳ (PlayerStats.Period: DAY/WEEK/MONTH; MONTH dùng All time vì Google không có kỳ tháng).
func show_leaderboard(period: int) -> void:
	if not _available:
		return
	if not PlayGamesIds.is_configured(PlayGamesIds.LEADERBOARD_BEST):
		GameLog.warn(LOG_TAG, "show_leaderboard bỏ qua: chưa điền ID leaderboard")
		return
	if not _signed_in:
		GameLog.info(LOG_TAG, "show_leaderboard chưa đăng nhập -> sign_in")
		_sign_in.sign_in()
		return
	GameLog.info(LOG_TAG, "show_leaderboard period=%d" % period)
	_leaderboards.show_leaderboard_for_time_span(PlayGamesIds.LEADERBOARD_BEST, _time_span(period))

func show_achievements() -> void:
	if not _available:
		return
	if not _signed_in:
		GameLog.info(LOG_TAG, "show_achievements chưa đăng nhập -> sign_in")
		_sign_in.sign_in()
		return
	GameLog.info(LOG_TAG, "show_achievements")
	_achievements.show_achievements()

static func _time_span(period: int) -> int:
	match period:
		PlayerStats.Period.DAY:
			return PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_DAILY
		PlayerStats.Period.WEEK:
			return PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_WEEKLY
	return PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_ALL_TIME

func _on_achievement_unlocked(id: StringName) -> void:
	if not _available or not _signed_in or AchievementRules.is_incremental(id):
		return
	var remote: String = PlayGamesIds.achievement_id(id)
	if remote.is_empty():
		GameLog.info(LOG_TAG, "unlock %s chỉ lưu local (chưa điền ID Google)" % id)
		return
	GameLog.info(LOG_TAG, "unlock %s -> %s" % [id, remote])
	_achievements.unlock_achievement(remote)

## Thành tựu tăng dần: đặt thẳng số bước hiện có (Google tự chặn không cho giảm).
func _on_achievement_progress(id: StringName, steps: int) -> void:
	if not _available or not _signed_in or steps <= 0:
		return
	var remote: String = PlayGamesIds.achievement_id(id)
	if remote.is_empty():
		return
	GameLog.info(LOG_TAG, "steps %s=%d -> %s" % [id, steps, remote])
	_achievements.set_achievement_steps(remote, steps)

## Điểm vừa gửi xong: hỏi lại hạng của người chơi để xét thành tựu top_10_daily / rank_one.
func _on_leaderboards_score_submitted(is_submitted: bool, leaderboard_id: String) -> void:
	GameLog.info(LOG_TAG, "score_submitted ok=%s id=%s" % [is_submitted, leaderboard_id])
	if is_submitted and leaderboard_id == PlayGamesIds.LEADERBOARD_BEST:
		_request_ranks()

func _request_ranks() -> void:
	if not _available or not _signed_in or not _rank_queue.is_empty():
		return
	_rank_queue = [
		PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_DAILY,
		PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_WEEKLY,
		PlayGamesLeaderboardVariant.TimeSpan.TIME_SPAN_ALL_TIME,
	]
	_ask_next_rank()

func _ask_next_rank() -> void:
	_leaderboards.load_player_score(PlayGamesIds.LEADERBOARD_BEST, _rank_queue[0] as PlayGamesLeaderboardVariant.TimeSpan, PlayGamesLeaderboardVariant.Collection.COLLECTION_PUBLIC)

## Google trả hạng của kỳ đầu hàng đợi; xét thành tựu rồi hỏi kỳ kế.
func _on_leaderboards_score_loaded(leaderboard_id: String, score: PlayGamesLeaderboardScore) -> void:
	if _rank_queue.is_empty() or leaderboard_id != PlayGamesIds.LEADERBOARD_BEST:
		return
	var span: int = _rank_queue.pop_front()
	var rank: int = score.rank if score != null else 0
	GameLog.info(LOG_TAG, "rank span=%d rank=%d" % [span, rank])
	var changed: bool = false
	for id in AchievementRules.rank_earned(span, rank):
		if not AchievementManager.is_unlocked(id):
			AchievementManager.unlock(id)
			changed = true
	if changed:
		SaveManager.save_profile()
	if not _rank_queue.is_empty():
		_ask_next_rank()

func _on_sign_in_user_authenticated(is_authenticated: bool) -> void:
	_signed_in = is_authenticated
	GameLog.info(LOG_TAG, "user_authenticated signed_in=%s" % is_authenticated)
	if is_authenticated:
		_flush_after_sign_in()
	status_changed.emit()

## Vừa đăng nhập: gửi điểm đang chờ và đẩy các thành tựu đã mở trước đó lên Google.
func _flush_after_sign_in() -> void:
	if _pending_score > 0:
		var score: int = _pending_score
		_pending_score = 0
		submit_score(score)
	if SaveManager.profile.best_score > 0:
		submit_score(SaveManager.profile.best_score)
	for local_id in SaveManager.profile.achievements:
		_on_achievement_unlocked(StringName(local_id))
	if SaveManager.profile.best_score > 0:
		_request_ranks()
	var steps: Dictionary = AchievementRules.progress(SaveManager.profile)
	for id in steps:
		_on_achievement_progress(id, int(steps[id]))
