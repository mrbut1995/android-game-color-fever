# Blocks (dùng lại, đừng viết lại)

Name | path | public API | tests
---|---|---|---
BoardSpec / BlockCodes | scripts/constants/ | hằng 5x5, 4 Slot, mã khối 0..8, `is_basic`, `is_mixed` | (hằng số)
LaneRules | scripts/systems/LaneRules.gd | `resolve(a, b)`, `value_after`, `board_index(side, lane, depth)`, `first_block_depth` | tests/unit/systems/test_lane_rules.gd
GhostPreview + GhostMap | scripts/systems/GhostPreview.gd, scripts/models/GhostMap.gd | `GhostPreview.build(board, side, bar) -> GhostMap` (kinds, colors, overflow) | tests/unit/systems/test_ghost_preview.gd
TurnTimer + GameConfig | scripts/systems/TurnTimer.gd, scripts/models/GameConfig.gd | `turn_time(config, turn)`, `refill(config, turn, bonus)` | tests/unit/systems/test_turn_timer.gd
GameState | scripts/models/GameState.gd | board/slots/dock/score/streak, `advance_time`, `refill_time`, `select_slot`, signal `time_ran_out` | tests/unit/models/test_game_state.gd
GameStateFactory | scripts/systems/GameStateFactory.gd | `new_run(config, rng)` ván mới (cụm 2x2 giữa), `demo(config)` ván mẫu cho giao diện | tests/unit/systems/test_game_state_factory.gd
BlockPalette | scripts/models/definitions/BlockPalette.gd | `texture_for`, `color_for`, `path_color_for`, `ghost_texture`, `ghost_blocked` (data/config/block_palette.tres) | tests/unit/models/test_block_palette.gd
FireResolver + FireResult | scripts/systems/FireResolver.gd | `resolve(config, board, side, bar) -> FireResult` (board mới, rejected, hit_score, `is_perfect()`) | tests/unit/systems/test_fire_resolver.gd
LineClear + LineClearResult | scripts/systems/LineClear.gd | `scan(config, board)` -> ô cần xoá, bonus 250/400 | tests/unit/systems/test_line_clear.gd
BarGenerator + StageDefinition | scripts/systems/BarGenerator.gd, scripts/models/definitions/StageDefinition.gd | `generate(config, fire_turn, black_in_play, rng)`; bảng giai đoạn ở data/config/game_config.tres | tests/unit/systems/test_bar_generator.gd
GameActions | scripts/systems/GameActions.gd | `park`, `toggle_select`, `rotate`, `fire`, `cancel_aim`, `set_aiming`, `tick`, `revive`, signals `fired/rejected/game_over` | tests/unit/systems/test_game_actions.gd
GestureTracker | scripts/systems/GestureTracker.gd | `press/drag/release/cancel` toạ độ arena -> signals `park_requested, select_toggled, rotated, aim_started, fire_requested, aim_cancelled` | tests/unit/systems/test_gesture_tracker.gd
RunSummary | scripts/models/RunSummary.gd | `build(state, title, previous_best)`, `gap_to_best()`, `share_text()` | tests/unit/models/test_run_summary.gd
NumberFormat | scripts/utils/NumberFormat.gd | `with_commas(int)` | tests/unit/utils/test_number_format.gd
RevivePopup / GameOverPopup | scripts/objects/ui/popups/ | `PopupManager.show_revive(summary) -> bool`, `PopupManager.show_game_over(summary) -> action` (mockup AH, AL) | (view)
DigitRow, StatTile | scripts/objects/ui/ | `DigitRow.set_value(int)`, `StatTile.set_values(caption, value, show_star)` | (view)

## Animation bắn (DF Streak + FA / GA / HB)

- `FireResolver` ghi `FireResult.lanes` (`LaneFx`: LAND / DESTROY / STRIP / BLOCKED, ô dừng, ô bị va, màu sau va chạm). Luật không đổi.
- `GameActions.fire_started(side, bar, board_before, result)` phát ngay trước khi áp kết quả. `CrossArena` giữ board cũ (đã bỏ khối bị va) và để Slot đang bắn trống cho tới khi mọi làn xong, rồi `_refresh()` sang board mới. Điểm/HUD cập nhật ngay.
- `fire_lane_fx.tscn` (một làn): khối bay tăng tốc có kéo giãn + vệt tàn ảnh (DF), rồi 4 animation trong AnimationPlayer: `run_land`, `run_destroy` (FA: flash + 12 mảnh vỡ), `run_blocked` (GA: ép dẹt, bật lò xo, bụi, khối bị va rung), `run_strip` (HB: khối nuốt, khối mới bật lên, vòng màu, 3 mảnh văng).
- Các làn lệch nhau `lane_stagger_sec` (CrossArena). Chỉnh tốc độ qua `speed_scale` của `AnimationController`; chỉnh hình dạng bằng export của `FireLaneFx`.
- Placeholder: `assets/images-placeholder/vfx/fire_particle.svg` (hạt/mảnh, tô màu bằng code).

