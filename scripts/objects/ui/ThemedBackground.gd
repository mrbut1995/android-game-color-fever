extends TextureRect
class_name ThemedBackground
## View: nền gradient đổi màu theo theme người chơi chọn (SettingsData.theme_id). Gắn lên TextureRect có GradientTexture2D.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): EventBus.settings_changed

func _ready() -> void:
	# Nhân bản texture để không đổi màu lên resource dùng chung với scene khác.
	texture = texture.duplicate(true)
	EventBus.settings_changed.connect(_apply)  # code-connect: EventBus
	_apply()

func _apply() -> void:
	var gradient: Gradient = (texture as GradientTexture2D).gradient
	var id: StringName = StringName(SettingsManager.data.theme_id)
	gradient.colors = PackedColorArray([ThemeCatalog.top_color(id), ThemeCatalog.bottom_color(id)])
