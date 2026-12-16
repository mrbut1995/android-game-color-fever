import random
import time
import statistics
from collections import Counter

GRID_SIZE = 5
PRIMARY = (1, 2, 4)
MIXED = (3, 5, 6)
COLOR_NAMES = {
    -1: "X", 0: ".", 1: "R", 2: "B", 4: "Y",
    3: "P", 5: "O", 6: "G", 7: "W", 8: "K"
}

SCORE_CFG = {
    "basic_match": 20, "strip_layer": 25, "mixed_match": 40,
    "white_hit": {"basic": 20, "mixed": 30, "black": 50, "white": 20},
    "line4": 250, "line5": 400,
    "perfect_per_block": 30,
    "streak_step": 0.15, "streak_cap": 10,
}

# Giai đoạn từ gameplay.md (Stage 1..5)
STAGES_BASE = [
    # (max_turn, k_low, k_high, k_low_w, (pri, mix, wht, blk), black_cap)
    (10,   1, 2, 55, (94, 0,  6, 0),  0),
    (25,   2, 3, 55, (76, 12, 5, 7),  3),
    (50,   3, 4, 55, (62, 20, 5, 13), 5),
    (80,   4, 5, 70, (55, 24, 5, 16), 7),
    (9999, 4, 5, 40, (50, 26, 5, 19), 8),
]

# Giai đoạn mới từ what-changed.md (hiếm hóa Trắng)
STAGES_RARE_WHITE = [
    (10,   1, 2, 55, (97, 0,  3, 0),  0),
    (25,   2, 3, 55, (78, 12, 3, 7),  3),
    (50,   3, 4, 55, (65, 20, 2, 13), 5),
    (80,   4, 5, 70, (58, 24, 2, 16), 7),
    (9999, 4, 5, 40, (53, 26, 2, 19), 8),
]


def init_board(rng):
    # gameplay.md mục 8: 2x2 ở giữa (6,7,11,12 -> (1,1),(1,2),(2,1),(2,2)), mỗi ô màu cơ bản ngẫu nhiên
    board = [[0] * 5 for _ in range(5)]
    board[1][1] = rng.choice(PRIMARY)
    board[1][2] = rng.choice(PRIMARY)
    board[2][1] = rng.choice(PRIMARY)
    board[2][2] = rng.choice(PRIMARY)
    return board


def get_stage_idx(turn, stages):
    for idx, row in enumerate(stages):
        if turn <= row[0]:
            return idx
    return len(stages) - 1


def count_blacks_board(board):
    return sum(1 for r in board for c in r if c == 8)


def count_blacks_bar(bar):
    return sum(1 for c in bar["cells"] if c == 8) if bar else 0


def count_total_blocks(board):
    return sum(1 for r in board for c in r if c != 0)


def generate_bar(rng, turn, board, slots, incoming_bar, pending_spawns, cfg):
    stages = cfg["stages"]
    st_idx = get_stage_idx(turn, stages)
    _, k_low, k_high, k_low_w, (w_pri, w_mix, w_wht, w_blk), black_cap = stages[st_idx]

    # Xác định số Lock cell
    num_locks = 0
    if cfg["use_lock"]:
        stage_num = st_idx + 1
        if stage_num == 3 and rng.random() < 0.30:
            num_locks = 1
        elif stage_num == 4 and rng.random() < 0.50:
            num_locks = 1 if rng.random() < 0.85 else 2
        elif stage_num >= 5 and rng.random() < 0.60:
            num_locks = rng.choices([1, 2, 3], weights=[55, 35, 10], k=1)[0]

    k_raw = k_low if (rng.randrange(100) < k_low_w) else k_high
    k = max(1, min(k_raw, 5 - num_locks))

    blacks_global = (
        count_blacks_board(board)
        + sum(count_blacks_bar(s) for s in slots if s is not None)
        + count_blacks_bar(incoming_bar)
        + sum(1 for _, col in pending_spawns if col == 8)
    )

    colors = []
    for _ in range(k):
        cur_w_blk = w_blk if blacks_global < black_cap else 0
        cat = rng.choices(["pri", "mix", "wht", "blk"], weights=[w_pri, w_mix, w_wht, cur_w_blk], k=1)[0]
        if cat == "pri":
            colors.append(rng.choice(PRIMARY))
        elif cat == "mix":
            colors.append(rng.choice(MIXED))
        elif cat == "wht":
            colors.append(7)
        else:
            colors.append(8)
            blacks_global += 1

    # Thanh luôn có >= 1 khối màu (1..7) nếu toàn bộ k đều bốc trúng Đen
    if all(c == 8 for c in colors):
        colors[rng.randrange(k)] = rng.choice(PRIMARY)

    all_positions = rng.sample(range(5), num_locks + k)
    lock_pos = sorted(all_positions[:num_locks])
    block_pos = all_positions[num_locks:]

    cells = [0] * 5
    for p in lock_pos:
        cells[p] = -1
    for p, col in zip(block_pos, colors):
        cells[p] = col

    if num_locks > 0:
        min_s = -lock_pos[0]
        max_s = 4 - lock_pos[-1]
    else:
        min_s, max_s = -999, 999

    return {
        "cells": cells,
        "cur_shift": 0,
        "min_shift": min_s,
        "max_shift": max_s,
        "has_lock": num_locks > 0,
    }