## Animation Upcoming → Slot (IC "hút nam châm")

Trình tự khi đặt Incoming Bar vào Slot trống:
1. `GameActions.park_started(side, bar)` phát trước khi đổi state. `BlockGameScene` gọi `BarDock.hold()` (Dock vẫn hiện thanh cũ) và `CrossArena.play_park_fx()`.
2. **Hiện ô trống:** `BorderSlot.play_show_empty()` — 5 ô trống của Slot lần lượt bật ra (animation `show_empty`, thuộc tính `cells_reveal`). Slot rảnh luôn hiện 5 khung ô nét đứt + thanh mảnh + dấu +.
3. **Bay vào:** khi `empty_cells_shown` phát, `CrossArena` phát `park_flight_started` (Dock giấu thanh cũ) và tạo một `ParkLaneFx` cho mỗi khối: lùi đà → lao nhanh dần theo hướng Dock→Slot (khối xoay + kéo giãn, vệt tàn ảnh) → ép dẹt khi chạm ô → vòng sóng hồng + 6 hạt màu khối. Khối gần Slot đi trước `park_stagger_sec`.
4. **Dock hiện thanh mới kiểu IC:** `park_fx_finished` → `BarDock.release()` chạy `enter`: từng ô rơi từ trên xuống, nảy nhẹ, ô bên phải rơi trước (thuộc tính `enter_progress` + `enter_*`). Chỉ chạy sau Park; vào màn dùng animation JA bên dưới.
5. **Bắn:** `CrossArena` gọi `BorderSlot.play_release()` — khối rời Slot (FireLaneFx vẽ khối bay), các ô trống còn lại ẩn dần (`hide_empty`) rồi Slot về trạng thái rảnh.
- Logic (Slot/Dock/đồng hồ) vẫn cập nhật ngay; chỉ phần hiển thị trễ. Bắn/Park tiếp giữa chừng sẽ dọn animation cũ ngay và Dock hiện thanh hiện tại.

## Animation vào màn (JA "rơi lần lượt")

`BlockGameScene._start_run()` (ván mới và Play Again) chạy `AnimationController.play_enter()`; trong lúc chạy `_entering = true`: không nhận cử chỉ, đồng hồ chưa trừ. Một AnimationPlayer của màn chơi (animation `enter`, ~1.7s) điều khiển bốn thuộc tính tiến độ 0→1, mỗi View tự rải trễ giữa các phần tử của nó:
1. **HUD** (`GameHud.enter_progress`, từ 0.08s): Pause, Settings, điểm, thanh giờ, chip lượt rơi từ trên xuống, nảy nhẹ, lần lượt (`item_*`).
2. **Board** (`CrossArena.enter_progress`, từ 0.48s): khung nở ra rồi từng ô rơi gợn theo đường chéo (`cell_ripple_units`).
3. **Slot** (`BorderSlot.enter_progress` ở bốn Slot, từ 0.96s, trễ 0.04s mỗi Slot): thanh nở dọc theo chiều dài, các khối trượt vào từ mép (`enter_direction`). Slot rảnh chỉ nở thanh nét đứt + dấu +.
4. **Dock** (`BarDock.rise_progress`, từ 1.28s): từng ô trồi từ dưới lên, ô bên phải trước.
- Hình dạng từng chuyển động nằm ở `data/config/enter/*.tres` (`EnterProfile`: lệch, co giãn theo mốc; alpha tăng theo `alpha_gain`). `BlockCell.set_enter_pose()` áp lên ô mà không đụng vị trí do Container quản lý.
- Thời gian trong View tính theo "đơn vị" = 1% vòng lặp mockup (0.04s ở game). Chỉnh nhanh/chậm cả màn bằng `speed_scale` của `AnimationController`.

## Slot rảnh

Slot không có thanh: xem mục BAR-H bên dưới (thẻ + 5 ô trống thật; thay cho mockup CA nét đứt cũ).

## Kéo bar + Ghost Preview (mockup KD + NA + PA)

