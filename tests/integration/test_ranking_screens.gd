extends TestCase
## Màn Ranking (RA), màn Player (PB) và nút BEST ở màn chính.

const ENTER_ADVANCE: float = 1.0
var _saved: Dictionary = {}

func before_each() -> void:
	_saved = SaveManager.profile.to_dict()

func after_each() -> void:
	SaveManager.profile.from_dict(_saved)

func _spawn(path: String) -> Node:
	var node: Node = instantiate_scene(path)
	add_to_tree(node)
	await await_frames(2)
	return node

func test_ranking_fills_podium_and_list() -> void:
	var scene: RankingScene = await _spawn("res://scenes/screens/ranking.tscn") as RankingScene
	var first: PodiumColumn = scene.get_node("%PodiumFirst") as PodiumColumn
	assert_eq((first.get_node("%RankLabel") as Label).text, "1")
	assert_ne((first.get_node("%NameLabel") as Label).text, "")
	var rows: Control = scene.get_node("%ListBox") as Control
	assert_eq(rows.get_child_count(), RankingBoard.TOP_COUNT - 3)
	assert_eq(((rows.get_child(0) as RankRow).get_node("%RankLabel") as Label).text, "4")
	scene.free()

func test_ranking_shows_no_rank_before_first_game() -> void:
	SaveManager.profile.from_dict(PlayerProfile.new().to_dict())
	var scene: RankingScene = await _spawn("res://scenes/screens/ranking.tscn") as RankingScene
	assert_eq((scene.get_node("%YouRank") as Label).text, "#--")
	scene.free()

func test_ranking_tab_switch_changes_scores() -> void:
	var scene: RankingScene = await _spawn("res://scenes/screens/ranking.tscn") as RankingScene
	var score: Label = (scene.get_node("%PodiumFirst") as PodiumColumn).get_node("%ScoreLabel") as Label
	var day_text: String = score.text
	scene._on_tab_pressed(PlayerStats.Period.MONTH)
	assert_ne(score.text, day_text)
	scene.free()

func test_ranking_you_card_shows_rank_after_a_game() -> void:
	SaveManager.profile.from_dict(PlayerProfile.new().to_dict())
	PlayerStats.record_run(SaveManager.profile, 2500, 2.0, PlayerStats.now_unix())
	var scene: RankingScene = await _spawn("res://scenes/screens/ranking.tscn") as RankingScene
	assert_true((scene.get_node("%YouRank") as Label).text.begins_with("#"))
	assert_ne((scene.get_node("%YouRank") as Label).text, "#--")
	scene.free()

func test_ranking_animations_exist_and_idle_loops() -> void:
	var scene: RankingScene = await _spawn("res://scenes/screens/ranking.tscn") as RankingScene
	var anim: RankingAnimationController = scene.get_node("%AnimationController") as RankingAnimationController
	var player: AnimationPlayer = scene.get_node("%AnimationPlayer") as AnimationPlayer
	assert_true(player.has_animation(RankingAnimationController.ANIM_ENTER))
	assert_eq(player.get_animation(RankingAnimationController.ANIM_IDLE).loop_mode, Animation.LOOP_LINEAR)
	anim.play_enter()
	player.advance(ENTER_ADVANCE)
	await await_frames(1)
	assert_true(player.is_playing())
	scene.free()

func test_player_screen_shows_profile_and_stats() -> void:
	SaveManager.profile.from_dict(PlayerProfile.new().to_dict())
	SaveManager.profile.player_name = "Mochi"
	PlayerStats.record_run(SaveManager.profile, 3120, 7.0, PlayerStats.now_unix())
	var scene: PlayerScene = await _spawn("res://scenes/screens/player.tscn") as PlayerScene
	assert_eq((scene.get_node("%NameLabel") as Label).text, "Mochi")
	assert_eq((scene.get_node("%LevelLabel") as Label).text, "Lv 1")
	assert_eq((scene.get_node("%ChartBest") as Label).text, "Best 3,120")
	assert_eq(((scene.get_node("%GamesRow") as StatRow).get_node("%ValueLabel") as Label).text, "1")
	assert_eq(((scene.get_node("%ComboRow") as StatRow).get_node("%ValueLabel") as Label).text, "×7")
	var bars: Control = scene.get_node("%BarsRow") as Control
	assert_eq(bars.get_child_count(), PlayerScene.CHART_DAYS)
	var today: ChartBar = bars.get_child(PlayerScene.CHART_DAYS - 1) as ChartBar
	assert_true((today.get_node("%BestBar") as Panel).visible)
	assert_false((bars.get_child(0).get_node("%BestBar") as Panel).visible)
	scene.free()

func test_player_name_edit_saves_trimmed_name() -> void:
	var scene: PlayerScene = await _spawn("res://scenes/screens/player.tscn") as PlayerScene
	var edit: LineEdit = scene.get_node("%NameEdit") as LineEdit
	assert_false(edit.visible)
	scene._on_edit_button_pressed()
	assert_true(edit.visible)
	edit.text = "  Kiwi  "
	scene._on_edit_button_pressed()
	assert_eq(SaveManager.profile.player_name, "Kiwi")
	assert_false(edit.visible)
	assert_eq((scene.get_node("%NameLabel") as Label).text, "Kiwi")
	scene._on_edit_button_pressed()
	scene._on_name_edit_text_submitted("   ")
	assert_eq(SaveManager.profile.player_name, "Kiwi")
	scene.free()

func test_main_menu_has_best_button_wired() -> void:
	var menu: MainMenuScene = await _spawn("res://scenes/screens/main_menu.tscn") as MainMenuScene
	var button: Button = menu.get_node("Canvas/UI/BestButton") as Button
	assert_true(button.pressed.is_connected(menu._on_best_button_pressed))
	menu.free()

func test_scene_ids_are_registered() -> void:
	assert_true(SceneManager.SCENES.has(SceneIds.RANKING))
	assert_true(SceneManager.SCENES.has(SceneIds.PLAYER))
