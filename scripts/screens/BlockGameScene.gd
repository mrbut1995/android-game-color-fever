extends BaseUIScene
class_name BlockGameScene
## Màn chơi Block Color: HUD + CrossArena + BarDock, vào màn bằng animation JA. Chạy ván thật: cử chỉ cảm ứng → GameActions → GameState. Game Over tạm dùng hộp thoại xác nhận.
##
## Scene contract
## Exports:  config (GameConfig), use_demo_state (ván mẫu của mockup để duyệt giao diện), seed_value (0 = ngẫu nhiên), stamp_scene (ScoreStamp), celebration_scene (ClearCelebration)
## Emits:    (none)
## Handlers wired in scene: _on_hud_pause_requested, _on_arena_park_flight_started, _on_arena_park_fx_finished, _on_arena_fire_fx_finished, _on_enter_controller_animation_finished, _on_start_countdown_finished
## Subscribes in code (EventBus/Model): GameActions.game_over / park_started / fired / rotated, HintDirector.hint_shown / hint_hidden / learned, ScoreStamp.shaken / arrived, PopupManager.show_revive / show_game_over

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5
## Pháo giấy nổ cao hơn tâm board bao nhiêu phần chiều cao.
const CELEBRATION_LIFT: float = 0.3

@export var config: GameConfig
## Bắt đầu bằng ván mẫu AG thay vì ván mới (chỉ để duyệt giao diện).
@export var use_demo_state: bool = false
## Seed ngẫu nhiên cố định cho debug, 0 = ngẫu nhiên.
@export var seed_value: int = 0
## Điểm "+N" đóng dấu sau mỗi cú bắn ăn điểm (FX-2 C).
@export var stamp_scene: PackedScene
## Ăn mừng khi dọn hàng (FX-4 A).
@export var celebration_scene: PackedScene

@onready var _hud: GameHud = %Hud
@onready var _arena: CrossArena = %Arena
@onready var _dock: BarDock = %Dock
@onready var _enter: ScreenEnterAnimationController = %AnimationController
@onready var _fx_layer: Control = %FxLayer
@onready var _hand_hint: HandHint = %HandHint
@onready var _countdown: StartCountdown = %StartCountdown

var _state: GameState
var _actions: GameActions
var _hints: HintDirector
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Đang chạy animation vào màn (JA) và đếm ngược 3-2-1-GO (CE): chưa nhận cử chỉ, đồng hồ chưa chạy.
var _entering: bool = false
## Điểm và hàng dọn của cú bắn vừa rồi, chờ animation bắn xong mới hiện hiệu ứng.
var _pending_gained: int = 0
var _pending_cleared: bool = false
var _arena_home: Vector2 = Vector2.ZERO

func _on_scene_ready() -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	_arena_home = _arena.position
	SaveManager.load_profile()
	_start_run()

func _start_run() -> void:
	GameLog.info("game", "bắt đầu ván")
	_state = GameStateFactory.demo(config) if use_demo_state else GameStateFactory.new_run(config, _rng)
	_actions = GameActions.new(_state, _rng)
	_actions.game_over.connect(_on_actions_game_over)  # code-connect: model
	_actions.park_started.connect(_on_actions_park_started)  # code-connect: model
	_actions.fired.connect(_on_actions_fired)  # code-connect: model
	_actions.board_cleared.connect(_on_actions_board_cleared)  # code-connect: model
	_actions.rotated.connect(_on_actions_rotated)  # code-connect: model
	_hints = HintDirector.new(config)
	_hints.bind(_state)
	_hints.hint_shown.connect(_on_hints_hint_shown)  # code-connect: model
	_hints.hint_hidden.connect(_on_hints_hint_hidden)  # code-connect: model
	_hints.learned.connect(_on_hints_learned)  # code-connect: model
	_countdown.cancel()
	_hand_hint.hide_hint()
	_pending_gained = 0
	_pending_cleared = false
	_hud.bind(_state)
	_arena.bind(_state, _actions)
	_dock.bind(_state)
	_dock.prepare_rise()
	_entering = true
	_enter.play_enter()

func _process(delta: float) -> void:
	if _actions == null:
		return
	_arena.input_enabled = not _entering and not _actions.is_over and not popup_controller.has_open_popup()
	_hints.tick(delta, _arena.input_enabled and _actions.countdown_left() <= 0.0 and SettingsManager.data.hints_enabled)
	if not _entering:
		_actions.tick(delta * _hints.time_scale())

## Mọi lần chạm màn: hint tay tắt và đếm lại thời gian đứng yên.
func _input(event: InputEvent) -> void:
	if _hints == null:
		return
	var is_touch: bool = event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouseButton
	var is_mouse_drag: bool = event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask != 0
	if is_touch or is_mouse_drag:
		_hints.note_input()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.UI_CANCEL) and not popup_controller.has_open_popup() and not _countdown.is_playing():
		_open_pause()
		get_viewport().set_input_as_handled()

