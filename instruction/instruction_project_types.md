# Instruction: Project Types and Capability Coverage

**Version 1.0.** How one template serves **different kinds of projects** without new rules and without wasting tokens.
Any game/app named below is only a *sample* to test coverage, never a target. Read after `brief.md`, when the gameplay file does not fit a project you have seen before.

---

## 0. Method (any project)

1. **Pick the foundation** (section 1).
2. **Map each capability the gameplay file needs to a block** (section 2). Provided block -> use it. Pattern -> follow the card (section 3). Missing -> create the block (section 4).
3. **Pure logic first** (`models/`, `systems/`, `utils/`) with tests; **then** scenes/views; wiring in the `.tscn`; animation; placeholders.
4. Plan with `gameplay_to_plan.py`; verify with `run_checks.py`.

## 1. Foundation

| The project needs | Foundation | How |
|---|---|---|
| 2D world: sprites, physics, camera, rooms | `scenes/base/base_scene.tscn` (`BaseScene`: Node2D + CanvasLayer UI) | screens inherit it |
| Only UI widgets (boards, lists, forms, menus) | `scenes/base/base_ui_scene.tscn` (`BaseUIScene`: Control root) | screens inherit it; no Node2D anywhere |
| 3D world | not provided | `python tools/new_scene.py base base_scene_3d --root Node3D` mirroring `BaseScene`; keep UI/Popup/controllers the same; add the block to `docs/blocks.md` |
| Mixed (UI-heavy with a small 2D stage) | `BaseUIScene` + a 2D object scene embedded through `SubViewportContainer` or a plain instanced `Node2D` object | keep the 2D part an *object* scene |

## 2. Capability matrix

| Capability | Provided block | Notes |
|---|---|---|
| Whole-screen flow, popups, pause, settings | `SceneManager`, `PopupManager`, `BaseScene`/`BaseUIScene`, popups | ids in `SceneIds`/`PopupIds` |
| Save/load, profile, settings | `SaveManager`, `PlayerProfile`, `SettingsManager`, `Saveable` | extend `PlayerProfile.to_dict/from_dict` |
| Content tables / balancing | Definitions (`.tres`) + `data_import.py` (CSV) | R1 |
| Time-driven simulation | `SimClock` (pure, pausable, speed, save) | never read wall-clock in logic |
| Entity state | `StateMachine` (pure transition table) | customers, enemies, UI flows |
| Grid / board / rooms math | `GridMath` (cell <-> world, neighbors, bounds) | pure |
| Actor control (2D) | Commands, Brains, `CommandHandler`, `Perception`, AI behaviours, `WorldQuery`, `FactionRules` | optional; delete if unused |
| Collision / layers | `PhysicsLayers`, `Groups`, `Area2D` signals wired in `.tscn` | |
| Animation | `BaseAnimationController`, `gen_animation.py`, `spritesheet.py` (frames), Tween exception | R4 |
| Art / audio placeholders | `new_svg.py`, `spritesheet.py placeholder`, `placeholder_audio.py` | R5 |
| Audio playback | `AudioManager` (scene autoload) | |
| Input | `InputActions` + `project.godot` actions | touch/swipe, rebinding: create the block |
| Randomness | seeded `RandomNumberGenerator` injected into models | tests seed it |
| Difficulty / progression | exported `Curve` resources | |
| Localization | not provided | create the block when needed |
| Networking | not provided | out of template scope |

## 3. Pattern cards (use, do not reinvent)

| Id | When | Shape | Tests |
|---|---|---|---|
| P1 Model + view binding | any state shown on screen | `RefCounted` model emits signals; view has `set_*()`; controller connects in `setup()` with `# code-connect: model`; view->controller in `.tscn` | model unit tests; view smoke |
| P2 Instanced list/grid | rows, tiles, cards, inventory | one scene + exported `PackedScene` + `instantiate()` into a container; update by id (diff), never rebuild every tick | add/remove/update ids |
| P3 Timed spawner | enemies, traffic, customers, drops | component with a `Timer` node (wait_time in the scene), exported scene/area/curve, `_on_timer_timeout` wired in `.tscn`, seeded RNG | handler spawns; pattern fairness pure + seeded |
| P4 Tick simulation | management, idle, turn systems | `SimClock.advance(delta)` -> systems advance per tick -> models emit | N ticks => expected state |
| P5 Board/grid rules | puzzles, tactics, tile games | pure model with `GridMath`; moves return a result record (what moved/merged/spawned) for the view to animate | every rule + edge + determinism |
| P6 Runtime-computed motion | tile slide, fly-to-target, count-up | Tween as a **tagged exception** (R4): exported duration/ease, kill the previous Tween, block input while animating | logic tested without the Tween |
| P7 Save slice | progress, high score | fields in `PlayerProfile` with `to_dict`/`from_dict`; version key | round trip + missing keys |
| P8 Difficulty curve | arcade, waves, economy | `@export var curve: Curve`; pure `difficulty_at(t)` | sample points |
| P9 Spatial/directional rule | room flip, movement, merge order | separate *travel direction* from *entry side* by name; helper is a static pure function | **one test per direction + blocked case**, assert resulting position/value |

## 4. When a capability is missing: add a block (procedure)

1. Write the pure logic in `scripts/systems/` or `scripts/models/` (`RefCounted`/`Resource`), no Node access, injected dependencies.
2. Tests first/with it (`new_test.py <Class>`), then scenes via `new_scene.py`.
3. Numbers as exports/Definitions (R1); ids as constants (`scripts/constants/`).
4. Add one line to `docs/blocks.md` (create it): `Name | path | public API | tests`. Future sessions read that file instead of the code.
5. Reusable across projects? Mention it in the report as "block candidate for the template".

## 5. Samples (coverage checks only)

| Sample | Foundation | Blocks | Tests that matter |
|---|---|---|---|
| Top-down driving, dodge cars | `BaseScene` | P3 spawner, P8 curve, `PhysicsLayers`, `gen_animation`, `placeholder_audio` | run model, fair traffic pattern (seeded), collision handler |
| NES-Zelda-like rooms | `BaseScene` | actors/commands/AI, `GridMath`, rooms, P9 | every transition direction + blocked case, combat rules |
| 2048-style, Control only | `BaseUIScene` | P1, P2, P5, P6 | slide/merge table, deterministic spawn, game over/win |
| Restaurant management, Control only | `BaseUIScene` | `SimClock`, `StateMachine`, P2, P4, `data_import` | state transitions, throughput over ticks, economy, save |

## 6. Checklist

- [ ] Foundation chosen (section 1); capabilities mapped (section 2).
- [ ] `docs/blocks.md` updated for every new block.
- [ ] Pure logic + tests before scenes; `run_checks.py` exit 0.
- [ ] No unused template code (lint `DEAD`); no Godot 3 syntax (lint `GODOT3`).