def get_rotated_cells(bar, shift):
    c = bar["cells"]
    return [c[(i - shift) % 5] for i in range(5)]


def rotation_cost(bar, target_shift):
    if not bar["has_lock"]:
        d = (target_shift - bar["cur_shift"]) % 5
        return min(d, 5 - d)
    return abs(target_shift - bar["cur_shift"])


def get_reachable_shifts(bar, rot_points):
    if not bar["has_lock"]:
        res = []
        for s in range(5):
            cost = rotation_cost(bar, s)
            if cost <= rot_points:
                res.append((s, cost))
        return res
    else:
        res = []
        for s in range(bar["min_shift"], bar["max_shift"] + 1):
            cost = rotation_cost(bar, s)
            if cost <= rot_points:
                res.append((s, cost))
        return res


def resolve_collision(a, b):
    if a == 7 or b == 7:
        other = b if a == 7 else a
        if other == 8:
            return True, 0, SCORE_CFG["white_hit"]["black"]
        elif other in MIXED:
            return True, 0, SCORE_CFG["white_hit"]["mixed"]
        elif other == 7:
            return True, 0, SCORE_CFG["white_hit"]["white"]
        return True, 0, SCORE_CFG["white_hit"]["basic"]

    if a == 8 or b == 8:
        return False, None, 0

    if a == b:
        return True, 0, (SCORE_CFG["basic_match"] if a in PRIMARY else SCORE_CFG["mixed_match"])

    if (a in PRIMARY and b in MIXED) or (b in PRIMARY and a in MIXED):
        if (a & b) != 0:
            return True, a ^ b, SCORE_CFG["strip_layer"]

    return False, None, 0


def simulate_lane_no_push(lane, a):
    # a <= 0 (ô trống 0 hoặc lock -1) -> làn đó không bắn gì
    if a <= 0:
        return lane[:], False, 0, False

    k = -1
    for i in range(5):
        if lane[i] != 0:
            k = i
            break

    new_lane = lane[:]
    if k == -1:
        new_lane[4] = a
        return new_lane, False, 0, False

    did_interact, new_val, pts = resolve_collision(a, lane[k])
    if did_interact:
        new_lane[k] = new_val
        return new_lane, False, pts, True

    if k > 0:
        new_lane[k - 1] = a
        return new_lane, False, 0, False

    return None, True, 0, False  # Bị chặn ở độ sâu 0 -> Reject


def extract_lanes(board, border):
    if border == 0:
        return [[board[r][c] for r in range(5)] for c in range(5)]
    elif border == 1:
        return [[board[r][4 - c] for c in range(5)] for r in range(5)]
    elif border == 2:
        return [[board[4 - r][c] for r in range(5)] for c in range(5)]
    return [[board[r][c] for c in range(5)] for r in range(5)]


