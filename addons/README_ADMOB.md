# AdMob (addon AdmobPlugin 7.0)

Đã cài: `addons/AdmobPlugin` + `addons/GMPShared`, plugin bật trong `project.godot`, autoload `AdManager`
(`scenes/autoload/ad_manager.tscn`, node `Admob` bên trong). Hiện đang dùng **ID thử nghiệm của Google**.

## Hành vi
- **Banner:** neo đáy màn hình (kích thước adaptive), chỉ hiện ở Main menu và màn chơi (các màn khác có nút sát đáy nên ẩn).
- **Quảng cáo xen kẽ (interstitial) khi Retry** (Play again ở Game Over và Restart ở Pause), luật ở `scripts/models/AdPolicy.gd`:
  - Đã Retry từ **5 lần** trở lên trong **8 giờ** gần nhất thì lần Retry kế tiếp hiện quảng cáo.
  - Sau khi quảng cáo hiện, **45 giây** kế tiếp mọi lần Retry không hiện quảng cáo (tính từ lúc quảng cáo hiện).
  - Các hằng số `RETRY_WINDOW_SEC`, `RETRIES_BEFORE_AD`, `AD_COOLDOWN_SEC` nằm đầu `AdPolicy.gd`.
  - Mốc Retry và lần quảng cáo cuối lưu trong hồ sơ (`retry_times`, `last_ad_unix`) nên không mất khi thoát game.
- **Remove Ads:** đã mua thì tắt cả banner lẫn quảng cáo xen kẽ.
- **Đồng ý quảng cáo (GDPR/UMP):** chạy trước khi khởi tạo SDK; hỏi lại nếu Google yêu cầu.
- Trên PC/editor mọi lệnh là no-op, không báo lỗi.

## Việc bạn cần làm
1. Tạo app trên **AdMob**, lấy **App ID** (`ca-app-pub-xxx~yyy`) và 2 ad unit (Banner, Interstitial).
2. Mở `scenes/autoload/ad_manager.tscn`, chọn node `Admob`, điền:
   `android_real_application_id`, `android_real_banner_id`, `android_real_interstitial_id`.
3. Khi build bản phát hành, bật `is_real` trên node `Admob` (đang `false` = quảng cáo thử nghiệm).
4. **Project > Install Android Build Template**, bật **Use Gradle Build** trong preset Android, và bật quyền
   **Internet** và **Access Network State**.
5. Thêm `*.json` và `*.aar` vào Include Filter nếu preset của bạn lọc file.
6. Thử trên thiết bị thật: dùng ID thử nghiệm trước; chỉ chuyển sang ID thật khi chuẩn bị phát hành
   (bấm quảng cáo thật của chính mình có thể bị AdMob khoá tài khoản).
