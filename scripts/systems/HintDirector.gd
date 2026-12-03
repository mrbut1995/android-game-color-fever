extends RefCounted
class_name HintDirector
## Điều phối hint tay: đếm thời gian người chơi đứng yên, tới ngưỡng thì chọn hint (HintRules) và phát tín hiệu cho View.
## Không biết gì về node. Màn chơi gọi `tick` mỗi frame, `note_input` khi chạm màn, `note_learned` khi người chơi làm đúng thao tác.

signal hint_shown(kind: int, side: int)
signal hint_hidden
signal learned(key: String)

var _config: GameConfig
var _profile: PlayerProfile
var _state: GameState
var _idle: float = 0.0
var _current: HintPick = HintPick.new()

func _init(p_config: GameConfig, p_profile: PlayerProfile) -> void:
	_config = p_config
	_profile = p_profile

func bind(state: GameState) -> void:
	_state = state
	_reset()

## `active`: màn đang nhận thao tác (không đang vào màn, popup, game over). Không active thì đếm lại từ đầu.
func tick(delta: float, active: bool) -> void:
	if _state == null:
		return
	if not active:
		_reset()
		return
	if is_showing():
		return
	_idle += delta
	if _idle < idle_threshold():
		return
	_idle = 0.0
	var pick: HintPick = HintRules.pick(_state, _profile)
	if pick.kind == HintPick.Kind.NONE:
		return
	_current = pick
	hint_shown.emit(int(pick.kind), pick.side)

## Giây đứng yên cần có trước khi hiện hint: một phần thời gian của lượt hiện tại.
func idle_threshold() -> float:
	return _config.hint_idle_fraction * _state.time_total

## Người chơi chạm màn: tắt hint và đếm lại.
func note_input() -> void:
	_reset()

## Người chơi đã làm thao tác `key`: ghi nhớ để không nhắc lại.
func note_learned(key: String) -> void:
	if _profile.mark_learned(key):
		learned.emit(key)
	_reset()

func is_showing() -> bool:
	return _current.kind != HintPick.Kind.NONE

func current() -> HintPick:
	return _current

## Hệ số tốc độ đồng hồ lượt: chậm lại khi hint đang hiện.
func time_scale() -> float:
	return _config.hint_time_scale if is_showing() else 1.0

func _reset() -> void:
	_idle = 0.0
	if is_showing():
		_current = HintPick.new()
		hint_hidden.emit()
