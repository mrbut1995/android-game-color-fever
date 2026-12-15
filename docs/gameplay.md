# Color Fever — Tài liệu Gameplay

Tài liệu này mô tả luật chơi của game **như code đang chạy** (đọc từ `scripts/systems`, `scripts/models`, `data/config/game_config.tres`). Các con số là giá trị mặc định trong `GameConfig` và có thể chỉnh trong `data/config/game_config.tres`.

Tài liệu liên quan: [blocks.md](blocks.md) (API và animation của khối), [hints.md](hints.md) (gợi ý), [achievements.md](achievements.md) (50 thành tựu), [ARCHITECTURE.md](ARCHITECTURE.md).

---

## 1. Mục tiêu

Người chơi bắn các **thanh khối** từ 4 cạnh vào **bàn 5×5** để phá khối, bóc lớp màu và xếp thành hàng/cột cùng màu. Ván kết thúc khi **hết giờ** hoặc **bí nước đi**. Mục tiêu là đạt điểm cao nhất và giữ chuỗi bắn trúng liên tiếp (streak) để nhân điểm.

---

## 2. Thành phần trên màn hình

| Thành phần | Mô tả |
|---|---|
| **Board** | Lưới 5×5 (25 ô). |
| **4 Slot** | Ô đỗ ở 4 cạnh: TOP, RIGHT, BOTTOM, LEFT. Mỗi Slot chứa tối đa 1 thanh. |
| **Dock** | Nơi chứa **Incoming Bar** (thanh sắp dùng). |
| **Thanh (Bar)** | Dãy 5 ô, mỗi ô tương ứng 1 làn (lane) bắn vào board. Ô có thể trống. |
| **Thanh thời gian** | Thời gian còn lại của lượt hiện tại. |
| **Điểm và combo** | Điểm, huy hiệu ×N của hệ số nhân. |

---

## 3. Các loại khối

Mã khối nằm trong `BlockCodes` (bitmask 3 màu cơ bản).

| Mã | Khối | Loại |
|---|---|---|
| 0 | Trống | — |
| 1 | Đỏ (RED) | Cơ bản |
| 2 | Lam (BLUE) | Cơ bản |
| 4 | Vàng (YELLOW) | Cơ bản |
| 3 | Tím (PURPLE) = Đỏ + Lam | Pha |
| 5 | Cam (ORANGE) = Đỏ + Vàng | Pha |
| 6 | Lục (GREEN) = Lam + Vàng | Pha |
| 7 | Trắng (WHITE) | Đặc biệt: phá được mọi thứ |
| 8 | Đen (BLACK) | Đặc biệt: vật cản |

Mỗi khối pha chứa 2 màu cơ bản. Khối cơ bản chỉ **bóc** được màu mà khối pha đó đang chứa.

---

## 4. Một lượt chơi

Một lượt gồm ba thao tác: **Park → Rotate → Fire**.

### 4.1 Park (đỗ thanh)
Chạm vào một **Slot trống** để đưa Incoming Bar từ Dock vào Slot đó.
- Slot vừa đỗ được chọn (selected).
- Dock sinh ngay một thanh mới (xem mục 8).
- Đồng hồ lượt bắt đầu chạy ở lần đỗ đầu tiên của ván.
- Chạm vào Slot đã có thanh thì chọn hoặc bỏ chọn nó.

### 4.2 Rotate (xoay thanh)
Vuốt dọc theo thanh để xoay vòng: ô `i` chuyển sang ô `i + bước`, ô cuối quay về đầu. Xoay không bắn và đồng thời chọn Slot đó.

### 4.3 Fire (bắn)
Vuốt từ thanh vào phía trong bàn. Cả 5 làn của thanh bắn vào board cùng lúc. Kết quả được áp dụng theo thứ tự:
1. Xử lý va chạm từng làn (mục 5).
2. Slot được dọn trống.
3. Quét hàng/cột để xoá (mục 6).
4. Tính điểm, cập nhật streak, nạp lại thời gian (mục 7).

**Bắn bị từ chối:** nếu khối đầu tiên của một làn bị chặn ngay ở độ sâu 0 (hàng ngoài cùng đã bị chặn), cú bắn không được áp dụng. Không có gì thay đổi, Slot chỉ được chọn lại.

---

## 5. Luật va chạm

