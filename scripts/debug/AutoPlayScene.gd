extends Node
class_name AutoPlayScene
## DEV ONLY. Scene tự chơi game để xem game có chạy đúng không. CHỈ chạy được khi mở bằng Godot editor
## (Open Scene `scenes/debug/autoplay.tscn` rồi Run Current Scene / F6): bản export hoặc chạy ngoài editor
## sẽ tự quay về menu chính. Không có đường vào từ trong game.
##
## Scene contract
## Exports:  game_scene
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): GameActions (fired, rejected, rotate_denied, spawned, game_over) của ván đang chạy.
##
## Phím: Space dừng/chạy bot · ↑/↓ đổi tốc độ · M đổi SMART/CHAOS · Esc thoát.

const THINK_INTERVAL: float = 0.45
const POPUP_INTERVAL: float = 0.5
const INFO_INTERVAL: float = 0.2
const SPEEDS: Array[float] = [0.5, 1.0, 2.0, 4.0, 8.0]
const DEFAULT_SPEED_INDEX: int = 1
const LOG_TAG: String = "autoplay"
const MAX_VIOLATIONS_SHOWN: int = 2

## Scene màn chơi thật (block_game.tscn) mà bot điều khiển.
@export var game_scene: PackedScene

@onready var _info: Label = %InfoLabel

var _game: Node
var _arena: Node
var _bot: AutoPlayBot
var _actions: GameActions
var _think_timer: float = 0.0
var _popup_timer: float = 0.0
var _info_timer: float = 0.0
var _speed_index: int = DEFAULT_SPEED_INDEX
var _paused: bool = false
var _runs: int = 0
var _last_score: int = 0
var _parks: int = 0
var _rotates: int = 0
var _fires: int = 0
var _denied: int = 0
var _rejected: int = 0
var _spawns: int = 0
var _spawn_lines: int = 0
var _lines: int = 0
var _revives: int = 0
var _violations: Dictionary = {}

func _ready() -> void:
	if not OS.has_feature("editor"):
		push_error("AutoPlay: chỉ chạy được khi mở bằng Godot editor.")
		SceneManager.change_scene.call_deferred(SceneIds.MAIN_MENU, false)
		return
	_game = game_scene.instantiate()
	add_child(_game)
	move_child(_game, 0)
	_arena = _game.get("_arena") as Node
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	_bot = AutoPlayBot.new(_game.get("config") as GameConfig, rng)
	_apply_speed()
	GameLog.info(LOG_TAG, "bắt đầu autoplay (editor)")

func _exit_tree() -> void:
	Engine.time_scale = 1.0

func _unhandled_input(event: InputEvent) -> void:
	if _bot == null or not (event is InputEventKey) or not event.is_pressed() or event.is_echo():
		return
	match (event as InputEventKey).keycode:
		KEY_SPACE:
			_paused = not _paused
		KEY_UP:
			_speed_index = mini(_speed_index + 1, SPEEDS.size() - 1)
			_apply_speed()
		KEY_DOWN:
			_speed_index = maxi(_speed_index - 1, 0)
			_apply_speed()
		KEY_M:
			_bot.mode = AutoPlayBot.Mode.CHAOS if _bot.mode == AutoPlayBot.Mode.SMART else AutoPlayBot.Mode.SMART
			_bot.reset()
		KEY_ESCAPE:
			get_tree().quit()

func _process(delta: float) -> void:
	if _bot == null:
		return
	_popup_timer += delta
	if _popup_timer >= POPUP_INTERVAL:
		_popup_timer = 0.0
		_press_popup_buttons()
	var actions: GameActions = _game.get("_actions") as GameActions
	if actions == null:
		return
	if actions != _actions:
		_on_new_run(actions)
	_info_timer += delta
	if _info_timer >= INFO_INTERVAL:
		_info_timer = 0.0
		_refresh_info()
	_think_timer += delta
	if _paused or _think_timer < THINK_INTERVAL or not _can_act():
		return
	_think_timer = 0.0
	_report(AutoPlayChecks.check(actions.state, actions.state.config))
	if actions.state.score < _last_score:
		_report(PackedStringArray(["Điểm giảm giữa ván: %d → %d" % [_last_score, actions.state.score]]))
	_last_score = actions.state.score
	_perform(_bot.next_move(actions.state))

## Không thao tác khi game đang chạy hiệu ứng vào màn / đếm ngược / hiệu ứng bắn / popup, hoặc ván đã hết.
func _can_act() -> bool:
	if _actions.is_over or _game.get("_entering") or _actions.countdown_left() > 0.0:
		return false
	if _arena.get("_fx_active") or not _arena.get("input_enabled"):
		return false
	var popups: PopupController = _game.get("popup_controller") as PopupController
	return popups == null or not popups.has_open_popup()