def write_lanes(lanes, border):
    board = [[0] * 5 for _ in range(5)]
    if border == 0:
        for c in range(5):
            for r in range(5):
                board[r][c] = lanes[c][r]
    elif border == 1:
        for r in range(5):
            for c in range(5):
                board[r][4 - c] = lanes[r][c]
    elif border == 2:
        for c in range(5):
            for r in range(5):
                board[4 - r][c] = lanes[c][r]
    else:
        for r in range(5):
            for c in range(5):
                board[r][c] = lanes[r][c]
    return board


def sweep_lines(board):
    valid = {1, 2, 3, 4, 5, 6}
    to_clear = set()
    line_bonus, line_count = 0, 0

    for r in range(5):
        c = 0
        while c < 5:
            val = board[r][c]
            if val in valid:
                end = c + 1
                while end < 5 and board[r][end] == val:
                    end += 1
                if end - c >= 4:
                    for x in range(c, end):
                        to_clear.add((r, x))
                    line_bonus += SCORE_CFG["line5"] if (end - c == 5) else SCORE_CFG["line4"]
                    line_count += 1
                c = end
            else:
                c += 1

    for c in range(5):
        r = 0
        while r < 5:
            val = board[r][c]
            if val in valid:
                end = r + 1
                while end < 5 and board[end][c] == val:
                    end += 1
                if end - r >= 4:
                    for x in range(r, end):
                        to_clear.add((x, c))
                    line_bonus += SCORE_CFG["line5"] if (end - r == 5) else SCORE_CFG["line4"]
                    line_count += 1
                r = end
            else:
                r += 1

    if to_clear:
        nb = [row[:] for row in board]
        for r, c in to_clear:
            nb[r][c] = 0
        return nb, line_bonus, line_count
    return board, 0, 0


def try_placement(board, bar, border, target_shift, rot_cost, streak):
    rotated = get_rotated_cells(bar, target_shift)
    lanes = extract_lanes(board, border)
    new_lanes = []
    hit_score, k_hit = 0, 0
    # Perfect chỉ tính ô màu (1..7), bỏ qua 0, -1 (Lock) và 8 (Đen)
    k_color = sum(1 for x in rotated if 1 <= x <= 7)

    for i in range(5):
        nl, overflow, pts, did_int = simulate_lane_no_push(lanes[i], rotated[i])
        if overflow:
            return None
        new_lanes.append(nl)
        hit_score += pts
        if did_int and (1 <= rotated[i] <= 7):
            k_hit += 1

    nb = write_lanes(new_lanes, border)
    nb, line_bonus, line_cnt = sweep_lines(nb)
    is_perfect = (k_color > 0 and k_hit == k_color)
    p_bonus = SCORE_CFG["perfect_per_block"] * k_color if is_perfect else 0
    new_streak = (streak + 1) if (k_hit > 0 or line_bonus > 0) else 0
    mult = 1.0 + SCORE_CFG["streak_step"] * min(new_streak, SCORE_CFG["streak_cap"])
    turn_score = round((hit_score + line_bonus + p_bonus) * mult)

    return {
        "board": nb, "turn_score": turn_score, "new_streak": new_streak,
        "is_perfect": is_perfect, "k_color": k_color, "k_total_blocks": sum(1 for x in rotated if x > 0),
        "line_cnt": line_cnt, "border": border, "target_shift": target_shift, "rot_cost": rot_cost,
        "mult": mult,
    }


def score_smart(res, pending_spawns):
    b = res["board"]
    empty = sum(1 for r in b for c in r if c == 0)
    blacks = count_blacks_board(b)
    edge_occ = 0
    for i in range(5):
        if b[0][i] != 0: edge_occ += 1
        if b[4][i] != 0: edge_occ += 1
        if b[i][0] != 0: edge_occ += 1
        if b[i][4] != 0: edge_occ += 1

    # Thưởng nếu chủ động bắn chặn ô báo trước Spawn (nhất là chặn Đen)
    spawn_block_bonus = 0.0
    for (sr, sc), scol in pending_spawns:
        if b[sr][sc] != 0:
            spawn_block_bonus += 55.0 if scol == 8 else 22.0

    return (
        res["turn_score"]
        + empty * 18.0
        - blacks * 48.0
        - edge_occ * 16.0
        + (25.0 if res["is_perfect"] else 0.0)
        + spawn_block_bonus
        - res["rot_cost"] * 4.0
    )