Mỗi làn xét khối trên thanh (`a`) với khối đầu tiên nó gặp trên board (`b`), theo `LaneRules.resolve`:

| Điều kiện (xét theo thứ tự) | Kết quả |
|---|---|
| `a` hoặc `b` là **Trắng** | **DESTROY**: ô trên board bị phá thành trống |
| `a` hoặc `b` là **Đen** | **BLOCKED**: bị chặn |
| `a == b` | **DESTROY**: hai khối cùng màu triệt tiêu nhau |
| Một khối cơ bản và một khối pha, có chung màu (`a & b != 0`) | **STRIP**: bóc lớp. Ô trên board đổi thành `a ^ b`, tức khối pha mất màu đó |
| Còn lại | **BLOCKED** |

Vị trí khối sau va chạm (`FireResolver`):
- **Làn trống:** khối dừng ở ô cuối cùng của làn.
- **BLOCKED ở độ sâu k > 0:** khối dừng ngay trước vật cản, ở độ sâu k − 1.
- **DESTROY:** ô mục tiêu thành trống, khối bắn biến mất.
- **STRIP:** ô mục tiêu đổi sang màu còn lại.

### Ví dụ STRIP
| Bắn | Gặp | Kết quả |
|---|---|---|
| Đỏ | Cam (đỏ + vàng) | Ô thành **Vàng** |
| Vàng | Cam | Ô thành **Đỏ** |
| Lam | Tím (đỏ + lam) | Ô thành **Đỏ** |
| Đỏ | Lục (lam + vàng) | **BLOCKED** (không chung màu) |
| Cam | Cam | **DESTROY** (cùng màu) |

> **Lưu ý:** game không có thao tác "trộn hai khối thành màu mới". Khối pha chỉ xuất hiện do hệ thống sinh thanh, và cách duy nhất để tương tác với chúng là bóc lớp (STRIP) hoặc phá bằng khối cùng màu hoặc khối Trắng. Vì vậy các thành tựu nhóm "Trộn màu" được tính theo số lần bóc lớp.

---

## 6. Xoá hàng và cột (Line Clear)

Sau mỗi lần bắn, `LineClear.scan` quét các hàng và cột:
- Một **dãy 4 hoặc 5 ô liền kề cùng một màu** trong nhóm Đỏ, Lam, Tím, Vàng, Cam, Lục (tức `RED..GREEN`) sẽ bị xoá.
- Trắng và Đen không tạo dãy.
- Không có phản ứng dây chuyền sau khi xoá.
- Mỗi dãy là một "đường" và cộng thưởng riêng (mục 7).

---

## 7. Tính điểm

### 7.1 Điểm mỗi va chạm

| Va chạm | Điểm |
|---|---|
| Hai khối cơ bản cùng màu | 20 |
| Bóc lớp (STRIP) | 25 |
| Hai khối pha cùng màu | 40 |
| Trắng phá khối cơ bản | 20 |
| Trắng phá khối pha | 30 |
| Trắng phá Đen | 50 |
| Trắng gặp Trắng | 20 |

### 7.2 Thưởng thêm
- **Xoá hàng/cột:** +250 cho dãy 4 ô, +400 cho dãy 5 ô.
- **Perfect Bar:** mọi khối màu trên thanh đều phá hoặc bóc thành công (`FireResult.is_perfect()`). Thưởng **+30 điểm mỗi khối màu** và **+0,35 giây mỗi khối màu**.

### 7.3 Streak và hệ số nhân
- Cú bắn có điểm (trúng ít nhất một khối hoặc xoá được đường) thì **streak +1**.
- Cú bắn không trúng và không xoá gì thì **streak về 0**.
- Hệ số nhân: `1 + 0,15 × min(streak, 10)`. Tối đa **×2,5** khi streak đạt 10.
- Điểm một lượt = `round((điểm va chạm + thưởng đường + thưởng Perfect) × hệ số nhân)`.

---

## 8. Sinh thanh và độ khó

`BarGenerator.generate` sinh thanh theo **giai đoạn** (`StageDefinition`), chọn theo số lượt đã bắn (`fire_turn`).

Mỗi thanh có `k` khối (còn lại là ô trống), đặt ở các làn ngẫu nhiên. `k = k_low` với xác suất `k_low_weight`%, ngược lại `k = k_high`. Mỗi khối được bốc theo trọng số Cơ bản / Pha / Trắng / Đen. Khối Đen chỉ được sinh nếu số khối Đen đang có (trên board, Slot, Dock) còn dưới `black_cap` của giai đoạn.

