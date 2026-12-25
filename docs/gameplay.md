# Color Fever — Tài liệu Gameplay (bản luật mới, nhánh `new-feature`)

Tài liệu này mô tả luật chơi **sau khi áp dụng các thay đổi tăng thử thách**, đã được cài trong nhánh `new-feature`. Các phần đánh dấu **(MỚI)** hoặc **(ĐỔI)** khác với luật đang chạy trong code. Phần không đánh dấu giữ nguyên.

Các con số là giá trị khởi đầu trong `GameConfig` (`data/config/game_config.tres`) và cần chỉnh sau khi chơi thử.

Tài liệu liên quan: [blocks.md](blocks.md), [hints.md](hints.md), [achievements.md](achievements.md), [ARCHITECTURE.md](ARCHITECTURE.md).

## Tóm tắt thay đổi so với bản trước

1. **Thanh 10 đoạn màu là thanh Rotation** (không còn là thanh thời gian). Mỗi nấc xoay trừ 1 đoạn, dùng chung cho 4 Slot, **không tự nạp theo lượt**: Rotation chỉ tăng khi bắn **phá vỡ khối** (+1 đoạn cho mỗi khối bị phá, tối đa +3 mỗi cú bắn, tối đa 10 đoạn) và luôn được đảm bảo tối thiểu 1 đoạn sau mỗi cú bắn được chấp nhận.
2. **Đồng hồ lượt giữ nguyên luật**, chỉ đổi hiển thị thành số đếm ngược ở góc phải (giao diện do bạn làm).
3. **Khối Trắng hiếm hơn** ở mọi giai đoạn.
4. **Lock cell** trên thanh: không được vòng qua mép khi xoay.
5. **Board spawn**: khối tự xuất hiện, báo trước 1 lượt, tự xoá nếu tạo dãy (có cộng streak).
6. DEADLOCK tính theo điểm Rotation và lock. Revive nạp lại Rotation và dọn ô báo trước.

---

7. **(MỚI) Luật xếp tầng (stacking):** Cam, Tím, Lục không còn là màu pha mà là **màu cơ bản độc lập**. Khối "pha" nay là **stack hai màu bất kỳ** của bảng màu giai đoạn. Xoá hàng/cột theo **lớp màu**, và có thưởng **xoá sạch board**.

---

## 1. Mục tiêu

Người chơi bắn các **thanh khối** từ 4 cạnh vào **bàn 5×5** để phá khối, bóc lớp màu và xếp thành hàng/cột cùng màu. Ván kết thúc khi **hết giờ** hoặc **bí nước đi**. Mục tiêu là đạt điểm cao nhất và giữ chuỗi trúng liên tiếp (streak) để nhân điểm.

---

## 2. Thành phần trên màn hình

| Thành phần | Mô tả |
|---|---|
| **Board** | Lưới 5×5 (25 ô). |
| **4 Slot** | Ô đỗ ở 4 cạnh: TOP, RIGHT, BOTTOM, LEFT. Mỗi Slot chứa tối đa 1 thanh. |
| **Dock** | Nơi chứa **Incoming Bar** (thanh sắp dùng). |
| **Thanh (Bar)** | Dãy 5 ô, mỗi ô tương ứng 1 làn (lane) bắn vào board. Ô có thể trống hoặc là **lock cell (MỚI)**. |
| **Thanh Rotation (ĐỔI)** | Thanh 10 đoạn màu. Mỗi đoạn là 1 nấc xoay còn lại, dùng chung cho cả 4 Slot. |
| **Đồng hồ lượt (ĐỔI)** | Số đếm ngược giây còn lại của lượt, đặt ở góc phải. |
| **Ô báo trước spawn (MỚI)** | Ô trên board hiện mờ màu khối sẽ xuất hiện ở lượt kế. |
| **Điểm và combo** | Điểm, huy hiệu ×N của hệ số nhân. |

---

## 3. Các loại khối

Mã khối nằm trong `BlockCodes`.

