# 50 thành tựu cho Color Fever

Danh sách để tạo trên **Google Play Console > Play Games Services > Achievements** và nối vào game qua `PlayGamesIds.gd` / `AchievementManager`. Tên và mô tả viết tiếng Anh vì đây là bản gốc đưa lên Console (Console cho dịch sang các ngôn ngữ khác); cột "Điều kiện" là ghi chú nội bộ cho lập trình.

## Quy tắc của Google Play cần nhớ

- Mỗi game tối đa 70 thành tựu; **tổng điểm tối đa 1.000**, mỗi thành tựu 5–200 điểm (bội số của 5). Danh sách này dùng **910 điểm**.
- Tên tối đa 100 ký tự, mô tả tối đa 500 ký tự, icon 512×512 (mỗi thành tựu một icon; có thể dùng chung theo nhóm).
- Thành tựu **ẩn** (cột Ẩn = Có) chỉ lộ tên và mô tả sau khi mở; dùng cho bất ngờ hoặc mốc rất khó.
- Thành tựu **tăng dần** cần khai báo số bước ở Console, rồi game gọi `increment_achievement(id, số)`. Thành tựu thường chỉ gọi `unlock_achievement(id)`.
- Sau khi tạo, dán ID dạng `CgkI...` vào `PlayGamesIds.ACHIEVEMENTS`, khoá là cột **ID nội bộ**.

## Tổng quan

| Nhóm | Số thành tựu | Điểm |
|---|---|---|
| Khởi đầu | 6 | 30 |
| Điểm trong một ván | 7 | 200 |
| Combo và bắn chuẩn | 6 | 105 |
| Hàng và cột | 6 | 110 |
| Trộn màu | 6 | 70 |
| Số ván và tổng điểm | 4 | 95 |
| Kỹ năng và sinh tồn | 5 | 75 |
| Thói quen và cấp độ | 6 | 115 |
| Cá nhân hoá và xếp hạng | 4 | 110 |
| **Tổng** | **50** | **910** |

- Thành tựu ẩn: 7. Thành tựu tăng dần: 9.
- **Có sẵn dữ liệu** để mở ngay (27): game đang theo dõi điểm, combo, số hàng xoá một ván, số ván, tổng điểm, XP/cấp, ngày đã chơi, mascot, ngôn ngữ.
- **Cần thêm bộ đếm** (23): các sự kiện chưa được ghi lại (trộn màu, bắn hoàn hảo, đổi theme, thời gian sống, hồi sinh...). Xem phần cuối.

## Khởi đầu

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `first_game` | First Spark | Tia lửa đầu tiên | Finish your first game. | Kết thúc 1 ván | Thường |  | 5 | Có sẵn |
| 2 | `first_pickup` | Lucky Find | May mắn | Pick up your first item. | Nhặt vật phẩm đầu tiên (đã có trong game) | Thường |  | 5 | Có sẵn |
| 3 | `first_rotate` | Spin Doctor | Bác sĩ xoay | Rotate a slot bar for the first time. | Xoay thanh ở Slot lần đầu | Thường |  | 5 | Cần thêm bộ đếm |
| 4 | `first_fire` | Fire! | Khai hoả | Fire a bar into the board for the first time. | Bắn thanh vào Board lần đầu | Thường |  | 5 | Cần thêm bộ đếm |
| 5 | `first_line` | Line Up! | Thẳng hàng | Clear your first line. | Xoá 1 hàng/cột lần đầu | Thường |  | 5 | Cần thêm bộ đếm |
| 6 | `first_mix` | Color Chemist | Nhà hoá học màu | Peel a mixed block for the first time. | Bóc lớp khối pha lần đầu | Thường |  | 5 | Cần thêm bộ đếm |

