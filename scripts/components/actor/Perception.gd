extends Component
class_name Perception
## Cảm nhận của actor: định kỳ quét thế giới (qua WorldQuery) và tạo WorldSnapshot.
## Brain đọc perception.snapshot thay vì tự đi tìm trong cây node.
##
## Scene contract
## Exports:  scan_interval, memory_duration, require_line_of_sight
## Emits:    snapshot_updated, hostile_spotted, hostile_lost
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

signal snapshot_updated(snapshot: WorldSnapshot)
signal hostile_spotted(actor: Actor)
signal hostile_lost(actor: Actor)

const MSEC_PER_SECOND: float = 1000.0

@export var scan_interval: float = 0.2
## Thời gian nhớ vị trí kẻ địch sau khi mất dấu.
@export var memory_duration: float = 3.0
@export var require_line_of_sight: bool = true

var snapshot: WorldSnapshot = WorldSnapshot.new()

var _actor: Actor
var _timer: float = 0.0
var _visible_hostiles: Dictionary = {}
var _memory_position: Vector2 = Vector2.ZERO
var _memory_time: float = -INF

func _physics_process(delta: float) -> void:
	if not enabled:
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = scan_interval
		scan()

## Quét ngay lập tức và trả về snapshot mới.
func scan() -> WorldSnapshot:
	if _actor == null:
		_actor = get_entity() as Actor
	if _actor == null or _actor.model == null:
		return snapshot
	var world: WorldQuery = _actor.get_world()
	if world == null:
		return snapshot

	var sight: float = _actor.model.sight_range
	var snap := WorldSnapshot.new()
	snap.time = Time.get_ticks_msec() / MSEC_PER_SECOND
	snap.self_position = _actor.global_position
	snap.health_ratio = _actor.model.get_health_ratio()

	for other in world.get_hostiles(_actor, sight):
		if require_line_of_sight and not world.has_line_of_sight(_actor.global_position, other.global_position):
			continue
		snap.hostiles.append(other)
	snap.allies = world.get_allies(_actor, sight)
	snap.items = world.find_items_in_radius(_actor.global_position, sight)

	_update_memory(snap)
	_emit_changes(snap)
	snapshot = snap
	snapshot_updated.emit(snap)
	return snap

func _update_memory(snap: WorldSnapshot) -> void:
	var nearest: Actor = snap.get_nearest_hostile()
	if nearest != null:
		_memory_position = nearest.global_position
		_memory_time = snap.time
		return
	if snap.time - _memory_time <= memory_duration:
		snap.has_remembered_hostile = true
		snap.remembered_hostile_position = _memory_position

func _emit_changes(snap: WorldSnapshot) -> void:
	var current: Dictionary = {}
	for hostile in snap.hostiles:
		var id: int = hostile.get_instance_id()
		current[id] = hostile
		if not _visible_hostiles.has(id):
			hostile_spotted.emit(hostile)
	for id in _visible_hostiles.keys():
		if not current.has(id):
			var lost: Variant = _visible_hostiles[id]
			if is_instance_valid(lost):
				hostile_lost.emit(lost)
	_visible_hostiles = current