| Mã | Khối | Loại |
|---|---|---|
| 0 | Trống | — |
| 1 | Đỏ (RED) | Cơ bản |
| 2 | Lam (BLUE) | Cơ bản |
| 3 | Tím (PURPLE) | Cơ bản (**ĐỔI**: không còn là Đỏ + Lam) |
| 4 | Vàng (YELLOW) | Cơ bản |
| 5 | Cam (ORANGE) | Cơ bản (**ĐỔI**) |
| 6 | Lục (GREEN) | Cơ bản (**ĐỔI**) |
| 7 | Trắng (WHITE) | Đặc biệt: phá được mọi thứ |
| 8 | Đen (BLACK) | Đặc biệt: vật cản |
| 9 | Lock (LOCK) | Chỉ tồn tại trên thanh, không bao giờ nằm trên board |
| ≥ 33 | **Stack (MỚI)** | Hai màu khác nhau: `make_stack(a, b) = min \| (max << 4)`. Nibble thấp là lớp dưới, nibble cao là lớp trên |

Có tối đa C(6,2) = 15 stack. Stack vẽ thành hai khối khít nhau (khối trên nhô lên `stack_offset` = 12 px).

**Lock cell:** không phải khối. Trong luật bắn, ô Lock được coi là **ô trống**. Lock không tính vào `k`, Perfect Bar, `black_cap`.

---

## 4. Một lượt chơi

Một lượt gồm ba thao tác: **Park → Rotate → Fire**.

### 4.1 Park (đỗ thanh)
Chạm vào một **Slot trống** để đưa Incoming Bar từ Dock vào Slot đó.
- Slot vừa đỗ được chọn (selected).
- **(MỚI)** Lock cell (nếu có) đi theo thanh vào Slot.
- Dock sinh ngay một thanh mới (xem mục 8).
- Đồng hồ lượt bắt đầu chạy ở lần đỗ đầu tiên của ván.
- Chạm vào Slot đã có thanh thì chọn hoặc bỏ chọn nó.

### 4.2 Rotate (xoay thanh) (ĐỔI)
Vuốt dọc theo thanh để xoay vòng: ô `i` chuyển sang ô `i + bước`, ô cuối quay về đầu. Xoay không bắn và đồng thời chọn Slot đó.

Luật mới:
- **Chi phí:** mỗi nấc xoay trừ **1 đoạn** của thanh Rotation (dùng chung cho 4 Slot). Xoay thử ở Slot A rồi đổi sang Slot B vẫn tiếp tục trừ.
- **Hết đoạn (0):** khoá xoay. Vẫn Park, chọn, bắn được.
- **Nạp lại (từ phá khối):** mỗi cú bắn **được chấp nhận** nạp **+1 đoạn cho mỗi khối bị phá (DESTROY)**, tối đa **+3 đoạn mỗi cú bắn**, không vượt quá 10. Không có nạp cố định theo lượt.
- **Cái gì tính là "phá":** chỉ DESTROY (hai khối cùng màu triệt tiêu, hoặc khối Trắng phá). **Không tính** bóc lớp (STRIP), bị chặn (BLOCKED), và khối bị xoá do đường hàng/cột.
- **Sàn tối thiểu:** sau mỗi cú bắn được chấp nhận, Rotation luôn **≥ 1 đoạn** (`rotation_floor_after_shot`), để người chơi không bị kẹt chỉ vì hết Rotation.
- Bắn bị từ chối thì không nạp. Ván mới và Revive bắt đầu ở mức đầy (10).
- **Lock không vòng qua mép:** nếu xoay làm một Lock cell đi từ ô 1 sang ô 5 (hoặc ngược lại) thì nấc xoay đó bị **cấm**. Hướng ngược lại vẫn xoay được. Các khối khác vẫn xoay vòng bình thường quanh Lock.
- **Xoay bị cấm** (do Lock hoặc hết đoạn) **không tốn đoạn**, có phản hồi rung/lắc nhẹ.

Chi phí xoay tối đa của thanh 5 ô:

| Lock trên thanh | Trạng thái tới được | Số nấc tối đa |
|---|---|---|
| Không có | 5 | 2 |
| 1 lock ở ô 3 | 5 | 2 |
| 1 lock ở ô 2 hoặc 4 | 5 | 3 |
| 1 lock ở ô 1 hoặc 5 | 5 | 4 (một chiều) |
| 2 lock cách nhau d ô | 5 − d | — |
| Lock ở cả ô 1 và 5 | 1 | thanh không xoay được |

