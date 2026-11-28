extends BaseUIScene
class_name BlockGameScene
## Màn chơi Block Color: HUD + CrossArena + BarDock, vào màn bằng animation JA. Chạy ván thật: cử chỉ cảm ứng → GameActions → GameState. Game Over tạm dùng hộp thoại xác nhận.
##
## Scene contract
## Exports:  config (GameConfig), use_demo_state (ván mẫu của mockup để duyệt giao diện), seed_value (0 = ngẫu nhiên)
## Emits:    (none)
## Handlers wired in scene: _on_hud_pause_requested, _on_hud_settings_requested, _on_arena_park_flight_started, _on_arena_park_fx_finished, _on_enter_controller_animation_finished
## Subscribes in code (EventBus/Model): GameActions.game_over / park_started, PopupManager.show_revive / show_game_over

@export var config: GameConfig
## Bắt đầu bằng ván mẫu AG thay vì ván mới (chỉ để duyệt giao diện).
@export var use_demo_state: bool = false
## Seed ngẫu nhiên cố định cho debug, 0 = ngẫu nhiên.
@export var seed_value: int = 0

@onready var _hud: GameHud = %Hud
@onready var _arena: CrossArena = %Arena
@onready var _dock: BarDock = %Dock
@onready var _enter: ScreenEnterAnimationController = %AnimationController

var _state: GameState
var _actions: GameActions
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Đang chạy animation vào màn (JA): chưa nhận cử chỉ, đồng hồ chưa chạy.
var _entering: bool = false

func _on_scene_ready() -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	SaveManager.load_profile()
	_start_run()

func _start_run() -> void:
	_state = GameStateFactory.demo(config) if use_demo_state else GameStateFactory.new_run(config, _rng)
	_actions = GameActions.new(_state, _rng)
	_actions.game_over.connect(_on_actions_game_over)  # code-connect: model
	_actions.park_started.connect(_on_actions_park_started)  # code-connect: model
	_hud.bind(_state)
	_arena.bind(_state, _actions)
	_dock.bind(_state)
	_dock.prepare_rise()
	_entering = true
	_enter.play_enter()

func _process(delta: float) -> void:
	if _actions == null:
		return
	if not _entering:
		_actions.tick(delta)
	_arena.input_enabled = not _entering and not _actions.is_over and not popup_controller.has_open_popup()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.UI_CANCEL) and not popup_controller.has_open_popup():
		_open_pause()
		get_viewport().set_input_as_handled()

## Thua: popup Revive (nếu còn lượt) rồi popup Game Over. Revive chưa nối quảng cáo thật nên hồi sinh miễn phí.
func _on_actions_game_over(reason: GameActions.Reason) -> void:
	var title: String = "Time's Up!" if reason == GameActions.Reason.TIME_UP else "All Slots Blocked!"
	var previous_best: int = SaveManager.profile.best_score
	var summary: RunSummary = RunSummary.build(_state, title, previous_best)
	if _actions.can_revive():
		var revived: bool = await PopupManager.show_revive(summary)
		if revived and _actions.revive():
			return
	SaveManager.profile.submit_score(_state.score)
	SaveManager.save_profile()
	summary.title = "Game Over"
	var action: StringName = await PopupManager.show_game_over(summary)
	if action == GameOverPopup.ACTION_PLAY_AGAIN:
		_start_run()
	else:
		SceneManager.change_scene(SceneIds.MAIN_MENU)

func _on_hud_pause_requested() -> void:
	_open_pause()

## Popup Pause (mockup PB); Restart thì chạy lại ván.
func _open_pause() -> void:
	var action: StringName = await PopupManager.show_pause()
	if action == PausePopup.ACTION_RESTART:
		_start_run()

func _on_hud_settings_requested() -> void:
	PopupManager.open(PopupIds.SETTINGS)

func _on_enter_controller_animation_finished(animation_name: StringName) -> void:
	if _enter.is_enter(animation_name):
		_entering = false

## Park (IC): Dock giữ thanh cũ, các ô trống của Slot hiện ra trước; rồi khối bay vào Slot và thanh mới rơi xuống Dock.
func _on_actions_park_started(side: int, bar: PackedInt32Array) -> void:
	_dock.hold()
	_arena.play_park_fx(side, bar, _dock.cell_global_centers())

func _on_arena_park_flight_started() -> void:
	_dock.begin_flight()

func _on_arena_park_fx_finished() -> void:
	_dock.release()
