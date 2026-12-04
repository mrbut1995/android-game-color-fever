extends RefCounted
class_name HintDirector
## Điều phối hint tay: đếm thời gian người chơi đứng yên, tới ngưỡng thì chọn hint (HintRules) và phát tín hiệu cho View.
## Không biết gì về node. Màn chơi gọi `tick` mỗi frame, `note_input` khi chạm màn, `note_learned` khi người chơi làm đúng thao tác.
## Hướng dẫn tính lại mỗi lượt (đến hết `hint_max_turns` lượt đầu), không lưu giữa các ván.

signal hint_shown(kind: int, side: int)
signal hint_hidden
signal learned(key: String)

var _config: GameConfig
var _state: GameState
var _idle: float = 0.0
var _current: HintPick = HintPick.new()
## Thao tác người chơi đã làm trong lượt hiện tại (xoá khi sang lượt mới).
var _learned: Array[String] = []
var _turn: int = 0
## Đã phải hiện hint ít nhất một lần trong ván này: người chơi mới, các hint sau hiện sớm và đồng hồ chạy chậm.
var _beginner: bool = false

func _init(p_config: GameConfig) -> void:
	_config = p_config

func bind(state: GameState) -> void:
	_state = state
	_turn = state.fire_turn
	_learned.clear()
	_beginner = false
	_reset()

## `active`: màn đang nhận thao tác (không đang vào màn, popup, game over). Không active thì đếm lại từ đầu.
func tick(delta: float, active: bool) -> void:
	if _state == null:
		return
	if _state.fire_turn != _turn:
		_turn = _state.fire_turn
		_learned.clear()
		_reset()
	if not active:
		_reset()
		return
	if is_showing():
		return
	_idle += delta
	if _idle < idle_threshold():
		return
	_idle = 0.0
	var result: Array = HintRules.pick_with_reason(_state, _learned)
	var pick: HintPick = result[0] as HintPick
	GameLog.info("hint", "lượt %d: %s (kind=%d side=%d) đã làm=%s" % [_turn, str(result[1]), int(pick.kind), pick.side, str(_learned)])
	if pick.kind == HintPick.Kind.NONE:
		return
	_current = pick
	_beginner = true
	hint_shown.emit(int(pick.kind), pick.side)

## Giây đứng yên cần có trước khi hiện hint: hint đầu tiên chờ lâu hơn, các hint sau hiện sớm.
func idle_threshold() -> float:
	var fraction: float = _config.hint_followup_fraction if _beginner else _config.hint_idle_fraction
	return fraction * _state.time_total

## Người chơi chạm màn: tắt hint và đếm lại.
func note_input() -> void:
	_reset()

## Người chơi đã làm thao tác `key`: không nhắc lại trong ván này.
func note_learned(key: String) -> void:
	if not _learned.has(key):
		_learned.append(key)
		learned.emit(key)
	_reset()

func is_showing() -> bool:
	return _current.kind != HintPick.Kind.NONE

func current() -> HintPick:
	return _current

func has_learned(key: String) -> bool:
	return _learned.has(key)

## Hệ số tốc độ đồng hồ lượt: chậm khi hint đang hiện, và chậm nhẹ suốt các lượt hướng dẫn của người chơi mới.
func time_scale() -> float:
	if is_showing():
		return _config.hint_time_scale
	if _beginner and _state != null and _state.turns_played() < _config.hint_max_turns:
		return _config.hint_beginner_time_scale
	return 1.0

func _reset() -> void:
	_idle = 0.0
	if is_showing():
		_current = HintPick.new()
		hint_hidden.emit()