| Giai đoạn | Đến lượt | k (thấp / cao) | % chọn k thấp | Cơ bản | Pha | Trắng | Đen | Trần Đen |
|---|---|---|---|---|---|---|---|---|
| 1 | 10 | 1 / 2 | 55 | 94 | 0 | 6 | 0 | 0 |
| 2 | 25 | 2 / 3 | 55 | 76 | 12 | 5 | 7 | 3 |
| 3 | 50 | 3 / 4 | 55 | 62 | 20 | 5 | 13 | 5 |
| 4 | 80 | 4 / 5 | 70 | 55 | 24 | 5 | 16 | 7 |
| 5 | không giới hạn | 4 / 5 | 40 | 50 | 26 | 5 | 19 | 8 |

Càng về sau, thanh càng đầy, khối pha và khối Đen càng nhiều.

### Ván mới
`GameStateFactory.new_run`: board đặt sẵn một cụm **2×2 ở giữa** (các ô 6, 7, 11, 12), mỗi ô là một màu cơ bản ngẫu nhiên. Các Slot trống, Dock có sẵn thanh đầu tiên, đồng hồ chưa chạy.

---

## 9. Đồng hồ lượt

- Thời gian của lượt thứ `n`: `T(n) = max(6,8 s, 13,5 s × 0,99^n)`. Ban đầu 13,5 giây, giảm dần và chạm đáy 6,8 giây.
- Sau mỗi cú bắn, thời gian được nạp lại: `min(1,35 × T, T + thưởng)`, với thưởng chủ yếu từ Perfect Bar.
- Hết giờ là **TIME_UP**.
- **Coyote Time:** nếu hết giờ đúng lúc người chơi đang ngắm, game cho thêm **0,4 giây** ân hạn. Hủy ngắm hoặc bị từ chối bắn trong lúc này thì ván kết thúc.

---

## 10. Kết thúc ván

| Lý do | Điều kiện |
|---|---|
| **TIME_UP** | Hết giờ lượt (sau Coyote Time nếu có). |
| **DEADLOCK** | Cả 4 Slot đều đầy và không Slot nào có cách xoay nào để bắn hợp lệ (không bị từ chối). |

Khi kết thúc, popup Game Over hiện ra với điểm và nút Play again. Điểm được ghi vào hồ sơ, bảng xếp hạng, thành tựu và (trên Android) gửi lên Google Play Games.

### Hồi sinh (Revive)
- Tối đa **1 lần mỗi ván**, hiện tại miễn phí (chưa gắn quảng cáo thưởng).
- Điểm được giữ, **streak về 0**, đồng hồ được nạp lại, và có đếm ngược **3-2-1** (3 giây) trước khi đồng hồ chạy tiếp.
- Nếu thua do **DEADLOCK**, game **quét viền**: xoá 16 ô ngoài cùng, giữ lõi 3×3 ở giữa, và lõi chỉ được giữ lại tối đa **1 khối Đen**.

---

## 11. Điều khiển và cử chỉ

| Cử chỉ | Ngưỡng | Tác dụng |
|---|---|---|
| **Chạm (tap)** | Di chuyển ≤ 10 dp, ≤ 250 ms | Slot trống: Park. Slot có thanh: chọn hoặc bỏ chọn. |
| **Vuốt dọc thanh** | Mỗi bước 46 dp | Xoay thanh. Mỗi sự kiện chỉ xoay tối đa 1 ô, cần kéo đủ 0,8 bước mới sang ô kế. |
| **Kéo từ Slot vào board** | Khóa hướng sau 12 dp | Ngắm. Hiện **Ghost Preview** (bóng xem trước kết quả). |
| **Thả tay khi đang ngắm** | Kéo vào trong ≥ 24 dp | Bắn. Thả khi chưa đủ ngưỡng thì hủy. |
| **Quick Fire** | Kéo ≥ 40 dp vào trong board | Bắn ngay khi vừa đủ ngưỡng. |

Ghost Preview tắt khi kéo ngược lại dưới ngưỡng cộng độ trễ 8 dp, để không nhấp nháy quanh ngưỡng.

---