**Cử chỉ** (`GestureTracker`): kéo từ Slot vào Board phát `aim_moved(side, offset)` mỗi lần di chuyển; Ghost Preview bật/tắt qua `ghost_changed(side, is_visible)`.
- Bật khi kéo vào ≥ `fire_inward` (24dp; Quick Fire: `quick_fire_distance` 40dp), tắt khi lùi dưới ngưỡng đó trừ `ghost_hysteresis` (8dp) để tay run không nhấp nháy.
- **Nhả tay khi Ghost đang hiện thì bắn; chưa hiện hoặc đã tắt (thả lại Slot cũ) thì huỷ.** Chỉ chọn Slot (tap) không còn hiện Ghost.

**Bản sao khi kéo** (`BorderSlot.begin_drag/drag_to/end_drag`): thanh gốc mờ đi (`drag_origin_alpha`, `drag_rod_alpha`), bản sao giữ nguyên kích thước (`drag_proxy_scale` = 1, chỉnh nhỏ lại được) mờ `drag_proxy_alpha` đi theo ngón tay dọc hướng vào Board (không lùi quá Slot). `CrossArena` gọi, kết thúc ở `fire_requested` / `aim_cancelled`.

**Đường bắn** (`GhostLane`, mockup NA): mỗi làn có khối là một dải bo tròn cao 40dp từ mép Slot tới mép ô đích (ô đáp / ô bị phá / ô đổi màu), nhuộm theo `BlockPalette.path_color_for`, đậm dần về đích, vệt sáng quét lặp. `reveal` + `sweep` do AnimationPlayer điều khiển; `CrossArena` xoay dải theo hướng bắn. Làn bị chặn ngay từ ô đầu không có dải.

**Khối ma** (`BlockCell.set_ghost`, mockup PA, không có khối bắn mờ phía trước):
- LANDING: khối bắn trong suốt (`landing_alpha`) + viền trắng.
- SHIFT: khối màu mới trong suốt (`shift_alpha`) + viền trắng.
- DESTROY: khối đích hiện nguyên hình (`destroy_alpha`) + vết nứt trắng.
- WARN: viền đỏ nét đứt quanh khối chặn; khối bắn của làn đó trên bản sao đỏ + ký hiệu cấm (`BlockCell.set_blocked`).
- BEAM không vẽ gì trên ô (đã có GhostLane).

Mockup KD còn có dây nối Slot–bản sao và vạch ngưỡng; chưa làm trong Godot.

## Xoay vòng thanh (mockup RD)

Mỗi nấc xoay (`GestureTracker.rotated` → `GameActions.rotate`) `CrossArena` gọi `BorderSlot.play_rotate(steps)`. Mã khối đã đổi ngay; View chỉ phát lại chuyển động: mọi khối bắt đầu ở chỗ cũ (lệch `-steps` bước), trượt về chỗ mới theo `rotate_profile` (`data/config/enter/rotate_slot.tres`: offset 1→0 có vọt nhẹ qua đích = snap đàn hồi, `scale_x/scale_y` = kéo giãn dọc/ngang thanh khi trượt). Khối vòng qua mép (nguồn nằm ngoài thanh) hiện dần theo alpha. AnimationPlayer (`rotate`, 0.26s) điều khiển `rotate_progress`; xoay lúc đang chạy thì chạy lại từ đầu.

## Tốc độ animation, điểm và đếm ngược

- Khối bắn (`FireLaneFx`) và Incoming Bar bay vào Slot (`ParkLaneFx`) chạy `speed_scale = 1.25` (0.78s → ~0.62s); Slot và Dock `1.15`. Chỉnh trên node `AnimationController` của từng scene.
- Điểm (`GameHud`) đếm tăng dần (`score_min_rate`, `score_catchup`); mỗi chữ số đổi thì nảy lên (`ScoreDigit` animation `pop`). Điểm giảm (ván mới) thì đặt thẳng.
- Thanh đếm ngược (`TimeSegment`): đoạn vừa cạn phồng lên rồi xẹp (`drain`); còn ≤ `urgent_segments` đoạn thì các đoạn còn lại đổi màu cảnh báo và đoạn cuối đập nhịp (`warn`).

## Combo (mockup CA)

`scenes/objects/ui/combo_burst.tscn` (`ComboBadge`): sticker ×N trong `GameHud`. Hệ số nhân tăng → `ComboBadge.pop(text)` đổi chữ và chạy animation `pop` (0.9s): huy hiệu bật 0.5→1.65→1 kèm lắc nghiêng và ánh cam, 2 vòng sóng, 10 hạt sao toả ra, chữ COMBO! nổi lên rồi mờ. Combo bị ngắt → `reset(text)` về trạng thái đầu; còn lại `show_value(text)` chỉ đổi chữ.