## Gọi đúng các hàm mà cử chỉ của người chơi gọi, để View chạy animation như khi chơi thật.
func _perform(move: AutoPlayMove) -> void:
	match move.kind:
		AutoPlayMove.Kind.PARK:
			_parks += 1
			_arena.call("_on_gestures_park_requested", move.side)
		AutoPlayMove.Kind.ROTATE:
			_rotates += 1
			_arena.call("_on_gestures_rotated", move.side, move.steps)
		AutoPlayMove.Kind.FIRE:
			_fires += 1
			_arena.call("_on_gestures_fire_requested", move.side)

func _on_new_run(actions: GameActions) -> void:
	_actions = actions
	_runs += 1
	_last_score = 0
	_bot.reset()
	_think_timer = 0.0
	actions.fired.connect(_on_actions_fired)  # code-connect: model
	actions.rejected.connect(_on_actions_rejected)  # code-connect: model
	actions.rotate_denied.connect(_on_actions_rotate_denied)  # code-connect: model
	actions.spawned.connect(_on_actions_spawned)  # code-connect: model
	actions.game_over.connect(_on_actions_game_over)  # code-connect: model
	GameLog.info(LOG_TAG, "ván #%d bắt đầu" % _runs)

func _on_actions_fired(_side: int, _result: FireResult, line: LineClearResult, _gained: int) -> void:
	_lines += line.lines

func _on_actions_rejected(_side: int) -> void:
	_rejected += 1

func _on_actions_rotate_denied(_side: int) -> void:
	_denied += 1

func _on_actions_spawned(_cells: PackedInt32Array, _codes: PackedInt32Array, line: LineClearResult, _gained: int) -> void:
	_spawns += 1
	_spawn_lines += line.lines

## Hết ván: kiểm tra lý do thua khớp với trạng thái thật.
func _on_actions_game_over(reason: GameActions.Reason) -> void:
	var state: GameState = _actions.state
	var errors: PackedStringArray = PackedStringArray()
	if reason == GameActions.Reason.DEADLOCK:
		if not state.all_slots_full():
			errors.append("DEADLOCK nhưng còn Slot trống")
		for side in BoardSpec.SLOT_COUNT:
			if state.has_bar(side) and _actions.has_valid_shot(side):
				errors.append("DEADLOCK nhưng Slot %d vẫn bắn được (Rotation %d)" % [side, state.rotation_left])
	elif state.time_left > 0.0:
		errors.append("TIME_UP nhưng còn %.2f giây" % state.time_left)
	_report(errors)
	GameLog.info(LOG_TAG, "ván #%d kết thúc: lý do=%d điểm=%d lượt=%d" % [_runs, int(reason), state.score, state.turns_played()])

## Bấm hộ nút Revive / Play again khi popup đã hiện xong (nút hết bị khoá).
func _press_popup_buttons() -> void:
	if _paused:
		return
	_press_first("RevivePopup", "%ReviveButton")
	_press_first("GameOverPopup", "%PlayAgainButton")

func _press_first(popup_class: String, button_name: String) -> void:
	for popup in get_tree().root.find_children("*", popup_class, true, false):
		var button: Button = popup.get_node_or_null(button_name) as Button
		if button != null and button.is_visible_in_tree() and not button.disabled:
			if popup_class == "RevivePopup":
				_revives += 1
			button.pressed.emit()
			return

func _report(errors: PackedStringArray) -> void:
	for message in errors:
		if _violations.has(message):
			continue
		_violations[message] = _runs
		push_error("AutoPlay: %s" % message)
		GameLog.warn(LOG_TAG, "VI PHẠM: %s" % message)

func _apply_speed() -> void:
	Engine.time_scale = SPEEDS[_speed_index]

func _refresh_info() -> void:
	var state: GameState = _actions.state
	var mode: String = "SMART" if _bot.mode == AutoPlayBot.Mode.SMART else "CHAOS"
	var status: String = "DỪNG" if _paused else "CHẠY"
	var lines: PackedStringArray = PackedStringArray()
	lines.append("AUTOPLAY %s %s ×%s  [Space][↑↓][M][Esc]" % [status, mode, str(SPEEDS[_speed_index])])
	lines.append("Ván %d  Điểm %d  Lượt %d  Rot %d/%d  Giờ %ds  Streak %d" % [_runs, state.score, state.turns_played(), state.rotation_left, state.config.rotation_max, state.seconds_left(), state.streak])
	lines.append("Park %d  Xoay %d (cấm %d)  Bắn %d (từ chối %d)  Đường %d  Spawn %d (+%d đường)  Revive %d" % [_parks, _rotates, _denied, _fires, _rejected, _lines, _spawns, _spawn_lines, _revives])
	lines.append("Báo trước %d ô  Lỗi %d" % [state.spawn_preview.cells.size(), _violations.size()])
	var shown: int = 0
	for message in _violations:
		if shown >= MAX_VIOLATIONS_SHOWN:
			break
		lines.append("! %s" % message)
		shown += 1
	_info.text = "\n".join(lines)
