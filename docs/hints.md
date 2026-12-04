# Hint tay hướng dẫn (HAND-V2)

Người chơi mới đứng yên một lúc thì hiện bàn tay chỉ cách chơi. Ba hint theo thứ tự:

1. **PARK**: chạm Slot trống để đưa thanh từ NEXT lên (tay `hand_tap`, viền hồng quanh Slot).
2. **ROTATE**: vuốt ngang trên thanh để xoay (tay `hand_swipe`).
3. **FIRE**: vuốt từ thanh vào board để bắn (tay `hand_swipe`).

## Luật (HintRules / HintDirector)
- Hiện sau khi đứng yên `hint_idle_fraction` x thời gian lượt (mặc định 1/3 thanh đếm ngược).
- Tính lại mỗi lượt (đến hết `hint_max_turns` lượt đầu), không lưu file. Chưa chọn thanh mà còn Slot trống: PARK; đã có thanh mà chưa xoay trong lượt: ROTATE; còn lại: FIRE. Hết Slot trống thì không có PARK. Thanh chưa bắn được ngay thì chỉ xoay.
- Hint đầu chờ `hint_idle_fraction` (1/3 lượt); các hint sau chờ `hint_followup_fraction` (~0.12). Người chơi đã cần hint thì đồng hồ chạy chậm `hint_beginner_time_scale` suốt các lượt hướng dẫn.
- Chỉ trong `hint_max_turns` lượt bắn đầu của ván (mặc định 5).
- Hint đang hiện thì đồng hồ lượt chạy chậm `hint_time_scale` (mặc định 0.5).
- Chạm màn bất kỳ thì hint tắt và đếm lại. Popup, vào màn, game over: không đếm.
- Thông số ở `data/config/game_config.tres` (nhóm Hint).

## Cấu trúc
- `HintRules` (hàm thuần) chọn hint + Slot; `HintDirector` đếm thời gian và phát `hint_shown/hint_hidden/learned`.
- `HandHint` (scene `scenes/objects/ui/hand_hint.tscn`) đặt tại tâm Slot, xoay theo cạnh, bàn tay luôn đứng thẳng. Animation `tap`, `swipe_rotate`, `swipe_fire` lặp lại.
- Ảnh tay là PNG xuất từ SVG gốc (`hand_v2.svg`, `hand_v2_swipe.svg`) vì importer SVG của Godot không hỗ trợ filter đổ bóng.
- Ván demo (`use_demo_state`) bắt đầu ở lượt 8 nên không hiện hint; muốn thử hint hãy chơi ván mới.