## Popup Pause (mockup PB)

`pause_popup.tscn` (`PausePopup`): HUD vẫn thấy, từ y≈210 trở xuống phủ nền gradient che kín bàn cờ (không dừng giờ để tính nước). Hiện kiểu SB: vòng tròn (shader `assets/shaders/iris_reveal.gdshader`, tham số `radius_px`) mở từ nút Pause che bàn cờ, nội dung nổi lên trễ nhịp (animation `show` ≈1.3s); Resume/ui_cancel chạy `hide` (nội dung thu nhỏ 0.26s, vòng thu về nút 0.6s) rồi mới đóng — `PausePopup.close()` bỏ qua khi chưa hiện xong, game chỉ chạy tiếp sau khi tắt xong. Mascot khối xanh ngủ thở chậm + Zzz nhấp nhô (animation `sleep`, lặp). Nút Resume tròn lớn, Restart, và hai công tắc Sound / Rung (lưu `SettingsData.sound_enabled/haptic_enabled`; Sound tắt thì mute bus Master). Dùng `await PopupManager.show_pause()` → `PausePopup.ACTION_RESUME` hoặc `ACTION_RESTART` (đóng bằng ui_cancel = Resume). `BlockGameScene` chạy lại ván khi Restart. Chưa có đếm ngược 3-2-1 sau Resume và chưa có hàm rung nào đọc `haptic_enabled`.

## Block nhân vật jelly (JD2-A)
- 8 block đã đổi thành nhân vật jelly mắt hạt đậu, không miệng, không bong bóng: `blocks/block_N.svg` (88x88, viewBox 44).
- Trạng thái hư hại (vết nứt, thân bị ép méo, một mắt nheo): `blocks/block_N_dmg.svg`, nằm trong `BlockPalette.damaged_textures`, lấy bằng `damaged_texture_for(code)`.
- `FireLaneFx` dùng bản hư hại cho khối đích của hiệu ứng `LaneFx.Kind.DESTROY`.
- Idle (mockup IDLE-C, "thở + liếc mắt"): `BlockCell` ghép `block_N_body.svg` + lớp mắt `block_N_eyes.svg`. Animation `idle` (18s, lặp, lệch pha ngẫu nhiên mỗi ô): đỉnh nghiêng ±1.8° (`lean`, shader `block_sway.gdshader`, đáy đứng yên) + phồng/xẹp nhẹ 2.5% (`breathe`) mỗi 4.5s; mắt liếc trái rồi phải (`glance`, ±5.9% bề rộng ô) CHỈ MỘT lần mỗi 18s: mắt nhìn thẳng suốt 14s đầu, rồi liếc NHANH (0.15s mỗi chuyển, giữ 0.65s); chớp mắt (`blink`) 2 lần mỗi 18s, khép/mở ~0.36s. Ô trống/ô thiếu thanh tắt mắt + dừng animation.
- Cảm xúc (`BlockCell.set_mood`, `Mood.NORMAL/HAPPY/SCARED`): HAPPY (mockup HAPPY-C, mặt theo BLK-2: mắt cười `^ ^`, má hồng, miệng mở có lưỡi) + animation `happy` (4.32s, không lặp): 3 đợt nhảy 10px kiểu FX-4 (`hop`/`squash`, nội suy tuyến tính + easing, KHÔNG dùng cubic vì vọt quá làm block méo) cách nhau 1.8s, giữa các đợt đứng yên, sau đó giữ mặt cười đứng yên; animation chỉ chạy lại khi đổi cảm xúc; SCARED (mặt đơn giản theo BLK-5 + giọt mồ hôi) = mắt chấm to, lông mày nhíu, miệng tròn nhỏ + animation `scared` rung nhẹ (`shake`). Mặt lấy từ `BlockPalette.happy_face_texture_for/scared_face_texture_for`.
- Chọn thanh ở Slot (`BorderSlot.set_selected`): các khối của thanh chuyển HAPPY lần lượt theo thứ tự ô, cách nhau `happy_stagger` (0.12s), tạo sóng nhảy từ trái sang phải; bỏ chọn thì về NORMAL.
- Ghost Preview: ô board có Kind.DESTROY (khối có thể nổ) chuyển SCARED, không phủ khối ma lên (chỉ giữ viền + vết nứt); hết preview thì về NORMAL.
- Hư hại chỉ hiện SAU va chạm: `FireLaneFx.hurt` (0 -> 1 ở 0.4s, đúng lúc viên bắn chạm khối đích trong run_destroy/run_blocked/run_strip) đổi khối đích sang ảnh hư hại, rồi mới chạy tiếp animation vỡ/ép dẹt/đổi màu.

