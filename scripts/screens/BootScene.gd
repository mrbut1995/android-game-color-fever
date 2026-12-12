extends BaseScene
class_name BootScene
## Màn khởi động (splash SP2 "Pha màu"): ba vòng màu chập lại, logo bật ra, rồi chuyển sang menu chính.
## Chạm màn hình để bỏ qua.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_intro_finished
## Subscribes in code (EventBus/Model): (none)

@onready var _anim: BootAnimationController = %AnimationController

var _leaving: bool = false

func _on_scene_ready() -> void:
	_anim.play_intro()

func _on_intro_finished(_animation_name: StringName) -> void:
	_leave()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.is_pressed():
			_leave()

func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	SceneManager.change_scene(SceneIds.MAIN_MENU)
