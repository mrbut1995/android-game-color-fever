extends TestCase
## Màn khởi động (SP2 "Pha màu"): ba vòng màu, 10 chữ logo, khẩu hiệu, ba chấm; animation intro; ThemeRecolor bỏ qua nhóm vòng màu.

const DISCS: int = 3
const LETTERS: int = 10
const DOTS: int = 3

func test_boot_scene_has_discs_letters_and_intro_animation() -> void:
	var scene: BootScene = instantiate_scene("res://scenes/screens/boot.tscn") as BootScene
	add_to_tree(scene)
	await await_frames(2)
	var controller: BootAnimationController = scene.get_node("%AnimationController") as BootAnimationController
	assert_not_null(controller)
	assert_eq(scene.get_node("Canvas/UI/Cluster/Spin").get_child_count(), DISCS)
	assert_eq(scene.get_node("Canvas/UI/TitleRow").get_child_count(), LETTERS)
	assert_eq(scene.get_node("Canvas/UI/Dots").get_child_count(), DOTS)
	var player: AnimationPlayer = scene.get_node("%AnimationPlayer") as AnimationPlayer
	assert_true(player.has_animation(BootAnimationController.ANIM_INTRO))
	scene.free()

func test_splash_emblem_groups_keep_their_own_colors() -> void:
	var scene: BootScene = instantiate_scene("res://scenes/screens/boot.tscn") as BootScene
	add_to_tree(scene)
	await await_frames(2)
	assert_true(scene.get_node("Canvas/UI/Cluster") is SplashEmblem)
	assert_true(scene.get_node("Canvas/UI/Dots") is SplashEmblem)
	scene.free()
