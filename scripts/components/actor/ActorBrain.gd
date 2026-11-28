extends Component
class_name ActorBrain
## "Bộ não" của actor: chỉ phát ActorCommand. PlayerBrain đọc input, AIBrain chạy AI.

signal command_issued(command: ActorCommand)

var active: bool = false

func activate() -> void:
	active = true

func deactivate() -> void:
	active = false