## Điểm trong một ván

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 7 | `score_1000` | Warming Up | Khởi động | Score 1,000 points in one game. | Điểm 1 ván ≥ 1.000 (đã có trong game) | Thường |  | 5 | Có sẵn |
| 8 | `score_5000` | Getting Good | Vào guồng | Score 5,000 points in one game. | Điểm 1 ván ≥ 5.000 (đã có trong game) | Thường |  | 10 | Có sẵn |
| 9 | `score_10000` | Five Digits | Năm chữ số | Score 10,000 points in one game. | Điểm 1 ván ≥ 10.000 | Thường |  | 15 | Có sẵn |
| 10 | `score_25000` | High Roller | Tay chơi lớn | Score 25,000 points in one game. | Điểm 1 ván ≥ 25.000 | Thường |  | 20 | Có sẵn |
| 11 | `score_50000` | Fever Pitch | Sốt cao | Score 50,000 points in one game. | Điểm 1 ván ≥ 50.000 | Thường |  | 30 | Có sẵn |
| 12 | `score_100000` | Six Figures | Sáu chữ số | Score 100,000 points in one game. | Điểm 1 ván ≥ 100.000 | Thường |  | 50 | Có sẵn |
| 13 | `score_250000` | Color Fever Legend | Huyền thoại Color Fever | Score 250,000 points in one game. | Điểm 1 ván ≥ 250.000 | Thường | Có | 70 | Có sẵn |

## Combo và bắn chuẩn

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 14 | `combo_3` | Hat Trick | Hat-trick | Reach a x3 combo. | Combo ≥ 3 trong 1 ván | Thường |  | 5 | Có sẵn |
| 15 | `combo_5` | On Fire | Cháy rực | Reach a x5 combo. | Combo ≥ 5 (đã có trong game) | Thường |  | 10 | Có sẵn |
| 16 | `combo_8` | Unstoppable | Không thể cản | Reach a x8 combo. | Combo ≥ 8 | Thường |  | 15 | Có sẵn |
| 17 | `combo_12` | Combo Maniac | Cuồng combo | Reach a x12 combo. | Combo ≥ 12 | Thường |  | 25 | Có sẵn |
| 18 | `combo_20` | Combo God | Thần combo | Reach a x20 combo. | Combo ≥ 20 | Thường | Có | 40 | Có sẵn |
| 19 | `perfect_10` | Sharpshooter | Xạ thủ | Land 10 perfect shots in total. | Tổng 10 phát bắn hoàn hảo (FireResult.is_perfect) | Tăng dần (10 bước) |  | 10 | Cần thêm bộ đếm |

## Hàng và cột

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 20 | `lines_one_game_5` | Tidy Up | Dọn gọn | Clear 5 lines in one game. | Xoá ≥ 5 hàng/cột trong 1 ván | Thường |  | 5 | Có sẵn |
| 21 | `lines_one_game_15` | Line Dancer | Vũ công hàng | Clear 15 lines in one game. | Xoá ≥ 15 hàng/cột trong 1 ván | Thường |  | 15 | Có sẵn |
| 22 | `lines_double` | Two for One | Một được hai | Clear 2 lines with a single shot. | 1 phát bắn xoá ≥ 2 đường | Thường |  | 10 | Cần thêm bộ đếm |
| 23 | `lines_triple` | Triple Threat | Bộ ba | Clear 3 lines with a single shot. | 1 phát bắn xoá ≥ 3 đường | Thường |  | 20 | Cần thêm bộ đếm |
| 24 | `lines_quad` | Grand Slam | Cú đại thắng | Clear 4 or more lines with a single shot. | 1 phát bắn xoá ≥ 4 đường | Thường | Có | 35 | Cần thêm bộ đếm |
| 25 | `lines_total_500` | Line Collector | Nhà sưu tầm hàng | Clear 500 lines in total. | Tổng 500 hàng/cột đã xoá | Tăng dần (500 bước) |  | 25 | Cần thêm bộ đếm |