def border_sweep(board, rng):
    nb = [r[:] for r in board]
    for i in range(5):
        nb[0][i] = nb[4][i] = nb[i][0] = nb[i][4] = 0
    core_blacks = [(r, c) for r in range(1, 4) for c in range(1, 4) if nb[r][c] == 8]
    if len(core_blacks) > 1:
        rng.shuffle(core_blacks)
        for r, c in core_blacks[1:]:
            nb[r][c] = 0
    return nb


def apply_and_schedule_spawns(rng, board, pending_spawns, fire_turn, slots, incoming_bar, cfg, mult):
    """
    Thực thi spawn đã báo trước từ lượt trước, quét LineClear, rồi lên lịch spawn mới (nếu tới nhịp).
    """
    spawned_cnt = 0
    blocked_cnt = 0
    spawn_line_cnt = 0
    spawn_line_score = 0

    # 1. Thực thi pending_spawns
    if pending_spawns and count_total_blocks(board) <= 20:
        st_idx = get_stage_idx(fire_turn, cfg["stages"])
        black_cap = cfg["stages"][st_idx][5]
        blacks_global = (
            count_blacks_board(board)
            + sum(count_blacks_bar(s) for s in slots if s is not None)
            + count_blacks_bar(incoming_bar)
        )
        nb = [r[:] for r in board]
        for (r, c), col in pending_spawns:
            if nb[r][c] == 0:
                if col == 8:
                    if blacks_global < black_cap:
                        blacks_global += 1
                    else:
                        col = rng.choice(PRIMARY)
                nb[r][c] = col
                spawned_cnt += 1
            else:
                blocked_cnt += 1
        board = nb
        # Quét lại LineClear sau spawn (không cộng streak)
        board, lb, lc = sweep_lines(board)
        if lc > 0:
            spawn_line_cnt = lc
            spawn_line_score = round(lb * mult)
    elif pending_spawns:
        blocked_cnt += len(pending_spawns)

    # 2. Lên lịch pending_spawns cho lượt kế tiếp
    new_pending = []
    if cfg["use_spawn"] and count_total_blocks(board) <= 20:
        st_idx = get_stage_idx(fire_turn, cfg["stages"])
        stage_num = st_idx + 1
        should_spawn = False
        spawn_count = 0
        if stage_num == 2 and (fire_turn % 5 == 0):
            should_spawn, spawn_count = True, 1
        elif stage_num == 3 and (fire_turn % 4 == 0):
            should_spawn, spawn_count = True, 1
        elif stage_num == 4 and (fire_turn % 3 == 0):
            should_spawn, spawn_count = True, 1
        elif stage_num >= 5 and (fire_turn % 3 == 0):
            should_spawn = True
            spawn_count = 1 if rng.random() < 0.70 else 2

        if should_spawn:
            empties = [(r, c) for r in range(5) for c in range(5) if board[r][c] == 0]
            if empties:
                chosen_cells = rng.sample(empties, min(spawn_count, len(empties)))
                black_cap = cfg["stages"][st_idx][5]
                blacks_global = (
                    count_blacks_board(board)
                    + sum(count_blacks_bar(s) for s in slots if s is not None)
                    + count_blacks_bar(incoming_bar)
                )
                for cell in chosen_cells:
                    # Ưu tiên khối cơ bản, thỉnh thoảng pha/đen (không Trắng)
                    w_blk = 12 if blacks_global < black_cap else 0
                    cat = rng.choices(["pri", "mix", "blk"], weights=[70, 18, w_blk], k=1)[0]
                    if cat == "pri":
                        col = rng.choice(PRIMARY)
                    elif cat == "mix":
                        col = rng.choice(MIXED)
                    else:
                        col = 8
                        blacks_global += 1
                    new_pending.append((cell, col))

    return board, new_pending, spawned_cnt, blocked_cnt, spawn_line_cnt, spawn_line_score