### 4.3 Fire (bắn)
Vuốt từ thanh vào phía trong bàn. Cả 5 làn của thanh bắn vào board cùng lúc (làn Lock không bắn gì). Kết quả được áp dụng theo thứ tự:
1. Xử lý va chạm từng làn (mục 5).
2. Slot được dọn trống (Lock biến mất cùng thanh).
3. Quét hàng/cột để xoá (mục 6).
4. Tính điểm, cập nhật streak, nạp lại thời gian và **nạp Rotation theo số khối bị phá** (mục 4.2, 9.2).
5. **(MỚI)** Xử lý board spawn (mục 8.2).

**Bắn bị từ chối:** nếu khối đầu tiên của một làn bị chặn ngay ở độ sâu 0 (hàng ngoài cùng đã bị chặn), cú bắn không được áp dụng. Không có gì thay đổi, Slot chỉ được chọn lại, Rotation không nạp lại.

---

## 5. Luật va chạm

Mỗi làn xét khối trên thanh (`a`) với khối đầu tiên nó gặp trên board (`b`) ở độ sâu `k`, theo `LaneRules.resolve`. Xét theo thứ tự:

| Điều kiện | Kết quả |
|---|---|
| `a` hoặc `b` là **Trắng** | **DESTROY** |
| `a` hoặc `b` là **Đen** | **BLOCKED** |
| `a == b` | **DESTROY**: cả hai biến mất |
| Có **màu chung**: màu chung bị phá ở **cả hai phía** | Chỉ một phía còn phần dư: **STRIP**, phần dư nằm ở ô `k`. Cả hai phía còn phần dư (stack gặp stack chung đúng một màu): **SPLIT** |
| Không có màu chung | **BLOCKED** |

**SPLIT:** phần dư của `b` ở lại ô `k`, phần dư của `a` đặt vào ô `k − 1`. Nếu `k == 0` thì cả cú bắn làn đó bị từ chối (ghost preview báo cảnh báo).

Vị trí khối sau va chạm (`FireResolver`): làn trống thì dừng ở ô cuối; BLOCKED ở `k > 0` dừng ở `k − 1`; DESTROY làm ô mục tiêu trống; STRIP đổi ô mục tiêu thành phần dư.

Ô báo trước spawn là ô trống đối với `FireResolver`.

### Ví dụ
| Bắn | Gặp | Kết quả |
|---|---|---|
| Đỏ | Stack Đỏ + Vàng | Ô thành **Vàng** (STRIP) |
| Stack Đỏ + Lam | Lam | Phần dư **Đỏ** ở ô bị bắn (STRIP, phía bắn còn dư) |
| Stack Đỏ + Lam | Stack Đỏ + Vàng | Ô `k` thành **Vàng**, ô `k − 1` thành **Lam** (SPLIT) |
| Stack Đỏ + Lam | Stack Đỏ + Lam | **DESTROY** |
| Đỏ | Lam | **BLOCKED** |

> Thành tựu nhóm "Trộn màu" tính theo lớp màu đã bóc (`strips[màu]`), mỗi màu chung một lần, đếm theo từng cú bắn.

---

## 6. Xoá hàng và cột theo lớp màu (ĐỔI)

Sau mỗi lần bắn và mỗi lần spawn, `LineClear.scan` quét với từng màu:
- Một **dãy ≥ 4 ô liền kề** trong hàng/cột mà **mọi ô đều chứa màu đó** (khối cơ bản màu đó hoặc stack có lớp màu đó) → **lớp màu đó bị gỡ khỏi mọi ô trong dãy** (`LineClear.apply`). Khối cơ bản thành trống, stack còn lại lớp kia.
- Trắng và Đen **chặn** dãy.
- Quét **một lần**, không dây chuyền.
- Mỗi dãy là một "đường": +250 (4 ô), +400 (5 ô), nhân hệ số streak.

### 6.1 Xoá sạch board (MỚI)
Khi board không còn gì ngoài khối Đen (sau bắn hoặc sau spawn): **+400 điểm** (nhân hệ số), **streak +2**, hiện hiệu ứng ăn mừng, rồi đặt **4 khối cơ bản ngẫu nhiên** của bảng màu giai đoạn. Ưu tiên 4 ô giữa, rồi lõi 3×3, rồi ô trống bất kỳ. Khối Đen giữ nguyên.

---

## 7. Tính điểm

### 7.1 Điểm mỗi va chạm

