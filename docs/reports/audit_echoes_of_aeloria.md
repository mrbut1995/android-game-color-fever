# Audit: AI agent (DeepSeek, VS Code agent) building *Echoes of Aeloria* with instruction v1.2

Evidence reviewed: agent report, README, project tree (153 files), `GameScene.gd`, gameplay file, ai_helper session 1 (`task.md`, `prompt.txt`, `context.txt`, `session.json`), 4 screenshots. Not reviewed: the other ~100 scripts and scenes.
Verdict: **structure, data-driven content, tests and honesty are good; planning, animation rule R4, dead-code cleanup, lint warnings and the final report are below the instruction.**

## Followed correctly
| Area | Evidence |
|---|---|
| Folder taxonomy | scenes in `screens/objects/components/variants`; scripts mirror scenes; popups under `objects/ui/popups` (deviation from the gameplay doc recorded) |
| Variants | `scenes/variants/projectile/{sword_beam,rock_projectile,boss_fireball}.tscn` share one tree (screenshot: `SwordBeam > Sprite, Shape`) |
| Data-driven | Definitions `.tres`, level JSON, tileset/theme resources; no content built in code |
| Tool-first | wrote `tools/build_level.py`, `tools/gen_game_art.py`; 56 SVG placeholders with manifest |
| Tests | 82 tests, 422 assertions with a real Godot binary; criteria M1-1..M3-4 mapped; integration flow test |
| Honesty | deviations listed (room 20x9, no audio, no plan, import step failing, synchronous scene load) |
| ai_helper session | tiers A-D correct, outlines for contracts, ~14k/120k tokens, detailed `task.md` incl. spec excerpt, STOPPED after packaging |

## Deviations from the instruction
| # | Finding | Rule | Fix now in the template |
|---|---|---|---|
| 1 | No `plan/`; whole game built in one run | planning 0.1 / 2 | `instruction_planning` 1b, `gameplay_to_plan.py`, `[WARN] plan` in `run_checks` |
| 2 | Frame animation via `ActorAnimator` + `AnimatedSprite2D`, no `AnimationController`/`AnimationPlayer`; no hit/death animation; each frame a separate SVG | R4 | R4 frame-animation paragraph, `spritesheet.py`, `gen_animation` `frames` track |
| 3 | Template demo code left (`Actor`, commands, AI, `WorldView`, `Item`, `goblin.tres`, `Helpers`) | "no dead code" | lint `DEAD` rule |
| 4 | `lint` PASS with 83 WARN left unexplained (deep `$` paths in popups were real R2) | R1/R2 | `lint_rules --strict` in the gate |
| 5 | Report lacks exports / signals / animations / exceptions / per-file list | section 9 | `diff_summary.py` pre-fills it, saved in `docs/reports/` |
| 6 | Deviation recorded only in README, not in the gameplay doc section 16 | 0.3 | rule added |
| 7 | `import` step FAIL (headless dialog bug) reported as prose | DoD | `tools/known_env_errors.json` -> WARN |
| 8 | Project saved by Godot 4.8 (`config/features`), checks ran on 4.4 | verification | `[WARN] engine` line |
| 9 | Gameplay file `Echoes of Aeloria_gameplay.md` (spaces), report `.txt` inside `instruction/` | naming | lint `NAMING` |

## The room-entry bug (human-found) — why the agent's tests missed it
- Spec 5.4 said "16 px inward from the **matching** edge" (ambiguous); M2-2 only asserts that the camera pans.
- `_begin_transition` / `_enter_room` pass the **travel** direction to a function that treats it as the **entry side**; the blocked-exit branch passes `-dir`, so it is inverted the other way (hero would jump to the opposite side of the *current* room). Both call sites are wrong under the function's own mapping.
- The generated `task.md` states the blocked branch is correct ("unchanged") and lists no blocked-exit test although acceptance criterion 2 is about it. A literal fix of "rename + `entry_side_for`" would leave the blocked branch inverted.
- Fixes in the instructions: worked example per direction in the gameplay doc, one test per direction + blocked case, outcome-based assertions, an *Evidence* (call-site table) section for bug-fix tasks.

## Visual observations from the screenshots (not rule violations)
- HUD: the third counter row ("X00") overlaps the top wall of the room (HUD is 36 px).
- Main menu: background decoration (sun / tower shapes) overlaps the title and buttons; the agent's report says visuals were verified OK.