## 12. Gợi ý (Hint)

Người chơi mới được chỉ dẫn bằng **bàn tay hoạt hình** (không còn mũi tên), theo thứ tự:
1. **PARK**: chạm vào Slot trống.
2. **ROTATE**: vuốt dọc thanh.
3. **FIRE**: vuốt từ thanh vào board.

Quy tắc (`HintRules`, `HintDirector`):
- Hiện sau khi người chơi **không thao tác** khoảng 1/3 thời gian lượt. Gợi ý nối tiếp hiện sau khoảng 0,2 lượt.
- Chỉ trong **5 lượt đầu** của ván (`hint_max_turns`) và chỉ khi `hints_enabled` bật.
- Khi gợi ý đang hiện, đồng hồ lượt chạy chậm lại ×0,3 (người chơi mới: ×0,55) để có thời gian làm theo.

Chi tiết xem [hints.md](hints.md).

---

## 13. Tiến trình người chơi

### XP và cấp độ
- Mỗi ván: `XP = 20 + điểm ÷ 10` (chia nguyên).
- Mỗi cấp cần **250 XP** (`cấp = XP ÷ 250 + 1`).

### Bảng xếp hạng
- **Cục bộ:** các tab Day, Week, Month theo điểm cao nhất mỗi kỳ.
- **Google Play Games (Android):** nút Global mở bảng xếp hạng chung (tab Day và Week theo kỳ ngày và tuần của Google; tab Month dùng All time vì Google không có kỳ tháng).

### Thành tựu
50 thành tựu chia 9 nhóm. Danh sách đầy đủ, điều kiện và điểm nằm ở [achievements.md](achievements.md). Thành tựu được kiểm tra khi ván kết thúc, và số liệu mỗi ván (`RunStats`) được cộng dồn vào hồ sơ.

### Cá nhân hoá
- 4 theme: Candy, Mint, Night, Sunny.
- 25 ngôn ngữ.
- Chọn mascot.

---

## 14. Quảng cáo và Retry

- **Retry** gồm "Play again" ở Game Over và "Restart" ở Pause.
- Khi người chơi đã Retry **từ 5 lần trong 8 giờ gần nhất**, lần Retry kế tiếp hiện **quảng cáo toàn màn hình** rồi mới bắt đầu ván mới.
- Sau mỗi quảng cáo, **45 giây** kế tiếp Retry không hiện quảng cáo. Hết 45 giây mà vẫn trong cửa sổ 8 giờ thì lần Retry nào cũng hiện lại.
- **Banner** ở đáy màn hình chỉ hiện ở Main menu và màn chơi.
- Người đã mua **Remove Ads** không thấy banner lẫn quảng cáo xen kẽ.
- Nếu quảng cáo chưa tải xong, game bỏ qua và không chặn người chơi.

Chi tiết cấu hình: `addons/README_ADMOB.md`, luật: `scripts/models/AdPolicy.gd`.

---

## 15. Bảng tham số cân bằng

Tất cả nằm trong `GameConfig` (`data/config/game_config.tres`). Các tham số chính:

| Nhóm | Tham số | Mặc định |
|---|---|---|
| Thời gian | `t0` / `t_min` / `decay` | 13,5 s / 6,8 s / 0,99 |
| | `max_time_cap_mult` | 1,35 |
| | `perfect_sec_per_block` | 0,35 s |
| | `aim_coyote_sec` | 0,4 s |
| Điểm | thưởng đường 4 / 5 ô | 250 / 400 |
| | `line_clear_min` | 4 |
| | `score_perfect_per_block` | 30 |
| Streak | `streak_step` / `streak_cap` | 0,15 / 10 |
| Revive | `revive_max_per_run` | 1 |
| | `revive_countdown_sec` | 3 s |
| | `revive_core_max_black` | 1 |
| Cử chỉ | tap tối đa | 10 dp, 250 ms |
| | khóa hướng / tỉ lệ trục | 12 dp / 1,5 |
| | bước xoay | 46 dp |
| | bắn / Quick Fire | 24 dp / 40 dp |
| Gợi ý | `hint_max_turns` | 5 |
| | `hint_time_scale` / `hint_beginner_time_scale` | 0,3 / 0,55 |

Khi thay đổi luật, nhớ cập nhật tài liệu này cùng test trong `tests/unit/systems`.