def simulate_game(rng, bot_type, cfg):
    board = init_board(rng)
    slots = [None, None, None, None]
    pending_spawns = []
    incoming_bar = generate_bar(rng, 1, board, slots, None, pending_spawns, cfg)

    fire_turn = 1
    score = 0
    streak = 0
    rot_max = cfg["rot_max"]
    rot_points = rot_max if cfg["use_rotation"] else 999
    revives = 1 if cfg["use_revive"] else 0

    t_base = 13.5
    time_left = t_base
    timer_started = False  # gameplay.md: bắt đầu chạy ở lần đỗ đầu tiên
    MAX_TURNS = 350

    spawns_ok, spawns_blocked, spawn_lines, perfects, locks_seen = 0, 0, 0, 0, 0
    revive_reasons = []

    while fire_turn <= MAX_TURNS:
        while True:
            # Lấy các nước bắn hợp lệ trong phạm vi rot_points hiện tại
            existing_moves = []
            for bd in range(4):
                if slots[bd] is not None:
                    for sh, r_cost in get_reachable_shifts(slots[bd], rot_points):
                        r = try_placement(board, slots[bd], bd, sh, r_cost, streak)
                        if r is not None:
                            existing_moves.append(r)

            empty_bds = [bd for bd in range(4) if slots[bd] is None]

            # Kiểm tra Deadlock: 4/4 slot đầy và không có nước bắn nào trong rot_points còn lại
            if not existing_moves and not empty_bds:
                reason = "deadlock_rot0" if (cfg["use_rotation"] and rot_points == 0) else "deadlock_blocked"
                if revives > 0:
                    revives -= 1
                    revive_reasons.append(reason)
                    board = border_sweep(board, rng)
                    pending_spawns = []
                    streak = 0
                    rot_points = rot_max if cfg["use_rotation"] else 999
                    t_base = max(6.8, 13.5 * (0.99 ** fire_turn))
                    time_left = t_base
                    continue
                return fire_turn - 1, score, reason, count_total_blocks(board), count_blacks_board(board), spawns_ok, spawns_blocked, spawn_lines, perfects, locks_seen, revive_reasons

            # Kiểm tra phương án đặt incoming_bar vào slot trống rồi bắn (trong phạm vi rot_points)
            park_and_fire_moves = []
            for bd in empty_bds:
                for sh, r_cost in get_reachable_shifts(incoming_bar, rot_points):
                    r = try_placement(board, incoming_bar, bd, sh, r_cost, streak)
                    if r is not None:
                        park_and_fire_moves.append(r)

            action_park_only = False
            chosen_fire = None
            park_bd = None

            if bot_type == "casual":
                if existing_moves and (not park_and_fire_moves or rng.random() < 0.7):
                    existing_moves.sort(key=lambda m: m["turn_score"], reverse=True)
                    chosen_fire = rng.choice(existing_moves[:min(3, len(existing_moves))])
                elif park_and_fire_moves:
                    park_and_fire_moves.sort(key=lambda m: m["turn_score"], reverse=True)
                    chosen_fire = rng.choice(park_and_fire_moves[:min(3, len(park_and_fire_moves))])
                    park_bd = chosen_fire["border"]
                else:
                    action_park_only = True
                    park_bd = rng.choice(empty_bds)
            else:  # smart
                best_exist = max(existing_moves, key=lambda m: score_smart(m, pending_spawns)) if existing_moves else None
                best_via_park = max(park_and_fire_moves, key=lambda m: score_smart(m, pending_spawns)) if park_and_fire_moves else None

                # Chỉ chủ động cất incoming khi còn >=2 slot trống và có Trắng cần giữ
                save_white = (
                    len(empty_bds) >= 2
                    and best_exist is not None
                    and (not timer_started or time_left > 3.5)
                    and (7 in incoming_bar["cells"])
                    and count_blacks_board(board) == 0
                    and score_smart(best_exist, pending_spawns) > 400
                )

                if save_white:
                    action_park_only = True
                    park_bd = empty_bds[0]
                elif best_exist is not None and (best_via_park is None or score_smart(best_exist, pending_spawns) >= score_smart(best_via_park, pending_spawns) - 18.0):
                    chosen_fire = best_exist
                elif best_via_park is not None:
                    park_bd = best_via_park["border"]
                    chosen_fire = best_via_park
                else:
                    action_park_only = True
                    park_bd = empty_bds[0]

            # Thực thi Park (nếu đặt incoming vào slot trống)
            if park_bd is not None:
                if timer_started and cfg["use_timer"]:
                    time_left -= rng.uniform(0.45, 0.70)
                    if time_left <= 0:
                        if revives > 0:
                            revives -= 1
                            revive_reasons.append("time_up")
                            streak = 0
                            rot_points = rot_max if cfg["use_rotation"] else 999
                            t_base = max(6.8, 13.5 * (0.99 ** fire_turn))
                            time_left = t_base
                            continue
                        return fire_turn - 1, score, "time_up", count_total_blocks(board), count_blacks_board(board), spawns_ok, spawns_blocked, spawn_lines, perfects, locks_seen, revive_reasons

                slots[park_bd] = incoming_bar
                if incoming_bar["has_lock"]:
                    locks_seen += 1
                timer_started = True
                incoming_bar = generate_bar(rng, fire_turn, board, slots, None, pending_spawns, cfg)
                if action_park_only:
                    continue

            # Mô phỏng hao phí xoay thử (Rotation exploration overhead) ở người chơi thật
            if cfg["use_rotation"] and chosen_fire["rot_cost"] > 0:
                extra_waste = 0
                if bot_type == "casual" and rng.random() < 0.45:
                    extra_waste = 1
                elif bot_type == "smart" and rng.random() < 0.15:
                    extra_waste = 1
                rot_points = max(0, rot_points - chosen_fire["rot_cost"] - extra_waste)

            # Mô phỏng thời gian thao tác của người chơi quen tay (nhanh thực tế: ~1.5-3.2s)
            if cfg["use_timer"]:
                blocks_now = count_total_blocks(board)
                if bot_type == "casual":
                    think = max(0.9, 1.3 + 0.30 * chosen_fire["k_total_blocks"] + 0.03 * blocks_now + rng.gauss(0, 0.75))
                else:
                    think = max(0.7, 1.0 + 0.24 * chosen_fire["k_total_blocks"] + 0.02 * blocks_now + rng.gauss(0, 0.55))
                time_left -= think
                if time_left <= 0:
                    if revives > 0:
                        revives -= 1
                        revive_reasons.append("time_up")
                        streak = 0
                        rot_points = rot_max if cfg["use_rotation"] else 999
                        t_base = max(6.8, 13.5 * (0.99 ** fire_turn))
                        time_left = t_base
                        continue
                    return fire_turn - 1, score, "time_up", count_total_blocks(board), count_blacks_board(board), spawns_ok, spawns_blocked, spawn_lines, perfects, locks_seen, revive_reasons

            # Bắn thành công!
            slots[chosen_fire["border"]] = None
            board = chosen_fire["board"]
            score += chosen_fire["turn_score"]
            streak = chosen_fire["new_streak"]
            bonus_sec = 0.0
            if chosen_fire["is_perfect"]:
                perfects += 1
                bonus_sec = 0.35 * chosen_fire["k_color"]

            # Nạp lại thanh Rotation sau cú bắn được chấp nhận
            if cfg["use_rotation"]:
                if cfg["rot_refill"] == "full":
                    rot_points = rot_max
                else:
                    rot_points = min(rot_max, rot_points + cfg["rot_refill"])

            # Xử lý Board Spawn (nổ hiện tại & lên lịch lượt sau)
            board, pending_spawns, s_ok, s_blk, s_lc, s_ls = apply_and_schedule_spawns(
                rng, board, pending_spawns, fire_turn, slots, incoming_bar, cfg, chosen_fire["mult"]
            )
            spawns_ok += s_ok
            spawns_blocked += s_blk
            spawn_lines += s_lc
            score += s_ls

            fire_turn += 1
            t_base = max(6.8, 13.5 * (0.99 ** fire_turn))
            time_left = min(1.35 * t_base, t_base + bonus_sec)
            break

    return MAX_TURNS, score, f"cap_{MAX_TURNS}_turns", count_total_blocks(board), count_blacks_board(board), spawns_ok, spawns_blocked, spawn_lines, perfects, locks_seen, revive_reasons


