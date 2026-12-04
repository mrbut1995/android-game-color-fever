extends Node
class_name BaseAnimationController
## View-side helper (instruction R4): the ONLY script that touches the scene's AnimationPlayer.
## Subclasses expose semantic methods (play_hit, play_death...) and list the animations they need.
## Needs a node named AnimationPlayer (unique name) whose `root_node` points at the animated node.
##
## Scene contract
## Exports:  speed_scale
## Emits:    animation_finished
## Handlers wired in scene: _on_animation_player_animation_finished
## Subscribes in code (EventBus/Model): (none)

signal animation_finished(animation_name: StringName)

const ANIM_RESET: StringName = &"RESET"

## Playback speed multiplier for every animation of this scene.
@export_range(0.1, 4.0, 0.05) var speed_scale: float = 1.0

@onready var _player: AnimationPlayer = %AnimationPlayer

func _ready() -> void:
	assert(_player != null, "%s: node 'AnimationPlayer' (unique name) is missing" % name)
	_player.speed_scale = speed_scale
	for animation_name in _required_animations():
		assert(_player.has_animation(animation_name), "%s: animation '%s' is missing" % [name, animation_name])

## Subclasses return the animation names they need (RESET is always required).
func _required_animations() -> Array[StringName]:
	return [ANIM_RESET]

func _play(animation_name: StringName) -> void:
	if _player.has_animation(animation_name):
		_player.play(animation_name)

## Back to the neutral pose.
func reset_pose() -> void:
	_play(ANIM_RESET)

func _on_animation_player_animation_finished(animation_name: StringName) -> void:
	animation_finished.emit(animation_name)

## Debug/log: tên animation đang chạy và vị trí hiện tại (rỗng nếu không chạy).
func debug_state() -> String:
	# current_animation_position báo lỗi khi chưa có animation nào, nên chỉ đọc khi có tên.
	if _player.current_animation.is_empty():
		return "(không có animation)"
	return "%s@%.2f%s" % [_player.current_animation, _player.current_animation_position, "" if _player.is_playing() else "(dừng)"]
