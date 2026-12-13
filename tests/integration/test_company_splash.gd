extends TestCase
## Splash công ty (CS4): logo ba bánh răng Invisible Gear, 13 chữ INVISIBLE GEAR + dòng STUDIO, animation intro; là scene khởi động đầu tiên.

const GEARS: int = 3
const LETTERS: int = 13

func test_company_splash_has_gears_letters_and_intro_animation() -> void:
	var scene: CompanySplashScene = instantiate_scene("res://scenes/screens/company_splash.tscn") as CompanySplashScene
	add_to_tree(scene)
	await await_frames(2)
	var controller: CompanySplashAnimationController = scene.get_node("%AnimationController") as CompanySplashAnimationController
	assert_not_null(controller)
	assert_true(scene.get_node("Canvas/UI/Content/Logo") is SplashEmblem)
	assert_eq(scene.get_node("Canvas/UI/Content/Logo").get_child_count(), GEARS)
	assert_eq(scene.get_node("Canvas/UI/Content/TitleRow").get_child_count(), LETTERS)
	assert_eq((scene.get_node("Canvas/UI/Content/Studio") as Label).text, "S T U D I O")
	var player: AnimationPlayer = scene.get_node("%AnimationPlayer") as AnimationPlayer
	assert_true(player.has_animation(CompanySplashAnimationController.ANIM_INTRO))
	scene.free()

func test_company_splash_is_registered_as_first_scene() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://scenes/screens/company_splash.tscn")
	assert_true(SceneManager.SCENES.has(SceneIds.COMPANY_SPLASH))
