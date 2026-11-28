extends Resource
class_name ItemDefinition
## Mẫu cố định của một loại item (file .tres trong data/items).

@export var id: StringName = &""
@export var display_name: String = ""
@export var kind: Enums.ItemKind = Enums.ItemKind.STATIC
@export var max_stack: int = 1
@export var icon: Texture2D
