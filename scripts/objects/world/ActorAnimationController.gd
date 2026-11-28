extends BaseAnimationController
class_name ActorAnimationController
## Scene contract
## Exports:  speed_scale (inherited)
## Emits:    animation_finished (inherited)
## Handlers wired in scene: _on_animation_player_animation_finished (inherited)
## Subscribes in code (EventBus/Model): (none)

const ANIM_HIT: StringName = &"hit"
const ANIM_ATTACK: StringName = &"attack"
const ANIM_DEATH: StringName = &"death"
## Name of the looping SpriteFrames animation shown when standing.
const SPRITE_IDLE: StringName = &"idle"

@onready var _sprite: AnimatedSprite2D = %Sprite

func _required_animations() -> Array[StringName]:
	return [ANIM_RESET, ANIM_HIT, ANIM_ATTACK, ANIM_DEATH]

func set_sprite_frames(frames: SpriteFrames) -> void:
	_sprite.sprite_frames = frames
	play_idle()

func play_idle() -> void:
	if _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(SPRITE_IDLE):
		_sprite.play(SPRITE_IDLE)

func play_hit() -> void:
	_play(ANIM_HIT)

func play_attack() -> void:
	_play(ANIM_ATTACK)

func play_death() -> void:
	_play(ANIM_DEATH)

func face(direction: Vector2) -> void:
	if direction.x != 0.0:
		_sprite.flip_h = direction.x < 0.0
