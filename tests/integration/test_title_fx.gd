extends TestCase
## Title game (TT1): biểu tượng ba vòng màu xoay + sao lấp lánh; chữ logo dày có viền, bóng và màu riêng.

const SPARKLES: int = 4

func test_title_fx_plays_idle_and_has_discs_and_sparkles() -> void:
	var fx: TitleFx = instantiate_scene("res://scenes/objects/ui/title_fx.tscn") as TitleFx
	add_to_tree(fx)
	await await_frames(2)
	var controller: TitleFxAnimationController = fx.get_node("%AnimationController") as TitleFxAnimationController
	assert_not_null(controller)
	assert_eq(fx.get_node("Emblem/Spin").get_child_count(), 3)
	var sparkles: int = 0
	for child in fx.get_children():
		if child is TextureRect:
			sparkles += 1
	assert_eq(sparkles, SPARKLES)
	fx.free()

func test_logo_letter_shows_thick_layers_with_its_colors() -> void:
	var letter: LogoLetter = instantiate_scene("res://scenes/objects/ui/logo_letter.tscn") as LogoLetter
	letter.letter = "Z"
	letter.fill = Color.GREEN
	letter.shade = Color.BLUE
	add_to_tree(letter)
	await await_frames(1)
	assert_eq((letter.get_node("%Fill") as Label).text, "Z")
	assert_eq((letter.get_node("%Outline") as Label).text, "Z")
	assert_eq((letter.get_node("%Fill") as Label).self_modulate, Color.GREEN)
	assert_eq((letter.get_node("%Shadow") as Label).self_modulate, Color.BLUE)
	letter.free()
