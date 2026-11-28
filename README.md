# Godot Template (MVC + SOLID)

Template project Godot 4.x (2D). Mở bằng Godot 4.4 trở lên, nhấn F5 để chạy thử.
Chạy thử: Boot -> Main Menu -> Play. Di chuyển **WASD**, tương tác/nhặt **E**, tấn công **Space**, pause **Esc**, FPS **F3**.

## Color Fever: màn chơi
Play ở Main Menu mở `scenes/screens/block_game.tscn` (nền `BaseUIScene`, thiết kế dọc 360x780). Hiện hiển thị ván mẫu (`GameStateFactory.demo`)
theo mockup AG: HUD (`game_hud.tscn`), `cross_arena.tscn` (Board 5x5 + 4 Border Slot + Ghost Preview), `bar_dock.tscn` (Incoming Bar).
Đồng hồ lượt chạy thật (`TurnTimer`, thông số ở `data/config/game_config.tres`); hết giờ tạm thời nạp lại (export `loop_demo_timer`).
Hình khối là SVG placeholder ở `assets/images-placeholder/blocks/`, gom trong `data/config/block_palette.tres`. Chi tiết khối dùng lại: `docs/blocks.md`.

### Điều khiển và luật lượt

Cử chỉ (UI Spec 1.3 mục 3) do `GestureTracker` nhận từ `CrossArena._input`; ngưỡng ở `data/config/game_config.tres` (nhóm Gesture). `GameActions` xử lý Park, chọn Slot, xoay vòng, bắn (Reject, quét 4-in-a-Row, điểm, streak, refill đồng hồ), Game Over (hết giờ có Coyote 0.4s, Deadlock) và Revive (1 lần/ván, Border Sweep khi Deadlock, đếm ngược 3 giây). Thua thì hiện popup Revive (mockup AH, 1 lần/ván, hiện hồi sinh miễn phí vì chưa có SDK quảng cáo) rồi popup Game Over (mockup AL: Play Again, Home, Share chép câu khoe điểm vào clipboard); kỷ lục lưu ở `PlayerProfile.best_score`. Thử nhanh bằng `use_demo_state` trên scene `block_game.tscn` để xem ván mẫu AG.

## Quy ước đặt tên
| Loại | Quy ước | Ví dụ |
|---|---|---|
| Script có `class_name` (global, hiện trong Create New Node) | PascalCase | `Actor.gd` -> `class_name Actor` |
| Autoload (singleton, KHÔNG khai `class_name`) | PascalCase | `SaveManager.gd` |
| Script thường (không `class_name`, gắn tay vào node) | snake_case | `my_helper.gd` |
| Scene `.tscn`, thư mục, resource `.tres` | snake_case | `pause_popup.tscn`, `hero.tres` |

## Cấu trúc
- `scenes/` chỉ chứa `.tscn`, `scripts/` chỉ chứa `.gd`; script gắn vào scene nằm ở thư mục phản chiếu.
- Scene chia theo loại: `screens/` (màn hình/chế độ), `objects/` (đối tượng trong màn hình), `components/` (phần của đối tượng),
  `variants/` (cùng cây node với base, chỉ khác script/thông số/asset; thay cho `prefabs/`), `base/` (base trừu tượng), `autoload/`.
- Script không gắn scene: `models`, `commands`, `ai`, `systems`, `interfaces`; `constants/` (hằng, mỗi domain một file);
  `utils/` (hàm static thuần); `editor/` (type mới cho editor: `StateTexture`, `Button2D`); `autoload/` (singleton).
- `data/` (Definition `.tres`), `tests/` (unit + integration), `debug/`, `tools/`, `docs/`, `instruction/`.

## Chạy test
```
godot --headless --path . --import
godot --headless --path . -s res://tests/run_tests.gd
```
Test runner trả exit code khác 0 nếu có test fail. Mỗi lần build xong đều phải chạy toàn bộ test (xem `instruction/`).

## PC / NPC / Item
- PC và NPC dùng chung `actor.tscn`, khác nhau ở `default_brain` trong `ActorDefinition`
  (`player_brain.tscn` hoặc `ai_brain.tscn`). Đổi Brain lúc runtime: `actor.controller.set_brain(...)`.
- Item tĩnh: `static_item.tscn` (StaticBody2D + Interactable).
  Item động: `dynamic_item.tscn` (Area2D + PickupComponent). Đổi sang RigidBody2D nếu cần vật lý thật.
- Thêm actor/item mới: tạo `.tres` trong `data/actors` hoặc `data/items`, rồi `spawn(&"id", pos)`.

## Việc nên làm tiếp
- Thêm `loading.tscn` dùng cùng `SceneManager`, `game_over_popup`, `toast`.
- Thêm export filter để loại `debug/` và `docs/` khỏi bản release.