| Va chạm | Điểm |
|---|---|
| Hai khối cơ bản giống nhau | 20 |
| Va chạm còn phần dư (STRIP / SPLIT) | 25 |
| Hai stack giống nhau | 40 |
| Trắng phá khối cơ bản | 20 |
| Trắng phá stack | 30 |
| Trắng phá Đen | 50 |
| Trắng gặp Trắng | 20 |

### 7.2 Thưởng thêm
- **Xoá hàng/cột (theo lớp màu):** +250 cho dãy 4 ô, +400 cho dãy 5 ô.
- **Xoá sạch board:** +400 và streak +2 (mục 6.1).
- **Perfect Bar:** mọi khối màu trên thanh đều phá hoặc bóc thành công (`FireResult.is_perfect()`). Thưởng **+30 điểm mỗi khối màu** và **+0,35 giây mỗi khối màu**. Lock cell không tính.

### 7.3 Streak và hệ số nhân
- Cú bắn có điểm (trúng ít nhất một khối hoặc xoá được đường) thì **streak +1**.
- Cú bắn không trúng và không xoá gì thì **streak về 0**.
- Hệ số nhân: `1 + 0,15 × min(streak, 10)`. Tối đa **×2,5** khi streak đạt 10.
- Điểm một lượt = `round((điểm va chạm + thưởng đường + thưởng Perfect) × hệ số nhân)`.

### 7.4 Đường do spawn tự xoá (MỚI)
Khi một khối spawn tạo thành dãy 4-5 ô, dãy đó bị xoá ngay (mục 8.2):
- Cộng thưởng đường như bình thường (+250 / +400).
- **Streak +1**, tính **sau khi** streak của cú bắn đó đã cập nhật. Ví dụ: bắn trượt (streak về 0) rồi spawn xoá được đường thì streak thành 1.
- Điểm = `round(thưởng đường × hệ số nhân sau khi cập nhật streak)`.
- Đường spawn **không** tính vào các thành tựu hàng/cột thường (`lines_*`), mà tính vào bộ đếm riêng (mục 13).

---

## 8. Sinh thanh, độ khó và board spawn

### 8.1 Sinh thanh (ĐỔI)

`BarGenerator.generate` sinh thanh theo **giai đoạn** (`StageDefinition`), chọn theo số lượt đã bắn (`fire_turn`).

Thứ tự sinh một thanh:
1. Quyết định thanh có Lock không (xác suất `lock_chance`), rồi chọn số Lock `L` (`lock_count_weights`), vị trí Lock ngẫu nhiên.
2. Chọn `k` (`k_low` với xác suất `k_low_weight`%, ngược lại `k_high`), rồi **`k = min(k, 5 − L)`, tối thiểu 1**.
3. Đặt `k` khối ở các làn còn lại, mỗi khối bốc theo trọng số Cơ bản / Pha / Trắng / Đen.
4. Khối Đen chỉ được sinh nếu số khối Đen đang có (trên board, Slot, Dock) còn dưới `black_cap`.
5. Luôn đảm bảo ≥ 1 khối màu trên thanh.

| Giai đoạn | Đến lượt | k (thấp / cao) | % chọn k thấp | Cơ bản | Stack | Trắng | Đen | Trần Đen | Số màu cơ bản |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 10 | 1 / 2 | 55 | 97 | 0 | 3 | 0 | 0 | 3 |
| 2 | 25 | 2 / 3 | 55 | 78 | 12 | 3 | 7 (không dùng) | **0** | 3 |
| 3 | 50 | 3 / 4 | 55 | 65 | 20 | 2 | 13 | **2** | 4 |
| 4 | 80 | 4 / 5 | 70 | 58 | 24 | 2 | 16 | **4** | 5 |
| 5 | không giới hạn | 4 / 5 | 40 | 53 | 26 | 2 | 19 | **5** | 6 |

Bảng màu mở rộng theo `BlockCodes.COLOR_ORDER` = Đỏ, Lam, Vàng, Cam, Lục, Tím (`StageDefinition.color_count` màu đầu). Stack là hai màu khác nhau bất kỳ trong bảng màu giai đoạn (`BarGenerator.random_stack`).

Áp lực thêm theo giai đoạn (MỚI):

