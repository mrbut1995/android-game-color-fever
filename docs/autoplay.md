# Scene Auto-play (chỉ dùng khi dev)

Scene tự chơi game bằng một bot để xem game có chạy đúng không (luật, Rotation, Lock, spawn, popup, deadlock, revive).

## Cách mở
1. Mở project bằng Godot editor.
2. Mở `scenes/debug/autoplay.tscn`.
3. Chạy bằng **Run Current Scene (F6)**.

Scene **chỉ chạy khi mở từ editor** (`OS.has_feature("editor")`). Bản export hoặc chạy ngoài editor sẽ tự quay về menu chính. Không có nút hay đường dẫn nào trong game dẫn tới scene này.
Khi build bản phát hành, nên thêm `scenes/debug/*` và `scripts/debug/*` vào **Resources > Filters to exclude** của preset export.

## Điều khiển
| Phím | Tác dụng |
|---|---|
| Space | Dừng / chạy bot |
| ↑ / ↓ | Tăng / giảm tốc độ (×0,5 đến ×8, đổi `Engine.time_scale`) |
| M | Đổi chế độ SMART ↔ CHAOS |
| Esc | Thoát |

- **SMART:** đỗ 2 thanh rồi chọn (Slot, trạng thái xoay) cho điểm cao nhất, ưu tiên ít nấc xoay.
- **CHAOS:** thao tác ngẫu nhiên, cố ý xoay quá giới hạn và bắn bị từ chối để thử các nhánh lỗi.

Bot gọi đúng các hàm mà cử chỉ của người chơi gọi (`CrossArena._on_gestures_*`), nên animation chạy như khi chơi thật. Bot tự bấm **Revive** và **Play again**, nên chạy liên tục nhiều ván.

## Dải thông tin ở trên cùng
Chế độ, tốc độ, ván, điểm, lượt, Rotation, giờ, streak, số lần đỗ / xoay (bị cấm) / bắn (bị từ chối), số đường, số lần spawn, số lần Revive và số lỗi.

## Kiểm tra bất biến (`AutoPlayChecks`)
Mỗi nhịp bot kiểm tra, vi phạm thì ghi `push_error` (hiện ở tab Debugger > Errors) và log tag `autoplay`:
- Rotation trong khoảng 0..10, điểm và streak không âm, hệ số nhân không vượt ×2,5.
- Board đủ 25 ô, mã khối hợp lệ, **không có Lock trên board**.
- Mỗi thanh (Slot, Dock) đủ 5 ô, có ít nhất 1 khối màu, tối đa 3 Lock.
- Ô báo trước spawn hợp lệ.
- Điểm không giảm giữa ván.
- Khi hết ván: DEADLOCK thì cả 4 Slot đầy và không Slot nào bắn được, TIME_UP thì hết giờ thật.

Mỗi lỗi chỉ báo một lần mỗi phiên. Test không cần Godot UI: `tests/unit/systems/test_autoplay_bot.gd` cho bot chơi trọn ván ở cả hai chế độ.
