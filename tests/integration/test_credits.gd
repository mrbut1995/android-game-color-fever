extends TestCase
## Màn Credits (CR2): danh sách cuộn lên liên tục, mascot + tiêu đề phía trên, hiệu ứng mờ dần hai đầu.

const ENTRIES_PER_COPY: int = 5
const COPIES: int = 2
const TITLE_LETTERS: int = 7
const FLOATERS: int = 4

func test_credits_scene_plays_idle_and_has_two_copies_of_the_list() -> void:
	var scene: CreditsScene = instantiate_scene("res://scenes/screens/credits.tscn") as CreditsScene
	add_to_tree(scene)
	await await_frames(2)
	var controller: CreditsAnimationController = scene.get_node("%AnimationController") as CreditsAnimationController
	assert_not_null(controller)
	var roll: Control = scene.get_node("Canvas/UI/RollClip/Roll") as Control
	assert_eq(roll.get_child_count(), ENTRIES_PER_COPY * COPIES)
	assert_not_null(roll.material)
	assert_eq(scene.get_node("Canvas/UI/TitleRow").get_child_count(), TITLE_LETTERS)
	assert_eq(scene.get_node("%Floaters").get_child_count(), FLOATERS)
	scene.free()

func test_hero_uses_game_block_in_yellow() -> void:
	var scene: CreditsScene = instantiate_scene("res://scenes/screens/credits.tscn") as CreditsScene
	add_to_tree(scene)
	await await_frames(2)
	assert_eq((scene.get_node("%Hero") as BlockCell).get_code(), BlockCodes.YELLOW)
	scene.free()