| Giai đoạn | Rotation tối đa | Thanh có Lock | Số Lock (1 / 2 / 3) | Spawn mỗi N lượt | Số khối spawn |
|---|---|---|---|---|---|
| 1 | 10 | 0% | — | không | 0 |
| 2 | 10 | 0% | — | 5 | 1 |
| 3 | 10 | 30% | 100 / 0 / 0 | 4 | 1 |
| 4 | 10 | 50% | 85 / 15 / 0 | 3 | 1 |
| 5 | 10 | 60% | 70 / 25 / 5 | 3 | 1 (60%) hoặc 2 (40%) |

Rotation tối đa cố định **10 đoạn** ở mọi giai đoạn. Với luật nạp từ phá khối, mức tối đa có ảnh hưởng (6 đoạn khó hơn 10 đoạn một chút trong mô phỏng), nên giữ 10 để khớp thanh 10 đoạn hiện tại.

Khối Trắng chỉ còn 2-3% vì khi board tự sinh khối, Trắng là van xả cuối cùng. Không nên giảm thấp hơn 2%.

### 8.2 Board spawn (MỚI)

Từ giai đoạn 2, hệ thống tự đặt khối lên board, **báo trước 1 lượt**.

**Chu kỳ** (với N là "spawn mỗi N lượt" của giai đoạn hiện tại, `t` là số lượt bắn được chấp nhận):
- Cuối lượt có `t mod N = N − 1`: chọn ô và màu, hiện **ô báo trước** (khối mờ màu sắp xuất hiện).
- Cuối lượt có `t mod N = 0`: **spawn** các khối đã báo trước.

**Thứ tự cuối mỗi cú bắn được chấp nhận:**
1. Áp kết quả bắn và quét đường (mục 4.3 bước 1-3).
2. Nếu lượt này là lượt spawn: đặt khối vào các ô báo trước. Ô nào **đã có khối** (người chơi bắn đáp vào) thì **bỏ qua**, không thay thế.
3. `LineClear.scan` lần nữa: dãy do spawn tạo ra bị xoá, tính điểm theo mục 7.4.
4. Nếu lượt kế là lượt báo trước: chọn ô và hiện ô báo trước mới.

**Quy tắc chọn ô và khối:**
- Chỉ chọn **ô trống** (không phải ô báo trước khác).
- Không báo trước khi board đã có từ **20/25 ô** trở lên. Khi spawn mà board ≥ 20 ô thì bỏ qua lượt spawn đó.
- Màu ngẫu nhiên trong bảng màu giai đoạn. Giai đoạn 2-3: chỉ khối cơ bản. Giai đoạn 4-5: 80% cơ bản, 20% stack.
- Không spawn khối Trắng. Khối Đen: chỉ ở giai đoạn 5, 10%, và phải còn dưới `black_cap`.
- Ô báo trước vẫn là ô trống đối với `FireResolver`. Bắn đáp vào đó là cách người chơi **chủ động chặn spawn**.
- Nếu một ô báo trước bị phá/lấp trước lượt spawn thì chọn lại không cần thiết: ô đó chỉ bị bỏ qua.

**Ván mới:** `GameStateFactory.new_run`: board đặt sẵn một cụm **2×2 ở giữa** (các ô 6, 7, 11, 12), mỗi ô là một màu cơ bản ngẫu nhiên trong bảng màu giai đoạn 1 (3 màu). Các Slot trống, Dock có sẵn thanh đầu tiên, đồng hồ chưa chạy, Rotation đầy, chưa có ô báo trước.

---

## 9. Đồng hồ lượt và thanh Rotation

### 9.1 Đồng hồ lượt (luật giữ nguyên, ĐỔI hiển thị)
- Thời gian của lượt thứ `n`: `T(n) = max(6,8 s, 13,5 s × 0,99^n)`. Ban đầu 13,5 giây, giảm dần và chạm đáy 6,8 giây.
- Sau mỗi cú bắn, thời gian được nạp lại: `min(1,35 × T, T + thưởng)`, với thưởng chủ yếu từ Perfect Bar.
- Hết giờ là **TIME_UP**.
- **Coyote Time:** nếu hết giờ đúng lúc người chơi đang ngắm, game cho thêm **0,4 giây** ân hạn. Hủy ngắm hoặc bị từ chối bắn trong lúc này thì ván kết thúc.
- **Hiển thị (ĐỔI):** số giây đếm ngược ở góc phải, đập nhịp và là vòng tròn cạn dần (`TimeDial`), chuyển đỏ và rung khi còn ≤ 3 giây.

