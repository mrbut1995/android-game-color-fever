extends Node
## Signal bus toàn cục. Các hệ thống giao tiếp qua đây thay vì gọi chéo nhau.

signal actor_spawned(actor: Actor)
signal actor_died(model: ActorModel)
signal actor_attacked(attacker: Actor, target: Actor, damage: int)
signal item_spawned(item: Item)
signal item_picked_up(item_model: ItemModel, by: WorldEntity)
signal interact_requested(by: WorldEntity)
signal popup_opened(popup_id: StringName)
signal popup_closed(popup_id: StringName)
signal scene_changed(scene_id: StringName)
signal settings_changed
signal achievement_unlocked(id: StringName)
signal achievement_progress(id: StringName, steps: int)
signal game_paused(is_paused: bool)