## Trộn màu

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 26 | `mix_orange` | Sunset | Hoàng hôn | Peel an orange block by hitting it with red or yellow. | Bóc lớp một khối cam (bắn đỏ hoặc vàng trúng khối cam) | Thường |  | 5 | Cần thêm bộ đếm |
| 27 | `mix_green` | Fresh Leaf | Lá xanh | Peel a green block by hitting it with yellow or blue. | Bóc lớp một khối lục (bắn vàng hoặc lam trúng khối lục) | Thường |  | 5 | Cần thêm bộ đếm |
| 28 | `mix_purple` | Royal Touch | Chạm hoàng gia | Peel a purple block by hitting it with red or blue. | Bóc lớp một khối tím (bắn đỏ hoặc lam trúng khối tím) | Thường |  | 5 | Cần thêm bộ đếm |
| 29 | `mix_all_one_game` | Full Palette | Đủ bảng màu | Peel an orange, a green and a purple block in one game. | Bóc lớp đủ cam, lục, tím trong 1 ván | Thường |  | 15 | Cần thêm bộ đếm |
| 30 | `mix_total_100` | Apprentice Mixer | Học việc pha màu | Peel 100 mixed blocks. | Tổng 100 lần bóc lớp khối pha | Tăng dần (100 bước) |  | 15 | Cần thêm bộ đếm |
| 31 | `mix_total_1000` | Master Mixer | Bậc thầy pha màu | Peel 1,000 mixed blocks. | Tổng 1.000 lần bóc lớp khối pha | Tăng dần (1.000 bước) |  | 25 | Cần thêm bộ đếm |

## Số ván và tổng điểm

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 32 | `games_10` | Regular | Khách quen | Play 10 games. | Tổng 10 ván | Tăng dần (10 bước) |  | 5 | Có sẵn |
| 33 | `games_50` | Dedicated | Tận tâm | Play 50 games. | Tổng 50 ván | Tăng dần (50 bước) |  | 15 | Có sẵn |
| 34 | `games_1000` | Can't Stop | Không dừng được | Play 1,000 games. | Tổng 1.000 ván | Tăng dần (1.000 bước) | Có | 40 | Có sẵn |
| 35 | `total_1m` | Millionaire | Triệu phú | Earn 1,000,000 points in total. | Tổng điểm tích luỹ 1.000.000 | Tăng dần (1.000.000 bước) |  | 35 | Có sẵn |

## Kỹ năng và sinh tồn

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 36 | `survive_2min` | Staying Alive | Trụ vững | Survive for 2 minutes in one game. | Ván kéo dài ≥ 2 phút | Thường |  | 5 | Cần thêm bộ đếm |
| 37 | `survive_5min` | Marathon | Marathon | Survive for 5 minutes in one game. | Ván kéo dài ≥ 5 phút | Thường |  | 15 | Cần thêm bộ đếm |
| 38 | `clear_board` | Squeaky Clean | Sạch bong | Clear every block from the board. | Board hết khối sau khi bắn | Thường | Có | 35 | Cần thêm bộ đếm |
| 39 | `no_revive_5000` | No Safety Net | Không phao cứu sinh | Score 5,000 without using Revive. | ≥ 5.000 điểm và không hồi sinh | Thường |  | 10 | Cần thêm bộ đếm |
| 40 | `comeback` | Second Wind | Hơi thở thứ hai | Revive and then score 2,000 more points. | Hồi sinh rồi ghi thêm ≥ 2.000 điểm | Thường |  | 10 | Cần thêm bộ đếm |

## Thói quen và cấp độ

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 41 | `streak_3days` | Habit Forming | Thành thói quen | Play 3 days in a row. | Chơi 3 ngày liên tiếp (dùng daily_scores) | Thường |  | 5 | Có sẵn |
| 42 | `streak_7days` | Weekly Warrior | Chiến binh tuần | Play 7 days in a row. | Chơi 7 ngày liên tiếp | Thường |  | 15 | Có sẵn |
| 43 | `streak_30days` | Monthly Master | Bậc thầy tháng | Play 30 days in a row. | Chơi 30 ngày liên tiếp | Thường | Có | 40 | Có sẵn |
| 44 | `level_5` | Rising Star | Ngôi sao mới nổi | Reach level 5. | Đạt cấp 5 (PlayerStats.level) | Thường |  | 5 | Có sẵn |
| 45 | `level_15` | Veteran | Kỳ cựu | Reach level 15. | Đạt cấp 15 | Thường |  | 15 | Có sẵn |
| 46 | `level_30` | Elder Fever | Lão làng | Reach level 30. | Đạt cấp 30 | Thường |  | 35 | Có sẵn |

## Cá nhân hoá và xếp hạng

