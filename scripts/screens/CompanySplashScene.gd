extends BaseScene
class_name CompanySplashScene
## Màn splash công ty (CS4 + animation CG4 "Dây chuyền"): logo ba bánh răng InvisibleGear Studio lần lượt rơi, lăn, tông vào nhau, tên công ty bị đẩy vào từng chữ, rồi sang màn splash game.
## Chạm màn hình để bỏ qua.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_intro_finished
## Subscribes in code (EventBus/Model): (none)

@onready var _anim: CompanySplashAnimationController = %AnimationController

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
	# Hai màn splash cùng nền nên chuyển thẳng, không chạy hiệu ứng ô vuông.
	SceneManager.change_scene(SceneIds.BOOT, false)
