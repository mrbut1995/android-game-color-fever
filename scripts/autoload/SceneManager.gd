extends Node
## Chuyển scene cấp cao theo id (nạp bất đồng bộ).

const SCENES: Dictionary = {
	SceneIds.BOOT: "res://scenes/screens/boot.tscn",
	SceneIds.MAIN_MENU: "res://scenes/screens/main_menu.tscn",
	SceneIds.GAME: "res://scenes/screens/game.tscn",
	SceneIds.BLOCK_GAME: "res://scenes/screens/block_game.tscn",
	SceneIds.CREDITS: "res://scenes/screens/credits.tscn",
	SceneIds.RANKING: "res://scenes/screens/ranking.tscn",
	SceneIds.PLAYER: "res://scenes/screens/player.tscn",
}

var current_id: StringName = &""
var _is_changing: bool = false

func change_scene(id: StringName) -> void:
	if _is_changing or not SCENES.has(id):
		push_warning("SceneManager: không đổi được sang scene '%s'" % id)
		return
	_is_changing = true
	var path: String = SCENES[id]
	# Nạp scene mới song song với lúc hiệu ứng che màn hình.
	ResourceLoader.load_threaded_request(path)
	await SceneTransition.cover()
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	var packed := ResourceLoader.load_threaded_get(path) as PackedScene
	if packed == null:
		push_error("SceneManager: nạp scene thất bại: " + path)
		await SceneTransition.reveal()
		_is_changing = false
		return
	App.set_paused(false)
	get_tree().change_scene_to_packed(packed)
	current_id = id
	await get_tree().process_frame
	EventBus.scene_changed.emit(id)
	await SceneTransition.reveal()
	_is_changing = false
