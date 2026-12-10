extends BasePopup
class_name LanguagePopup
## Popup chọn ngôn ngữ dạng bánh xe (mockup LA3): vuốt danh sách, dòng ở giữa to và hồng, hai bên nhỏ và mờ dần;
## thả tay thì tự căn dòng gần nhất vào giữa. Bấm Confirm để áp dụng; bấm ngoài / ui_cancel để đóng không đổi.
##
## Scene contract
## Exports:  close_on_click_outside (inherited)
## Emits:    closed (inherited)
## Handlers wired in scene: _on_language_row_pressed (binds: code), _on_wheel_scroll_ended, _on_wheel_gui_input, _on_confirm_button_pressed, _on_animation_controller_animation_finished
## Subscribes in code (EventBus/Model): (none)

const ROW_PREFIX: String = "Lang_"
## Độ mờ/nhỏ của dòng theo khoảng cách (tính bằng số dòng) tới tâm bánh xe.
const FALLOFF_PER_ROW: float = 0.27
const MIN_FADE: float = 0.18
const MIN_SCALE: float = 0.46
const HALF: float = 0.5
## Kéo chuột quá ngưỡng này (px) mới tính là vuốt (không phải bấm).
const DRAG_DEADZONE: float = 6.0
const COLOR_CENTER: Color = Color(0.8784, 0.2706, 0.4824, 1.0)
const COLOR_FAR: Color = Color(0.4, 0.2392, 0.4, 1.0)

var _rows: Array[Button] = []
var _selected: int = 0
var _pressing: bool = false
var _drag_distance: float = 0.0
var _shown: bool = false
var _hiding: bool = false
var _hide_done: bool = false

@onready var _scroll: ScrollContainer = %Wheel
@onready var _list: VBoxContainer = %List
@onready var _confirm_button: Button = %ConfirmButton
@onready var _anim: LanguagePopupAnimationController = %AnimationController

func _on_popup_ready() -> void:
	for row in _list.get_children():
		if row is Button:
			_rows.append(row as Button)
	_scroll.get_v_scroll_bar().value_changed.connect(_on_wheel_value_changed)  # code-connect: runtime
	_set_locked(true)
	_anim.play_show()
	await get_tree().process_frame
	_scroll_to_row(_row_index(SettingsManager.data.language))

## Tắt có animation: bỏ qua khi chưa hiện xong hoặc đang tắt; xong animation thì đóng thật.
func close() -> void:
	if _hide_done:
		super.close()
		return
	if not _shown or _hiding:
		return
	_hiding = true
	_set_locked(true)
	_anim.play_hide()

func _row_index(code: String) -> int:
	for i in _rows.size():
		if str(_rows[i].name).trim_prefix(ROW_PREFIX) == code:
			return i
	return 0

func _row_center(index: int) -> float:
	var row: Button = _rows[index]
	return row.position.y + row.size.y * HALF

func _scroll_to_row(index: int) -> void:
	_scroll.scroll_vertical = int(_row_center(index) - _scroll.size.y * HALF)
	_refresh_rows()

## Cập nhật độ to/mờ/màu từng dòng theo khoảng cách tới tâm và nhớ dòng gần tâm nhất.
func _refresh_rows() -> void:
	var view_center: float = float(_scroll.scroll_vertical) + _scroll.size.y * HALF
	var best_distance: float = INF
	for i in _rows.size():
		var row: Button = _rows[i]
		var distance: float = absf(_row_center(i) - view_center) / row.size.y
		var fade: float = clampf(1.0 - distance * FALLOFF_PER_ROW, MIN_FADE, 1.0)
		var color: Color = ThemeCatalog.current(COLOR_FAR).lerp(ThemeCatalog.current(COLOR_CENTER), clampf(1.0 - distance, 0.0, 1.0))
		color.a = fade
		row.modulate = color
		row.scale = Vector2.ONE * maxf(fade, MIN_SCALE)
		if distance < best_distance:
			best_distance = distance
			_selected = i

func _on_wheel_value_changed(_value: float) -> void:
	_refresh_rows()

func _on_wheel_scroll_ended() -> void:
	_scroll_to_row(_selected)

func _on_language_row_pressed(code: String) -> void:
	if _drag_distance > DRAG_DEADZONE:
		return
	_scroll_to_row(_row_index(code))

## Chuột: lăn bánh xe = nhảy một dòng, kéo = cuộn theo tay rồi căn dòng gần tâm. Cảm ứng do ScrollContainer tự xử lý.
func _on_wheel_gui_input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton:
		var click: InputEventMouseButton = event as InputEventMouseButton
		if click.button_index == MOUSE_BUTTON_WHEEL_UP and click.pressed:
			_step_selection(-1)
		elif click.button_index == MOUSE_BUTTON_WHEEL_DOWN and click.pressed:
			_step_selection(1)
		elif click.button_index == MOUSE_BUTTON_LEFT:
			if click.pressed:
				_pressing = true
				_drag_distance = 0.0
			elif _pressing:
				_pressing = false
				if _drag_distance > DRAG_DEADZONE:
					_scroll_to_row(_selected)
	elif event is InputEventMouseMotion and _pressing:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		_drag_distance += absf(motion.relative.y)
		if _drag_distance > DRAG_DEADZONE:
			_scroll.scroll_vertical -= int(motion.relative.y)
			get_viewport().set_input_as_handled()

func _step_selection(rows: int) -> void:
	_scroll_to_row(clampi(_selected + rows, 0, _rows.size() - 1))
	get_viewport().set_input_as_handled()

func _on_confirm_button_pressed() -> void:
	SettingsManager.data.language = str(_rows[_selected].name).trim_prefix(ROW_PREFIX)
	SettingsManager.apply()
	SettingsManager.save_settings()
	close()

func _set_locked(locked: bool) -> void:
	lock_button(_confirm_button, locked)

func _on_animation_controller_animation_finished(animation_name: StringName) -> void:
	if _anim.is_show(animation_name):
		_shown = true
		_set_locked(false)
	elif _anim.is_hide(animation_name):
		_hide_done = true
		close()
