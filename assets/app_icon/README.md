# Icon app Color Fever (phương án IC1: mascot đỏ cười trên nền hồng)

| File | Kích thước | Dùng cho |
|---|---|---|
| icon_1024.png | 1024x1024 | bản gốc, dùng cho Google Play (cần 512x512, dùng icon_512.png) |
| icon_512.png | 512x512 | Google Play listing, `application/config/icon` của project |
| icon_192.png | 192x192 | Export preset > Android > Icons > **Main Icon** |
| icon_foreground_432.png | 432x432, nền trong suốt | Export preset > Android > Icons > **Adaptive Icon Foreground** |
| icon_background_432.png | 432x432 | Export preset > Android > Icons > **Adaptive Icon Background** |

Lớp foreground giữ toàn bộ khối mascot trong vòng tròn an toàn 264px (66dp) của icon thích ứng, nên không bị cắt khi launcher dùng mặt nạ tròn hoặc bo góc.
Chưa có lớp Monochrome (icon theo chủ đề Android 13); nếu cần, tạo ảnh một màu từ hình khối trong icon_foreground_432.png.
Nguồn thiết kế: mockup IC1 trên canvas Design (Round 86).
