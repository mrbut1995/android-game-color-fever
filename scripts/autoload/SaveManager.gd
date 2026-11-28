extends Node
## Lưu/nạp PlayerProfile ra user://saves/slot_N.json.

const SAVE_DIR: String = "user://saves"

var profile: PlayerProfile = PlayerProfile.new()

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	EventBus.item_picked_up.connect(_on_item_picked_up)

func has_save(slot: int = 0) -> bool:
	return FileAccess.file_exists(_slot_path(slot))

func save_profile(slot: int = 0) -> Error:
	var file := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(profile.to_dict(), "\t"))
	return OK

func load_profile(slot: int = 0) -> Error:
	if not has_save(slot):
		return ERR_FILE_NOT_FOUND
	var file := FileAccess.open(_slot_path(slot), FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return ERR_PARSE_ERROR
	profile.from_dict(parsed)
	return OK

func delete_save(slot: int = 0) -> void:
	if has_save(slot):
		DirAccess.remove_absolute(_slot_path(slot))

func _slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]

func _on_item_picked_up(item_model: ItemModel, _by: WorldEntity) -> void:
	profile.add_item(item_model.definition_id, item_model.quantity)
