# Fonts

Phông chữ toàn game được gán bởi autoload `UiTheme` (scripts/autoload/UiTheme.gd).

- **Fredoka** (mockup FB, SIL OFL), theme ở `data/theme/ui_theme.tres`: đặt file biến thiên **`Fredoka.ttf`** vào thư mục này (tải "Fredoka" từ Google Fonts, file `Fredoka[wdth,wght].ttf`, đổi tên thành `Fredoka.ttf`). Game dùng độ đậm 600; đổi `WEIGHT_BODY` trong `UiTheme.gd` nếu muốn đậm/nhạt hơn. Nhớ chép luôn file giấy phép OFL.txt vào đây.
- `ui_font_bold.otf` — Inter ExtraBold (SIL OFL 1.1, https://rsms.me/inter/): phông dự phòng, tự dùng khi chưa có `Fredoka.ttf`.

## Đa ngôn ngữ (25 ngôn ngữ, data/translations/*.json)
`ui_font_bold.otf` chỉ phủ Latin (kể cả tiếng Việt). Tiếng Nhật, Hàn, Trung, Thái, Ả Rập, Hindi hiện dựa vào font hệ thống của máy (Godot tự fallback). Muốn giao diện giống nhau trên mọi máy, thêm font Noto Sans tương ứng (OFL) vào `FontFile.fallbacks` của font này.
Khi export Android, nhớ thêm `*.json` vào Include Filter của preset để file dịch được đóng gói.
