extends BaseController
class_name UIController
## Quản lý các View UI trong BaseScene và nối Model của người chơi vào HUD.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): EventBus.actor_spawned, ActorModel.health_changed

var root: Control

var _hud: HUD
var _player_model: ActorModel

func setup(p_root: Control) -> void:
	root = p_root
	EventBus.actor_spawned.connect(_on_actor_spawned)

func teardown() -> void:
	if EventBus.actor_spawned.is_connected(_on_actor_spawned):
		EventBus.actor_spawned.disconnect(_on_actor_spawned)
	_unbind_player()

func _exit_tree() -> void:
	teardown()

func add_view(view: Control) -> void:
	root.add_child(view)

## Scene game gọi hàm này để UIController biết HUD nào cần cập nhật.
func bind_hud(hud: HUD) -> void:
	_hud = hud

func _unbind_player() -> void:
	if _player_model != null and _player_model.health_changed.is_connected(_on_player_health_changed):
		_player_model.health_changed.disconnect(_on_player_health_changed)
	_player_model = null

func _on_actor_spawned(actor: Actor) -> void:
	if _hud == null or not actor.is_player():
		return
	_unbind_player()
	_player_model = actor.model
	_hud.set_health(_player_model.health, _player_model.max_health)
	_player_model.health_changed.connect(_on_player_health_changed)  # code-connect: model

func _on_player_health_changed(_old_value: int, new_value: int) -> void:
	if is_instance_valid(_hud) and _player_model != null:
		_hud.set_health(new_value, _player_model.max_health)
