extends TestCase
## Popup Pause (mockup PB + hiệu ứng SB): hiện/tắt có animation, hành động Resume/Restart, công tắc Sound/Rung.

## Thời gian đủ để mọi animation của popup chạy xong.
const FULL_ANIMATION: float = 5.0

func _spawn() -> PausePopup:
	var node: Node = instantiate_scene("res://scenes/objects/ui/popups/pause_popup.tscn")
	add_to_tree(node)
	await await_frames(1)
	return node as PausePopup

func _player(popup: PausePopup) -> AnimationPlayer:
	return popup.get_node("%AnimationPlayer") as AnimationPlayer

## Chạy hết animation hiện (popup bấm được, mascot bắt đầu ngủ).
func _finish_show(popup: PausePopup) -> void:
	_player(popup).advance(FULL_ANIMATION)
	await await_frames(1)

func _finish_hide(popup: PausePopup) -> void:
	_player(popup).advance(FULL_ANIMATION)
	await await_frames(1)

func after_each() -> void:
	App.set_paused(false)
	SettingsManager.data.sound_enabled = true
	SettingsManager.data.haptic_enabled = true
	SettingsManager.apply()

func test_popup_pauses_the_game_and_plays_the_show_animation() -> void:
	var popup: PausePopup = await _spawn()
	assert_true(App.is_paused)
	assert_eq(_player(popup).current_animation, "show")
	assert_true(BasePopup.is_button_locked(popup.get_node("%ResumeButton") as Button))
	popup.free()

func test_after_show_buttons_work_and_mascot_sleeps() -> void:
	var popup: PausePopup = await _spawn()
	await _finish_show(popup)
	assert_eq(_player(popup).current_animation, "sleep")
	assert_false(BasePopup.is_button_locked(popup.get_node("%ResumeButton") as Button))
	popup.free()

func test_close_plays_hide_then_frees_the_popup() -> void:
	var popup: PausePopup = await _spawn()
	await _finish_show(popup)
	popup.close()
	assert_eq(_player(popup).current_animation, "hide")
	assert_true(App.is_paused)
	await _finish_hide(popup)
	await await_frames(1)
	assert_false(is_instance_valid(popup))
	assert_false(App.is_paused)

func test_close_is_ignored_until_the_popup_has_finished_showing() -> void:
	var popup: PausePopup = await _spawn()
	popup.close()
	assert_eq(_player(popup).current_animation, "show")
	popup.free()

func test_toggles_reflect_and_update_settings() -> void:
	var popup: PausePopup = await _spawn()
	await _finish_show(popup)
	var sound: Button = popup.get_node("%SoundButton") as Button
	var haptic: Button = popup.get_node("%HapticButton") as Button
	assert_true(sound.button_pressed and haptic.button_pressed)
	assert_eq(sound.icon, popup.sound_on_icon)
	sound.button_pressed = false
	assert_false(SettingsManager.data.sound_enabled)
	assert_eq(sound.icon, popup.sound_off_icon)
	haptic.button_pressed = false
	assert_false(SettingsManager.data.haptic_enabled)
	assert_eq(haptic.icon, popup.haptic_off_icon)
	popup.free()

func test_restart_reports_its_action() -> void:
	var popup: PausePopup = await _spawn()
	await _finish_show(popup)
	var actions: Array[StringName] = []
	popup.chosen.connect(actions.append)
	(popup.get_node("%RestartButton") as Button).pressed.emit()
	assert_eq(actions, [PausePopup.ACTION_RESTART] as Array[StringName])
	popup.free()

func test_closing_without_a_choice_means_resume() -> void:
	var popup: PausePopup = await _spawn()
	await _finish_show(popup)
	var actions: Array[StringName] = []
	popup.chosen.connect(actions.append)
	popup.close()
	await _finish_hide(popup)
	assert_eq(actions, [PausePopup.ACTION_RESUME] as Array[StringName])

func test_mascot_is_a_block_with_a_normal_color() -> void:
	var popup: PausePopup = await _spawn()
	var mascot: BlockCell = popup.get_node("%Mascot") as BlockCell
	assert_true(mascot.get_code() >= PausePopup.MASCOT_FIRST_CODE and mascot.get_code() <= PausePopup.MASCOT_LAST_CODE)
	popup.free()

func test_resume_makes_mascot_happy_then_answers_after_the_wait() -> void:
	var popup: PausePopup = await _spawn()
	await _finish_show(popup)
	var actions: Array[StringName] = []
	popup.chosen.connect(actions.append)
	(popup.get_node("%ResumeButton") as Button).pressed.emit()
	var mascot: BlockCell = popup.get_node("%Mascot") as BlockCell
	assert_eq(mascot.get_mood(), BlockCell.Mood.HAPPY)
	assert_true(actions.is_empty(), "chưa trả lời khi khối còn đang vui")
	var timer: Timer = popup.get_node("%ResumeTimer") as Timer
	assert_true(timer.wait_time >= 0.5 and timer.wait_time <= 1.0)
	timer.timeout.emit()
	assert_eq(actions, [PausePopup.ACTION_RESUME] as Array[StringName])
	popup.free()

func test_home_reports_its_action_and_unpauses() -> void:
	var popup: PausePopup = await _spawn()
	await _finish_show(popup)
	var got: Array[StringName] = []
	popup.chosen.connect(func(action: StringName) -> void: got.append(action))
	(popup.get_node("%HomeButton") as Button).pressed.emit()
	assert_eq(got, [PausePopup.ACTION_HOME])
	assert_false(App.is_paused)
	popup.free()
