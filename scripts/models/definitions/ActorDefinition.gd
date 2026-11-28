extends Resource
class_name ActorDefinition
## Mẫu cố định của một loại actor (file .tres trong data/actors).

@export var id: StringName = &""
@export var display_name: String = ""
@export var max_health: int = 100
@export var move_speed: float = 150.0
@export var faction: Enums.Faction = Enums.Faction.NEUTRAL

@export_group("Perception")
@export var sight_range: float = 250.0

@export_group("Combat")
@export var attack_range: float = 40.0
@export var attack_damage: int = 10
@export var attack_cooldown: float = 0.8

@export_group("Interaction")
## Seconds before this actor can interact again.
@export_range(0.0, 5.0, 0.05, "suffix:s") var interact_cooldown: float = 0.3

@export_group("Presentation")
## Brain mặc định: player_brain.tscn (PC) hoặc ai_brain.tscn (NPC).
@export var default_brain: PackedScene
@export var sprite_frames: SpriteFrames
