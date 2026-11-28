extends Node
class_name WorldQuery
## API chỉ-đọc để hỏi về thế giới: ai ở gần, ai là địch, có bị chắn tầm nhìn không...
## Không thay đổi world. Brain/Perception/Controller dùng chung một WorldQuery.

var entities_root: Node2D

func _ready() -> void:
	add_to_group(Groups.WORLD_QUERY)

func setup(p_entities_root: Node2D) -> void:
	entities_root = p_entities_root

# ---------- liệt kê ----------

func get_actors(alive_only: bool = true) -> Array[Actor]:
	var result: Array[Actor] = []
	if entities_root == null:
		return result
	for child in entities_root.get_children():
		var actor := child as Actor
		if actor == null or actor.is_queued_for_deletion():
			continue
		if alive_only and (actor.model == null or not actor.model.is_alive()):
			continue
		result.append(actor)
	return result

func get_items() -> Array[Item]:
	var result: Array[Item] = []
	if entities_root == null:
		return result
	for child in entities_root.get_children():
		var item := child as Item
		if item != null and not item.is_queued_for_deletion():
			result.append(item)
	return result

# ---------- tìm theo bán kính ----------

## predicate: Callable(actor: Actor) -> bool (tùy chọn). Kết quả sắp xếp gần -> xa.
func find_actors_in_radius(center: Vector2, radius: float, predicate: Callable = Callable(), exclude: Actor = null) -> Array[Actor]:
	var result: Array[Actor] = []
	for actor in get_actors():
		if actor == exclude:
			continue
		if actor.global_position.distance_to(center) > radius:
			continue
		if predicate.is_valid() and not predicate.call(actor):
			continue
		result.append(actor)
	result.sort_custom(func(a: Actor, b: Actor) -> bool:
		return a.global_position.distance_squared_to(center) < b.global_position.distance_squared_to(center)
	)
	return result

func find_nearest_actor(center: Vector2, radius: float, predicate: Callable = Callable(), exclude: Actor = null) -> Actor:
	var found: Array[Actor] = find_actors_in_radius(center, radius, predicate, exclude)
	if found.is_empty():
		return null
	return found[0]

func find_items_in_radius(center: Vector2, radius: float) -> Array[Item]:
	var result: Array[Item] = []
	for item in get_items():
		if item.global_position.distance_to(center) <= radius:
			result.append(item)
	result.sort_custom(func(a: Item, b: Item) -> bool:
		return a.global_position.distance_squared_to(center) < b.global_position.distance_squared_to(center)
	)
	return result

# ---------- theo quan hệ phe ----------

func get_hostiles(of: Actor, radius: float) -> Array[Actor]:
	var result: Array[Actor] = []
	if of.model == null:
		return result
	var faction: Enums.Faction = of.model.faction
	var is_hostile := func(other: Actor) -> bool:
		return FactionRules.is_hostile(faction, other.model.faction)
	return find_actors_in_radius(of.global_position, radius, is_hostile, of)

func get_allies(of: Actor, radius: float) -> Array[Actor]:
	var result: Array[Actor] = []
	if of.model == null:
		return result
	var faction: Enums.Faction = of.model.faction
	var is_ally := func(other: Actor) -> bool:
		return FactionRules.is_ally(faction, other.model.faction)
	return find_actors_in_radius(of.global_position, radius, is_ally, of)

func find_nearest_hostile(of: Actor, radius: float) -> Actor:
	var found: Array[Actor] = get_hostiles(of, radius)
	if found.is_empty():
		return null
	return found[0]

# ---------- tương tác ----------

func find_nearest_interactable(from: WorldEntity, radius: float) -> Interactable:
	var best: Interactable = null
	var best_dist: float = radius
	for node in get_tree().get_nodes_in_group(Groups.INTERACTABLE):
		var candidate := node as Interactable
		if candidate == null or not candidate.enabled:
			continue
		var entity: WorldEntity = candidate.get_entity()
		if entity == null or entity == from or entity.is_queued_for_deletion():
			continue
		var dist: float = from.global_position.distance_to(entity.global_position)
		if dist <= best_dist:
			best = candidate
			best_dist = dist
	return best

# ---------- hình học / vật lý ----------

## true = không có vật cản (physics layer "world") giữa hai điểm.
## Chỉ gọi trong _physics_process.
func has_line_of_sight(from: Vector2, to: Vector2, exclude: Array[RID] = []) -> bool:
	if entities_root == null:
		return true
	var space: PhysicsDirectSpaceState2D = entities_root.get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(from, to, PhysicsLayers.WORLD)
	query.exclude = exclude
	return space.intersect_ray(query).is_empty()
