extends Node
class_name Component
## Lớp nền cho mọi hành vi gắn vào entity (composition).

@export var enabled: bool = true

## Tìm WorldEntity sở hữu component này (đi ngược lên cây node).
func get_entity() -> WorldEntity:
	var node: Node = get_parent()  # EXCEPTION(R2-component-owner): documented helper that resolves the owning entity
	while node != null:
		if node is WorldEntity:
			return node
		node = node.get_parent()  # EXCEPTION(R2-component-owner): same helper
	return null
