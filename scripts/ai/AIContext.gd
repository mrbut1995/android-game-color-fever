extends RefCounted
class_name AIContext
## Dữ liệu một lượt "suy nghĩ" của AIBrain, truyền cho các AIBehavior.

var actor: Actor
var snapshot: WorldSnapshot
var handler: CommandHandler
## Bộ nhớ riêng của brain (behavior không giữ state, cần nhớ gì thì ghi vào đây).
var blackboard: Dictionary = {}
var delta: float = 0.0