### 9.2 Thanh Rotation (MỚI)
- Thanh 10 đoạn màu (thay cho thanh thời gian cũ). Mỗi nấc xoay hợp lệ trừ 1 đoạn.
- Dùng chung cho 4 Slot.
- Nạp **+1 đoạn cho mỗi khối bị phá** (DESTROY) trong cú bắn, tối đa +3 mỗi cú bắn và tối đa 10 đoạn. Không nạp theo lượt.
- Sau mỗi cú bắn được chấp nhận, Rotation luôn ít nhất 1 đoạn.
- Người bắn chính xác (phá nhiều khối) có nhiều đoạn xoay hơn. Bắn trượt hoặc chỉ bóc lớp thì không được nạp thêm.
- Khi đoạn cuối cạn, hiệu ứng cảnh báo (tái dùng `drain` / `warn` của `TimeSegment`).

---

## 10. Kết thúc ván

| Lý do | Điều kiện |
|---|---|
| **TIME_UP** | Hết giờ lượt (sau Coyote Time nếu có). |
| **DEADLOCK (ĐỔI)** | Cả 4 Slot đều đầy và **không Slot nào bắn được** ở bất kỳ trạng thái xoay nào còn tới được. |

**Trạng thái xoay còn tới được (MỚI):** một trạng thái xoay của thanh là tới được nếu số nấc tối thiểu để đến đó (có tính hướng cấm do Lock) **không vượt quá số đoạn Rotation còn lại**. Bắn "được" nghĩa là không bị từ chối (mục 4.3).

Hệ quả: nếu Rotation về 0 giữa lượt và mọi thanh đều bắn bị từ chối ở trạng thái hiện tại thì ván kết thúc **ngay**, không đợi hết giờ (vì Rotation chỉ nạp lại sau khi bắn). Nhờ sàn tối thiểu 1 đoạn sau mỗi cú bắn được chấp nhận, trường hợp này chỉ xảy ra khi người chơi tự dùng hết đoạn trong lượt.

Khi kết thúc, popup Game Over hiện ra với điểm và nút Play again. Điểm được ghi vào hồ sơ, bảng xếp hạng, thành tựu và (trên Android) gửi lên Google Play Games.

### Hồi sinh (Revive)
- Tối đa **1 lần mỗi ván**, hiện tại miễn phí (chưa gắn quảng cáo thưởng).
- Điểm được giữ, **streak về 0**, đồng hồ được nạp lại, **Rotation được nạp đầy (MỚI)**, **ô báo trước spawn bị dọn (MỚI)**, và có đếm ngược **3-2-1** (3 giây) trước khi đồng hồ chạy tiếp.
- Nếu thua do **DEADLOCK**, game **quét viền**: xoá 16 ô ngoài cùng, giữ lõi 3×3 ở giữa, và lõi chỉ được giữ lại tối đa **1 khối Đen**. Các thanh đang ở Slot giữ nguyên (kể cả Lock).

---

## 11. Điều khiển và cử chỉ

| Cử chỉ | Ngưỡng | Tác dụng |
|---|---|---|
| **Chạm (tap)** | Di chuyển ≤ 10 dp, ≤ 250 ms | Slot trống: Park. Slot có thanh: chọn hoặc bỏ chọn. |
| **Vuốt dọc thanh** | Mỗi bước 46 dp | Xoay thanh (tốn 1 đoạn Rotation). Mỗi sự kiện chỉ xoay tối đa 1 ô, cần kéo đủ 0,8 bước mới sang ô kế. **Bị cấm khi hết đoạn hoặc Lock chạm mép: rung/lắc, không tốn đoạn.** |
| **Kéo từ Slot vào board** | Khóa hướng sau 12 dp | Ngắm. Hiện **Ghost Preview** (bóng xem trước kết quả). Làn Lock không có đường bắn. |
| **Thả tay khi đang ngắm** | Kéo vào trong ≥ 24 dp | Bắn. Thả khi chưa đủ ngưỡng thì hủy. |
| **Quick Fire** | Kéo ≥ 40 dp vào trong board | Bắn ngay khi vừa đủ ngưỡng. |

