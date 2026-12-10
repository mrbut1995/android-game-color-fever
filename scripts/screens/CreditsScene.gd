extends BaseScene
class_name CreditsScene
## Màn Credits (mockup CR2): mascot + tiêu đề trên cùng, danh sách credits cuộn lên chậm trong khung mờ dần hai đầu.
## Sửa tên thật trực tiếp trong credits.tscn (các Label Role/Name trong RollClip/Roll; danh sách có 2 bản liên tiếp để cuộn không giật).
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: _on_back_button_pressed
## Subscribes in code (EventBus/Model): (none)

const HERO_CODE: int = BlockCodes.YELLOW
const FLOATER_CODES: Array[int] = [BlockCodes.RED, BlockCodes.BLUE, BlockCodes.GREEN, BlockCodes.ORANGE]

@onready var _hero: BlockCell = %Hero
@onready var _floaters: Control = %Floaters
@onready var _anim: CreditsAnimationController = %AnimationController

func _on_scene_ready() -> void:
	_hero.set_code(HERO_CODE)
	_hero.set_mood(BlockCell.Mood.HAPPY)
	var codes: int = FLOATER_CODES.size()
	for i in _floaters.get_child_count():
		(_floaters.get_child(i) as BlockCell).set_code(FLOATER_CODES[i % codes])
	_anim.play_idle()

func _on_back_button_pressed() -> void:
	SceneManager.change_scene(SceneIds.MAIN_MENU)