| # | ID nội bộ | Tên (EN) | Tên (VI) | Mô tả (EN) | Điều kiện | Loại | Ẩn | Điểm | Dữ liệu |
|---|---|---|---|---|---|---|---|---|---|
| 47 | `pick_mascot` | Pick Your Block | Chọn khối của bạn | Choose a different mascot. | Đổi mascot khác mặc định | Thường |  | 5 | Có sẵn |
| 48 | `all_themes` | Style Hunter | Thợ săn phong cách | Try all four themes. | Đã dùng đủ Candy, Mint, Night, Sunny | Tăng dần (4 bước) |  | 10 | Cần thêm bộ đếm |
| 49 | `top_10_daily` | Daily Top 10 | Top 10 ngày | Reach the top 10 on the daily leaderboard. | Hạng ≤ 10 bảng Day (Google Play) | Thường |  | 25 | Cần thêm bộ đếm |
| 50 | `rank_one` | Number One | Số một | Reach #1 on any leaderboard. | Hạng 1 ở bất kỳ kỳ nào (Google Play) | Thường | Có | 70 | Cần thêm bộ đếm |

## Gắn vào game

1. **Đã nối vào game (đợt 1, 27 thành tựu "Có sẵn"):** luật nằm ở `scripts/models/AchievementRules.gd`, tên nội bộ ở `AchievementManager.DEFINITIONS`, slot ID Google ở `PlayGamesIds.ACHIEVEMENTS` (mỗi cái đang là `REPLACE_ACH_<ID>`). "Combo" tính theo chuỗi bắn trúng liên tiếp của ván (`GameState.best_streak`); hệ số nhân điểm chỉ tối đa x2,5 nên không dùng cho thành tựu. `pick_mascot` được kiểm ở cuối ván. Các thành tựu tăng dần (`games_10`, `games_50`, `games_1000`, `total_1m`) gửi tiến độ qua `EventBus.achievement_progress` rồi `set_achievement_steps`; số bước khai báo ở Console phải đúng 10 / 50 / 1.000 / 1.000.000.
2. **Đã nối vào game (đợt 2, 20 thành tựu):** số liệu ván nằm ở `scripts/models/RunStats.gd` (do `GameActions.stats` cập nhật khi xoay, bắn, hồi sinh, và mỗi frame đồng hồ chạy); cuối ván `RunStats.apply_to` cộng dồn vào `PlayerProfile` (`fires_total`, `rotates_total`, `perfect_total`, `lines_total`, `strips_total`, `strip_counts`). **Lưu ý luật:** game không có thao tác "trộn" tạo màu; màu pha (tím/cam/lục) xuất hiện sẵn trên thanh/board, còn bắn khối cơ bản trúng chúng là **bóc lớp** (`LaneFx.Kind.STRIP`). Vì vậy nhóm "Trộn màu" được tính theo số lần bóc lớp. Số liệu chỉ ghi khi ván kết thúc (game over); thoát giữa ván thì mất số liệu ván đó.
3. **Thành tựu tăng dần** (cột Loại): gọi `GameServices` thêm `increment(local_id, amount)` thay vì `unlock`; số bước khai báo ở Console phải bằng số trong cột Loại.
4. **Hạng bảng xếp hạng** (`top_10_daily`, `rank_one`): chỉ mở được khi đã tải hạng người chơi từ Google (`load_player_score`); chưa làm, nên nên để sau cùng.
5. Mỗi thành tựu cần một icon 512×512. Có thể tạo theo nhóm (6 icon cho 6 nhóm) để đỡ việc.

## Gợi ý thứ tự làm

- **Đợt 1 (đã làm trong code; cần tạo thành tựu trên Console và dán ID):** toàn bộ mục "Có sẵn" (27 mục, 540 điểm).
- **Đợt 2 (đã làm trong code):** bóc lớp (trộn màu), bắn hoàn hảo, đường xoá mỗi phát, thời gian ván, hồi sinh, sạch board.
- **Đợt 3 (đã làm trong code):** `all_themes` (`PlayerProfile.themes_used`, ghi khi đổi theme) và `top_10_daily`, `rank_one` (sau mỗi lần gửi điểm, `GameServices` hỏi hạng Day/Week/All time qua `load_player_score` rồi xét `AchievementRules.rank_earned`). Hai thành tựu hạng chỉ chạy được trên Android với ID thật; chưa thử trên thiết bị.
