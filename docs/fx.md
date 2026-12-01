# Hiệu ứng (mockup Round 52)

| Mã | Hiệu ứng | Nơi làm | Kích hoạt |
|---|---|---|---|
| FX-1 A | Nổ block thành giọt jelly | `fire_lane_fx.tscn` (Particles dùng `vfx/jelly_drop.svg`, `shard_gravity` 60) | khối bắn trúng khối cùng màu |
| FX-2 C | Điểm "+N" đóng dấu giữa board, board rung nhẹ | `scenes/objects/fx/score_stamp.tscn` + `ScoreStamp.gd` | `CrossArena.fire_fx_finished`, nếu cú bắn được điểm |
| FX-3 A | Bong bóng bay lên chậm sau board | `scenes/objects/fx/ambient_bubbles.tscn` (CPUParticles2D) | luôn chạy, nằm trên Background, dưới HUD/Arena |
| FX-4 A | Pháo giấy + chữ CLEAR! | `scenes/objects/fx/clear_celebration.tscn` + `ClearCelebration.gd` | cú bắn làm dọn được ít nhất một hàng |

- `BlockGameScene` giữ `stamp_scene`, `celebration_scene` và lớp `FxLayer` (trên cùng, bỏ qua chuột). Điểm và cờ dọn hàng lấy từ `GameActions.fired`, nhưng chỉ hiện khi animation bắn xong (`CrossArena.fire_fx_finished`).
- Rung: `ScoreStamp.shake` do AnimationPlayer điều khiển, phát `shaken(offset)`; màn chơi dời `Arena` quanh vị trí gốc.
- Test: `tests/integration/test_fx.gd`.
