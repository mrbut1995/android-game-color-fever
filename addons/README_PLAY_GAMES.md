# Google Play Games (addon GodotPlayGameServices 3.4.0, MIT)

Cài đặt đã xong trong project: addon ở `addons/GodotPlayGameServices`, plugin bật trong `project.godot`,
autoload `GodotPlayGameServices` (addon) và `GameServices` (cầu nối của game).

## Việc bạn cần làm
1. **Play Console** > Play Games Services: tạo game, lấy **Game ID** (project id, chuỗi số).
2. Tạo 1 **Leaderboard** (điểm cao nhất) và các **Achievement**. Dán ID vào `scripts/models/definitions/PlayGamesIds.gd`
   (thay các giá trị `REPLACE_...`). Mục còn `REPLACE_...` sẽ bị bỏ qua.
3. **Project > Install Android Build Template**; plugin cần **Gradle build**.
4. **Project > Export > Android**: bật `Use Gradle Build`, ô `Godot Play Game Services / Game Id` nhập Game ID.
5. Build bằng keystore đã đăng ký SHA-1 trong Play Console (Credentials). Thêm tài khoản thử nghiệm.
6. Chỉ chạy trên thiết bị Android thật có Google Play Services; trên PC/editor mọi lệnh là no-op.

## Game dùng thế nào
- Cuối mỗi ván: `GameServices.submit_score(score)` + `AchievementManager.unlock_for_run(...)`.
- Màn Ranking: nút Global mở bảng Google Play theo kỳ (Day/Week; Month dùng All time), nút Achievements mở danh sách thành tựu.
- Chưa đăng nhập thì bấm nút sẽ hiện luồng đăng nhập; điểm chờ được gửi sau khi đăng nhập.
