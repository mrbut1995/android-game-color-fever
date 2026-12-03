extends Control
class_name GameHud
## View: HUD màn chơi (mockup AG): điểm dạng ô chữ số, thanh đếm ngược 10 đoạn, sticker combo, chip lượt bắn, nút Pause/Settings.
##
## Scene contract
## Exports:  digit_scene (ScoreDigit), score_min_rate, score_catchup, urgent_segments, item_profile, enter_* + enter_progress (AnimationPlayer điều khiển)
## Emits:    pause_requested, settings_requested
## Handlers wired in scene: _on_pause_button_pressed, _on_settings_button_pressed
## Subscribes in code (EventBus/Model): GameState.hud_changed, GameState.time_changed

signal pause_requested
signal settings_requested

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5

@export var digit_scene: PackedScene
@export_group("Enter (mockup JA: các mảng HUD rơi từ trên xuống, nảy nhẹ)")
@export var item_profile: EnterProfile
## Điểm xuất phát so với chỗ đứng (dp).
@export var item_origin: Vector2 = Vector2(0.0, -60.0)
## Thời gian theo "đơn vị" (1 đơn vị = 1% vòng lặp mockup): mảng đầu bắt đầu, độ lệch giữa các mảng, thời lượng mỗi mảng.
@export var item_start_units: float = 0.0
@export var item_gap_units: float = 0.8
@export var item_duration_units: float = 7.5
## 0 = HUD chưa hiện, 1 = đã ổn định; do AnimationPlayer điều khiển.
@export var enter_progress: float = 1.0:
	set(value):
		enter_progress = value
		_apply_enter()

@onready var _pause_button: Control = %PauseButton
@onready var _settings_button: Control = %SettingsButton
@onready var _chip: Control = %LevelChip
@onready var _digits_box: HBoxContainer = %Digits
@onready var _segments_box: HBoxContainer = %Segments
@onready var _turn_label: Label = %TurnLabel
@onready var _combo: ComboBadge = %ComboBurst

## Điểm đếm tăng dần: tốc độ tối thiểu (điểm/giây) và phần chênh còn lại được đuổi kịp mỗi giây.
@export var score_min_rate: float = 160.0
@export var score_catchup: float = 14.0
## Còn từng này đoạn trở xuống thì thanh đếm ngược chuyển màu cảnh báo.
@export var urgent_segments: int = 3

var _state: GameState
var _shown_score: float = 0.0
var _shown_int: int = -1
## Hệ số nhân của lần cập nhật trước (0 = chưa có), để biết combo vừa tăng.
var _last_multiplier: float = 0.0
var _digits: Array[ScoreDigit] = []
var _segments: Array[TimeSegment] = []
## Các mảng HUD rơi vào theo thứ tự này, cùng vị trí gốc của chúng.
var _items: Array[Control] = []
var _item_homes: PackedVector2Array = PackedVector2Array()

func _ready() -> void:
	for child in _segments_box.get_children():
		_segments.append(child as TimeSegment)
	_items = [_pause_button, _settings_button, _digits_box, _segments_box, _chip]
	for item in _items:
		_item_homes.append(item.position)

func bind(state: GameState) -> void:
	_state = state
	_state.hud_changed.connect(_refresh_stats)  # code-connect: model
	_state.time_changed.connect(_on_state_time_changed)  # code-connect: model
	_refresh_stats()
	_on_state_time_changed(_state.time_ratio())

func _process(delta: float) -> void:
	if _state == null or _shown_score >= float(_state.score):
		return
	var gap: float = float(_state.score) - _shown_score
	_shown_score = minf(float(_state.score), _shown_score + maxf(score_min_rate, gap * score_catchup) * delta)
	_show_score(int(_shown_score))

func _refresh_stats() -> void:
	if float(_state.score) < _shown_score or _shown_int < 0:
		_shown_score = float(_state.score)
		_show_score(_state.score)
	_turn_label.text = str(_state.fire_turn)
	var multiplier: float = _state.multiplier()
	var combo_text: String = "×%.1f" % multiplier
	if multiplier > _last_multiplier and _last_multiplier > 0.0:
		_combo.pop(combo_text)
	elif multiplier < _last_multiplier:
		_combo.reset(combo_text)
	else:
		_combo.show_value(combo_text)
	_last_multiplier = multiplier

func _show_score(value: int) -> void:
	if value == _shown_int:
		return
	_shown_int = value
	var text: String = str(value)
	_resize_digits(text.length())
	for i in text.length():
		_digits[i].set_digit(text.unicode_at(i) - "0".unicode_at(0))

func _resize_digits(count: int) -> void:
	while _digits.size() < count:
		var digit: ScoreDigit = digit_scene.instantiate() as ScoreDigit
		_digits_box.add_child(digit)
		_digits.append(digit)
	while _digits.size() > count:
		var extra: ScoreDigit = _digits.pop_back() as ScoreDigit
		extra.queue_free()

func _on_state_time_changed(ratio: float) -> void:
	var filled: int = ceili(ratio * float(_segments.size()))
	var urgent: bool = filled > 0 and filled <= urgent_segments
	for i in _segments.size():
		_segments[i].set_filled(i < filled, urgent, urgent and i == filled - 1)

func _on_pause_button_pressed() -> void:
	pause_requested.emit()

func _on_settings_button_pressed() -> void:
	settings_requested.emit()

func _enter_span_units() -> float:
	return item_start_units + float(_items.size() - 1) * item_gap_units + item_duration_units

func _apply_enter() -> void:
	if not is_node_ready() or _items.is_empty() or item_profile == null:
		return
	var units: float = enter_progress * _enter_span_units()
	for i in _items.size():
		var progress: float = clampf((units - item_start_units - float(i) * item_gap_units) / item_duration_units, 0.0, 1.0)
		var item: Control = _items[i]
		item.pivot_offset = item.size * HALF
		item.position = _item_homes[i] + item_origin * item_profile.offset_at(progress)
		item.scale = item_profile.scale_at(progress)
		item.modulate.a = item_profile.alpha_at(progress)