## Hệ thống Command
`Brain --ActorCommand--> CommandHandler --> Actor`. Mỗi lệnh có vòng đời `can_execute -> start -> update -> kết thúc/cancel`.
- Lệnh tức thời (`Move`, `Attack`, `Interact`, `Stop`) chỉ chạy `start()`. Lệnh kéo dài (`MoveTo`, `Wait`) giữ slot tới khi xong.
- `priority` (LOW/NORMAL/HIGH/CRITICAL), `interruptible`, `queueable`, `get_cooldown()` điều khiển việc ngắt/xếp hàng/hồi chiêu.
- Signal của handler: `command_started`, `command_finished(status)`, `command_rejected(reason)`.
- Thêm lệnh mới = thêm một class kế thừa `ActorCommand`, không sửa `CommandHandler`.
- Choáng: `WaitCommand.new(2.0, ActorCommand.Priority.CRITICAL, false)`.

## Hệ thống kiểm tra world
- `WorldQuery` (node trong world.tscn): API chỉ-đọc. `find_actors_in_radius`, `get_hostiles`, `find_nearest_hostile`,
  `find_items_in_radius`, `find_nearest_interactable`, `has_line_of_sight`.
- `FactionRules`: ai là đồng minh/thù địch (sửa ở một chỗ).
- `Perception` (component của Actor): định kỳ quét, tạo `WorldSnapshot` (địch/đồng minh/item nhìn thấy, tỉ lệ máu,
  vị trí địch vừa mất dấu) và phát `hostile_spotted` / `hostile_lost`.
- `AIBrain` đọc `perception.snapshot`, duyệt các `AIBehavior` theo priority: Flee > Attack > Chase > Wander.
  Thêm hành vi mới = thêm một class kế thừa `AIBehavior`, rồi kéo vào mảng `behaviors` của `ai_brain.tscn`.

## Instruction cho AI
Xem `instruction/`: `instruction_writing_project.md` (cách làm, dùng lại cho mọi project) và
`_template_gameplay.md` (copy thành `<game_name>_gameplay.md`). Placeholder hình ảnh nằm ở `assets/images-placeholder/`.
> Lưu ý: code mẫu hiện tại được viết trước bộ instruction này và chưa tuân thủ hoàn toàn các rule R1-R5 (đã refactor: baseline lint = 0).

## Tools và quy trình AI
- `instruction/instruction_tools.md`: danh sách tool (đã có / nên cài / nên viết thêm) và quy tắc "tool-first" để tiết kiệm token.
- `instruction/instruction_planning.md`: biến gameplay thành các session trong `plan/` (mỗi lần chạy AI = một session, xong thì dừng).
- `ai_helper/instruction_ai_helper.md`: chuẩn bị prompt + file cho AI trên website (Claude, AI Studio) rồi `apply` kết quả trả về.
- Tool Python (`tools/`): `run_checks`, `project_tree`, `script_index`, `scene_summary`, `find_refs`, `move_file`,
  `validate_scenes`, `lint_rules`, `new_svg`, `new_scene`, `gen_animation`, `data_import`, `new_test`, `plan`, `ai_helper`. Cổng kiểm tra: `python tools/run_checks.py`.
- Đặt đường dẫn Godot: biến môi trường `GODOT_BIN` hoặc file `tools/godot_path.txt`.

## Quy trình tạo nội dung nhanh
- Scene mới: `python tools/new_scene.py object world/coin --animated` (tạo scene + script mirror + AnimationController).
- Animation: sửa `data/animations/specs/*.json` rồi `python tools/gen_animation.py <spec>`.
- Actor/Item mới: sửa `data/import/*.csv` rồi `python tools/data_import.py <DefinitionScript> <csv> --out data/actors`.
- Placeholder: `python tools/new_svg.py characters/slime --role enemy`.
- Test: `python tools/new_test.py <ClassName>`; kiểm tra: `python tools/run_checks.py`.

## Phủ nhiều loại project, tiết kiệm token
- `instruction/brief.md` (~1.6k token): AI agent đọc cái này trước; chi tiết từng luật: `python tools/instruction.py show R3`.
- `python tools/start.py`: lệnh đầu tiên mỗi lần chạy (thông tin project, plan, kết quả check lần trước, danh sách tool).
- `instruction/instruction_project_types.md`: chọn nền (`BaseScene` / `BaseUIScene`), bảng khả năng, pattern; các game nêu tên chỉ là ví dụ kiểm tra độ phủ.
- `instruction/godot4_cheatsheet.md` + lint `GODOT3`: chặn cú pháp Godot 3. Lỗi trong log: `python tools/logs.py <step>`.
- Khối dùng chung: `BaseUIScene`, `SimClock`, `StateMachine`, `GridMath`. Frame animation: `spritesheet.py`; âm thanh tạm: `placeholder_audio.py`.
- Kiểm tra/báo cáo: `export_check.py`, `signal_map.py`, `token_report.py`, `diff_summary.py`, `gameplay_to_plan.py` (báo cáo lưu ở `docs/reports/`).
