extends Resource
class_name AIBehavior
## Một hành vi AI. evaluate() trả về lệnh nếu hành vi này muốn hành động, null nếu không.
## AIBrain duyệt behavior theo priority giảm dần, behavior đầu tiên trả lệnh sẽ thắng.
## Behavior KHÔNG giữ state (dùng context.blackboard) nên dùng chung được giữa các actor.

@export var priority: int = 0

func evaluate(_context: AIContext) -> ActorCommand:
	return null