Ghost Preview tắt khi kéo ngược lại dưới ngưỡng cộng độ trễ 8 dp, để không nhấp nháy quanh ngưỡng.

---

## 12. Gợi ý (Hint)

Người chơi mới được chỉ dẫn bằng **bàn tay hoạt hình**, theo thứ tự:
1. **PARK**: chạm vào Slot trống.
2. **ROTATE**: vuốt dọc thanh.
3. **FIRE**: vuốt từ thanh vào board.

Quy tắc (`HintRules`, `HintDirector`):
- Hiện sau khi người chơi **không thao tác** khoảng 1/3 thời gian lượt. Gợi ý nối tiếp hiện sau khoảng 0,2 lượt.
- Chỉ trong **5 lượt đầu** của ván (`hint_max_turns`) và chỉ khi `hints_enabled` bật.
- Khi gợi ý đang hiện, đồng hồ lượt chạy chậm ×0,3 (người chơi mới: ×0,55).
- **(MỚI)** Hint ROTATE chỉ hiện khi Rotation > 0 và có trạng thái xoay hợp lệ giúp bắn được. Không gợi ý hướng xoay bị Lock cấm. Điều kiện "thanh chưa bắn được ngay thì chỉ xoay" xét theo các trạng thái tới được (mục 10).
- Lock cell và ô báo trước spawn là cơ chế mới ở giai đoạn 2-3 trở đi, nằm ngoài 5 lượt hint đầu. Cần tooltip hoặc hint một lần khi xuất hiện lần đầu (tuỳ bạn quyết khi làm giao diện).

Chi tiết xem [hints.md](hints.md).

---

## 13. Tiến trình người chơi

### XP và cấp độ
- Mỗi ván: `XP = 20 + điểm ÷ 10` (chia nguyên).
- Mỗi cấp cần **250 XP** (`cấp = XP ÷ 250 + 1`).

### Bảng xếp hạng
- **Cục bộ:** các tab Day, Week, Month theo điểm cao nhất mỗi kỳ.
- **Google Play Games (Android):** nút Global mở bảng xếp hạng chung (tab Day và Week theo kỳ của Google; tab Month dùng All time).

### Thành tựu
50 thành tựu chia 9 nhóm ([achievements.md](achievements.md)). Thành tựu được kiểm tra khi ván kết thúc.

**Đề xuất thành tựu mới cho đường spawn (MỚI, chờ bạn duyệt):**

| ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Điểm |
|---|---|---|---|---|---|---|
| `spawn_line` | Foresight | Nhìn xa trông rộng | Let a spawned block complete a line. | 1 đường bị xoá do spawn | Thường | 15 |
| `spawn_lines_25` | Master Planner | Bậc thầy bố trí | Complete 25 lines with spawned blocks. | Tổng 25 đường do spawn | Tăng dần (25 bước) | 25 |

Thêm 40 điểm thì tổng là **950**, vẫn dưới trần 1.000 của Google Play (còn 8 chỗ trống trong 70 thành tựu tối đa). Cần thêm bộ đếm `spawn_lines_total` trong `PlayerProfile` và `spawn_lines` trong `RunStats`.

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
| **Xoá sạch board (MỚI)** | `board_clear_bonus` / `board_clear_streak` / `board_clear_count` | 400 / 2 / 4 |
| **Màu (MỚI)** | `StageDefinition.color_count` | 3 / 3 / 4 / 5 / 6 |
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
| **Rotation (MỚI)** | `rotation_max` / `rotation_segments` (hiển thị) | 10 / 10 |
| | `rotation_refill_per_shot` | 0 (không nạp cố định theo lượt) |
| | `rotation_refill_per_destroyed_block` | 1 |
| | `rotation_refill_cap_per_shot` | 3 |
| | `rotation_floor_after_shot` | 1 |
| | `rotation_cost_per_step` | 1 |
| **Lock (MỚI)** | `lock_chance` theo giai đoạn | 0 / 0 / 30 / 50 / 60 (%) |
| | `lock_count_weights` | xem mục 8.1 |
| **Spawn (MỚI)** | `spawn_every_n_turns` theo giai đoạn | — / 5 / 4 / 3 / 3 |
| | `spawn_count` | 1 (giai đoạn 5: 1 hoặc 2) |
| | `spawn_board_max_occupied` | 20 |
| | `spawn_mixed_chance` (giai đoạn 4-5) | 20% |
| | `spawn_black_chance` (giai đoạn 5) | 10% |