## Thua: popup Revive (nếu còn lượt) rồi popup Game Over. Revive chưa nối quảng cáo thật nên hồi sinh miễn phí.
func _on_actions_game_over(reason: GameActions.Reason) -> void:
	GameLog.info("game", "game over reason=%d" % int(reason))
	_hud.release_all()
	var title: String = "Time's Up!" if reason == GameActions.Reason.TIME_UP else "All Slots Blocked!"
	var previous_best: int = SaveManager.profile.best_score
	var summary: RunSummary = RunSummary.build(_state, title, previous_best)
	if _actions.can_revive():
		var revived: bool = await PopupManager.show_revive(summary)
		if revived and _actions.revive():
			if reason == GameActions.Reason.TIME_UP:
				_hud.play_revive_refill()
			return
	PlayerStats.record_run(SaveManager.profile, _state.score, _state.best_multiplier(), PlayerStats.now_unix())
	_actions.stats.score = _state.score
	_actions.stats.apply_to(SaveManager.profile)
	AchievementManager.unlock_for_run(SaveManager.profile, _actions.stats, PlayerStats.now_unix())
	GameServices.submit_score(_state.score)
	SaveManager.save_profile()
	summary.title = "Game Over"
	var action: StringName = await PopupManager.show_game_over(summary)
	if action == GameOverPopup.ACTION_PLAY_AGAIN:
		await _retry()
	else:
		SceneManager.change_scene(SceneIds.MAIN_MENU)

## Retry (Play again / Restart): có thể hiện quảng cáo xen kẽ theo AdPolicy rồi mới chạy lại ván.
func _retry() -> void:
	await AdManager.maybe_show_on_retry()
	_start_run()

func _on_hud_pause_requested() -> void:
	_open_pause()

## Popup Pause (mockup PB); Restart thì chạy lại ván, Home thì về màn hình chính.
func _open_pause() -> void:
	GameLog.info("game", "mở Pause")
	var action: StringName = await PopupManager.show_pause()
	if action == PausePopup.ACTION_RESTART:
		await _retry()
	elif action == PausePopup.ACTION_HOME:
		SceneManager.change_scene(SceneIds.MAIN_MENU)

func _on_enter_controller_animation_finished(animation_name: StringName) -> void:
	if _enter.is_enter(animation_name):
		_countdown.play()

## Đếm ngược xong (GO!): bắt đầu cho chơi và chạy đồng hồ.
func _on_start_countdown_finished() -> void:
	_entering = false

## Park (IC): Dock giữ thanh cũ, các ô trống của Slot hiện ra trước; rồi khối bay vào Slot và thanh mới rơi xuống Dock.
func _on_actions_park_started(side: int, bar: PackedInt32Array) -> void:
	GameLog.info("game", "park_started side=%d" % side)
	_hints.note_learned(HintPick.KEY_PARK)
	_dock.hold()
	_arena.play_park_fx(side, bar, _dock.cell_global_centers())

func _on_arena_park_flight_started() -> void:
	_dock.begin_flight()

func _on_arena_park_fx_finished() -> void:
	_dock.release()

func _on_actions_fired(_side: int, _result: FireResult, line: LineClearResult, gained: int) -> void:
	GameLog.info("game", "fired side=%d gained=%d lines=%d" % [_side, gained, line.lines])
	_pending_gained = gained
	_pending_cleared = _pending_cleared or line.lines > 0
	if gained > 0 and stamp_scene != null:
		_hud.hold(gained)  # HUD chờ chip "+N" bay tới mới cộng
	_hints.note_learned(HintPick.KEY_FIRE)

func _on_actions_board_cleared(_cells: PackedInt32Array, _codes: PackedInt32Array) -> void:
	GameLog.info("game", "board cleared")
	_pending_cleared = true  # tái dùng pháo hoa ClearCelebration

func _on_actions_rotated(_side: int, _steps: int) -> void:
	_hints.note_learned(HintPick.KEY_ROTATE)

## Hint tay: đặt đúng Slot cần chỉ (toạ độ toàn cục → toạ độ của FxLayer).
func _on_hints_hint_shown(kind: int, side: int) -> void:
	GameLog.info("hint", "hiện hint kind=%d side=%d" % [kind, side])
	var rect: Rect2 = _arena.slot_global_rect(side)
	var centre: Vector2 = _fx_layer.get_global_transform().affine_inverse() * (rect.position + rect.size * HALF)
	_hand_hint.show_hint(kind, side, centre, rect.size)

func _on_hints_hint_hidden() -> void:
	_hand_hint.hide_hint()

func _on_hints_learned(key: String) -> void:
	GameLog.info("hint", "đã làm thao tác %s" % key)

## Khối đã va chạm xong: điểm đóng dấu giữa board, dọn hàng thì thêm pháo giấy.
func _on_arena_fire_fx_finished() -> void:
	var centre: Vector2 = _fx_layer.get_global_transform().affine_inverse() * (_arena.global_position + _arena.size * HALF)
	if _pending_cleared and celebration_scene != null:
		var celebration: ClearCelebration = celebration_scene.instantiate() as ClearCelebration
		_fx_layer.add_child(celebration)
		celebration.position = centre + Vector2(0.0, -_arena.size.y * CELEBRATION_LIFT)
		celebration.play()
	if _pending_gained > 0 and stamp_scene != null:
		var stamp: ScoreStamp = stamp_scene.instantiate() as ScoreStamp
		_fx_layer.add_child(stamp)
		stamp.position = centre
		stamp.shaken.connect(_on_stamp_shaken)  # code-connect: runtime
		stamp.arrived.connect(_on_stamp_arrived.bind(_pending_gained))  # code-connect: runtime
		var anchor: Vector2 = _fx_layer.get_global_transform().affine_inverse() * _hud.score_anchor_global()
		stamp.show_score(_pending_gained, anchor - centre)
	_pending_gained = 0
	_pending_cleared = false

func _on_stamp_arrived(gained: int) -> void:
	_hud.release(gained)

func _on_stamp_shaken(offset: Vector2) -> void:
	_arena.position = _arena_home + offset