## Slot bar kiểu BAR-H (thẻ mũi tên) + block cao hơn
- Mỗi Slot là một thẻ trắng bo tròn (`Plate`, viền hồng nhạt 2px) phủ cả hàng ô, nhô ra `card_padding` = 4dp mỗi phía, kèm một mũi nhọn (`Notch`, `ui/bar_notch.svg`) ở giữa cạnh quay về Board (hướng = ngược `enter_direction`, tự xoay cho 4 phía). Chọn thanh: thẻ chuyển hồng (`PlateSelected`: nền #FFD3E3, viền #FF6FA3 3px) và mũi nhọn đổi sang `bar_notch_selected.svg`, đồng thời các khối chuyển HAPPY.
- Slot không có thanh = thẻ thường + 5 ô trống thật (cùng `slot_empty` như ô trống trong thanh), không nét đứt, không dấu +. Các node `PlateEmpty`, `PlateEmptyV`, `PlusLabel` còn trong scene nhưng luôn ẩn.
- Thẻ và mũi nhọn đi theo animation Enter (thẻ nở ra theo trục, mũi nhọn mờ dần), kéo bar (mờ đi) như thanh cũ.
- Đã bỏ kiểu gối đệm (BAR-3): gối của ô sau từng đè lên khối của ô trước.
- Block cao hơn ô: `BlockPalette.body_extra_height` (2px; khe dọc giữa các hàng là 3px nên 4px làm các hàng chạm nhau). Thân + mắt kéo lên phía trên, đáy giữ nguyên nên lưới 44px không đổi; `FireLaneFx` (khối bay, khối đích, khối kết quả), `ParkLaneFx` và khối ma của Ghost Preview dùng cùng giá trị để khớp. Ô trống không bị ảnh hưởng.

## Khử răng cưa
- `project.godot`: `rendering/anti_aliasing/quality/msaa_2d = 2` (4x) làm mịn mép sprite khi block xoay/nghiêng/co giãn lúc idle; `default_texture_filter = 3` (Linear Mipmap); `[importer_defaults] texture` bật `mipmaps/generate` và `svg/scale = 2.0` (SVG nạp ở độ phân giải gấp đôi, thu nhỏ bằng mipmap nên nét hơn trên màn hình mật độ cao). Cần chạy lại import (`godot --headless --path . --import`).

- Đổi cảm xúc giữa chừng: `BlockCellAnimationController` luôn chạy RESET trước animation mới, nên hop/squash/shake không bị kẹt lại làm block lệch. Mắt không còn chấm sáng.

## Block theo SVG mới (mockup Round 53/54)
- Thân bo tròn, gờ dày bên dưới, viền sáng phía trên; mỗi màu một khuôn mặt riêng (bộ A của BLK-5: Đỏ tự tin, Xanh dương điềm tĩnh, Tím lém lỉnh, Vàng vui vẻ, Cam quyết tâm, Xanh lá ngây thơ, Trắng tinh nghịch, Đen nghiêm nghị).
- Mọi SVG block chung một viewBox VUÔNG (`0.415 0 83.17 83.17`) nên các lớp xếp khít trong ô vuông, không cần chỉnh kích thước từng lớp. Thân + gờ vừa chiều cao ô nên `body_extra_height = 0`.
- Lớp trong `BlockCell`: `Art` (thân) → `EyeRig` → `Face` (lông mày + miệng, hoặc cả mặt vui/sợ) → `Eyes` (mắt chấm, chỉ hiện lúc bình thường để chớp/liếc; trục chớp ở `EYE_CENTER_Y`).
- Godot không hỗ trợ filter SVG: bóng đổ, gờ và viền sáng được vẽ bằng các hình thường. Sinh lại toàn bộ SVG bằng `python3 tools/gen_block_svgs.py` (sửa màu/mặt trong `COLORS`).

## Lưu ý: không dùng `position` cho Art / EyeRig / Ghost
Các node này có anchor phủ kín ô. `position` trên Control như vậy đổi cả `offset_top` lẫn `offset_bottom`; nếu nơi khác ghi đè riêng `offset_top` thì chiều cao co dần mỗi lần `set_code` (lỗi block dẹt khi bấm chọn liên tục). `BlockCell._set_anchored_offsets()` đặt cả bốn offset tuyệt đối nên chiều cao luôn bằng `size.y + _body_extra`.