Khi thay đổi luật, nhớ cập nhật tài liệu này cùng test trong `tests/unit/systems`.

---

## 16. Các điểm cần kiểm chứng khi chơi thử

- Rotation nạp +1 mỗi khối bị phá (trần +3 mỗi cú, sàn 1 đoạn): mô phỏng cho chỉ số khó khoảng 122 (bot Smart) và 135 (bot Casual) so với luật cũ = 100. Có quá chật cho người chơi chưa quen, đặc biệt khi Lock ở mép cần tới 4 nấc không? Nếu chật, nâng sàn lên 2 (chỉ số khó giảm còn 120 / 120). Nếu quá dễ, bỏ sàn (124 / 150) nhưng sẽ có ván thua chỉ vì hết Rotation.
- Luật "nạp +1 mỗi lượt cộng thưởng +1 khi phá ≥ 1 khối" đã được thử và bị loại: Rotation gần như không bao giờ cạn nên không còn là ràng buộc (chỉ số khó 118, bằng luật nạp đầy).
- Số giây mỗi lượt thực tế của người chơi: nếu trung bình gần 7 giây thì đồng hồ lượt (6,8-13,5 giây) mới là thứ kết thúc ván, xem `simulation-report-v6.md` mục E.
- Khối Trắng 2-3% có đủ làm "van xả" khi board bị spawn đầy?
- Spawn mỗi 3 lượt ở giai đoạn 4-5 cộng với Lock và Đen có đẩy DEADLOCK lên quá sớm không?
- Streak +1 từ đường spawn có làm hệ số nhân dễ đạt trần ×2,5 không?

---

## 17. Trạng thái triển khai (nhánh `new-feature`)

Đã cài trong code:
- **Rotation:** `GameState.rotation_left`, `GameConfig.rotation_*`, `GameActions.rotate` (trả về số nấc đã xoay, phát `rotate_denied` khi bị cấm). Thanh 10 đoạn trên HUD hiển thị Rotation, số đoạn cố định tối đa 10.
- **Nạp Rotation theo khối bị phá:** `FireResult.destroyed` (chỉ DESTROY, không tính STRIP, BLOCKED hay khối xoá do đường), `GameActions._rotation_refill` (+1 mỗi khối, trần +3 mỗi cú bắn), `GameState.ensure_rotation_floor` (sàn 1 đoạn sau mỗi cú bắn được chấp nhận). Tham số: `rotation_refill_per_shot` (0), `rotation_refill_per_destroyed_block` (1), `rotation_refill_cap_per_shot` (3), `rotation_floor_after_shot` (1).
- **Đồng hồ lượt:** số giây đếm ngược ở góc phải trên của HUD (`TimeChip`), là vòng tròn cạn dần (`TimeDial`), chuyển đỏ và rung khi còn ≤ 3 giây.
- **Lock:** `BlockCodes.LOCK = 9`, `RotationRules` (không vòng qua mép, các trạng thái tới được), `BarGenerator` sinh Lock theo `StageDefinition.lock_*`, ô Lock vẽ bằng `slot_lock.svg`.
- **Board spawn:** `SpawnRules`, `SpawnPlan`, `GameActions._process_spawn`, tín hiệu `spawned`. Ô báo trước hiện bằng khối mờ (Ghost kiểu LANDING).
- **Khối Trắng hiếm hơn**, `StageDefinition` và `game_config.tres` đã cập nhật theo bảng mục 8.1.
- **DEADLOCK** theo các trạng thái xoay tới được, **Revive** nạp đầy Rotation và dọn ô báo trước.
- **Hint ROTATE** chỉ hiện khi còn Rotation và có trạng thái xoay tới được.

Chưa làm:
- Hai thành tựu `spawn_line`, `spawn_lines_25` (mục 13, chờ duyệt). Đã có sẵn bộ đếm `RunStats.spawn_lines` và `GameState.spawn_lines`.
- Hướng vuốt của hint ROTATE chưa đổi theo Lock (animation tay vẫn cố định).
- Hiệu ứng đập nhịp của số đồng hồ khi ≤ 3 giây, animation khối spawn xuất hiện, tooltip lần đầu cho Lock và ô báo trước.
