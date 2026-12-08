# Fonts

Phông chữ toàn game được gán bởi autoload `UiTheme` (scripts/autoload/UiTheme.gd).

- **Fredoka** (mockup FB, SIL OFL), theme ở `data/theme/ui_theme.tres`: đặt file biến thiên **`Fredoka.ttf`** vào thư mục này (tải "Fredoka" từ Google Fonts, file `Fredoka[wdth,wght].ttf`, đổi tên thành `Fredoka.ttf`). Game dùng độ đậm 600; đổi `WEIGHT_BODY` trong `UiTheme.gd` nếu muốn đậm/nhạt hơn. Nhớ chép luôn file giấy phép OFL.txt vào đây.
- `ui_font_bold.otf` — Inter ExtraBold (SIL OFL 1.1, https://rsms.me/inter/): phông dự phòng, tự dùng khi chưa có `Fredoka.ttf`.
