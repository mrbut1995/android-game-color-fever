extends TestCase
## Mọi popup hiện bằng cùng kiểu "thả từ trên xuống rồi nảy" và đóng bằng bay lên: có animation show/hide, khung đầu của show nằm ngoài màn.

const POPUPS: Array[String] = [
	"res://scenes/objects/ui/popups/settings_popup.tscn",
	"res://scenes/objects/ui/popups/language_popup.tscn",
	"res://scenes/objects/ui/popups/confirm_popup.tscn",
	"res://scenes/objects/ui/popups/pause_popup.tscn",
	"res://scenes/objects/ui/popups/revive_popup.tscn",
	"res://scenes/objects/ui/popups/game_over_popup.tscn",
]
const SHOW: StringName = &"show"
const HIDE: StringName = &"hide"

func test_every_popup_has_show_and_hide_animations() -> void:
	for path in POPUPS:
		var popup: Node = instantiate_scene(path)
		var player: AnimationPlayer = popup.get_node("AnimationController/AnimationPlayer") as AnimationPlayer
		assert_not_null(player, path)
		assert_true(player.has_animation(SHOW) and player.has_animation(HIDE), "%s thiếu show/hide" % path)
		popup.free()

func test_show_animation_starts_above_the_screen() -> void:
	for path in POPUPS:
		var popup: Node = instantiate_scene(path)
		var player: AnimationPlayer = popup.get_node("AnimationController/AnimationPlayer") as AnimationPlayer
		var animation: Animation = player.get_animation(SHOW)
		var found: bool = false
		for i in animation.get_track_count():
			var track_path: String = str(animation.track_get_path(i))
			if track_path.ends_with(":position:y") or track_path == "Backdrop:position":
				var first: Variant = animation.track_get_key_value(i, 0)
				var y: float = first.y if first is Vector2 else float(first)
				if y < 0.0:
					found = true
		assert_true(found, "%s: show không bắt đầu từ trên màn hình" % path)
		popup.free()
