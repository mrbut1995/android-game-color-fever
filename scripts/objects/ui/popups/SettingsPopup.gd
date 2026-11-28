extends BasePopup
class_name SettingsPopup
## Scene contract
## Exports:  close_on_click_outside (inherited)
## Emits:    closed (inherited)
## Handlers wired in scene: _on_music_slider_value_changed, _on_sfx_slider_value_changed, _on_fullscreen_check_toggled, _on_close_button_pressed
## Subscribes in code (EventBus/Model): (none)

@onready var _music_slider: HSlider = %MusicSlider
@onready var _sfx_slider: HSlider = %SfxSlider
@onready var _fullscreen_check: CheckBox = %FullscreenCheck

func _on_popup_ready() -> void:
	var data: SettingsData = SettingsManager.data
	_music_slider.value = data.music_volume
	_sfx_slider.value = data.sfx_volume
	_fullscreen_check.button_pressed = data.fullscreen

func _on_close() -> void:
	SettingsManager.save_settings()

func _on_music_slider_value_changed(value: float) -> void:
	SettingsManager.data.music_volume = value
	SettingsManager.apply()

func _on_sfx_slider_value_changed(value: float) -> void:
	SettingsManager.data.sfx_volume = value
	SettingsManager.apply()

func _on_fullscreen_check_toggled(pressed: bool) -> void:
	SettingsManager.data.fullscreen = pressed
	SettingsManager.apply()

func _on_close_button_pressed() -> void:
	close()