def pct(vals, p):
    return vals[min(len(vals) - 1, int(len(vals) * p))]


def run_suite(name, bot_type, cfg, num_games=500, seed=42):
    rng = random.Random(seed)
    t0 = time.time()
    res = [simulate_game(rng, bot_type, cfg) for _ in range(num_games)]

    turns = sorted(r[0] for r in res)
    scores = sorted(r[1] for r in res)
    deaths = Counter(r[2] for r in res)
    avg_blocks = sum(r[3] for r in res) / num_games
    avg_blacks = sum(r[4] for r in res) / num_games
    avg_sp_ok = sum(r[5] for r in res) / num_games
    avg_sp_blk = sum(r[6] for r in res) / num_games
    avg_sp_line = sum(r[7] for r in res) / num_games
    avg_perf = sum(r[8] for r in res) / num_games
    rev_cnt = sum(len(r[10]) for r in res)

    lines = [
        "=" * 76,
        f"SUITE: {name} ({num_games} ván | {time.time() - t0:.1f}s)",
        "=" * 76,
        f"Turns  : Min={turns[0]} | P10={pct(turns, 0.10)} | P25={pct(turns, 0.25)} | "
        f"P50={pct(turns, 0.50)} | Mean={statistics.mean(turns):.1f} | "
        f"P90={pct(turns, 0.90)} | Max={turns[-1]} (StdDev={statistics.stdev(turns):.1f})",
        f"Score  : P50={pct(scores, 0.50)} | Mean={statistics.mean(scores):.1f} | P90={pct(scores, 0.90)} | Max={scores[-1]}",
        f"Deaths : {dict(deaths)} | Revives used: {rev_cnt}/{num_games}",
        f"Board  : Mật độ TB lúc thua={avg_blocks:.1f}/25 ({avg_blocks/25*100:.0f}%) | Đen TB={avg_blacks:.2f} | Perfect/ván={avg_perf:.1f}",
    ]
    if cfg["use_spawn"]:
        lines.append(f"Spawns : Mọc TB={avg_sp_ok:.1f}/ván | Bị người chơi chặn={avg_sp_blk:.1f}/ván | Tự nổ Line={avg_sp_line:.2f}/ván")
    lines.append("")
    return "\n".join(lines)


def main():
    base = {
        "stages": STAGES_BASE, "use_rotation": False, "rot_max": 6, "rot_refill": "full",
        "use_lock": False, "use_spawn": False, "use_timer": True, "use_revive": True,
    }
    step1 = {**base, "stages": STAGES_RARE_WHITE, "use_rotation": True, "rot_max": 6}
    step2 = {**step1, "use_spawn": True}
    step3_full6 = {**step2, "use_lock": True}
    step4_full4 = {**step3_full6, "rot_max": 4}
    step5_stamina = {**step3_full6, "rot_max": 6, "rot_refill": 3}  # Nạp +3 đoạn/cú bắn (tích lũy)

    report = "\n".join([
        "SIMULATION REPORT v5 - COLOR FEVER: WHAT CHANGED (TEST 500 VÁN / SUITE)\n",
        run_suite("0. BASELINE (gameplay.md hiện tại - Smart Bot tay nhanh)", "smart", base, 500, 10),
        run_suite("1. BƯỚC 1: Rotation 6 (full) + Hiếm Trắng (3%/2%) [Smart]", "smart", step1, 500, 20),
        run_suite("2. BƯỚC 2: + Board Spawn [Smart]", "smart", step2, 500, 30),
        run_suite("3. FULL ĐỀ XUẤT (Rot 6 full + Trắng hiếm + Spawn + Lock) [Smart]", "smart", step3_full6, 500, 40),
        run_suite("4. FULL ĐỀ XUẤT (Rot 6 full + Trắng hiếm + Spawn + Lock) [Casual]", "casual", step3_full6, 500, 50),
        run_suite("5. TEST ROTATION 4 ĐOẠN (Full đề xuất) [Smart]", "smart", step4_full4, 500, 60),
        run_suite("6. TEST ROTATION TÍCH LŨY +3/cú bắn (Max 6, Full đề xuất) [Smart]", "smart", step5_stamina, 500, 70),
    ])

    with open("simulation_result_v5.txt", "w", encoding="utf-8") as f:
        f.write(report)
    print("\n" + report)
    print(">>> Đã lưu kết quả vào simulation_result_v5.txt")


if __name__ == "__main__":
    main()