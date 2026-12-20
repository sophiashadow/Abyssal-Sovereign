# Known Issues & Open Limits

Last updated: **2026-12-20** (after Milestone T1-M1, `World.SAVE_VERSION := 13`, baseline `e774f1a`).

## 1. Gameplay & AI Limits (Tracked in [docs/RESEARCH_ROADMAP.md](RESEARCH_ROADMAP.md))

- **Unweighted monster pathing & 1-step greedy kiting:** Monsters use unweighted BFS and local 1-step retreat checks (`src/sim/pathing.gd`, `src/sim/world.gd`), so ranged foes can still corner themselves or route inefficiently around floor hazards. Tracked under **T2.1** (weighted multi-goal & flee Dijkstra AI).
- **No run-level affix rune memory / inferior-dupe tagging:** Players must compare repeated identified drops manually in the Pack. Tracked under **T2.2**.
- **No command-log replay viewer:** Runs are deterministic via PCG32 + pure `World`, but no player-facing replay recorder or omniscience post-mortem viewer exists yet. Tracked under **T3.1**.
- **Static room traps & shrines:** Traps and shrines are point features; coupled pressure-plate/delayed-emitter machines and internal anti-cheese levers are planned under **T2.3**–**T2.4**.
- **No `user://mods/` pack discovery UI:** `ContentDB.load_pack()` supports override packs internally, but a user-facing loader and standalone headless validator CLI remain planned under **T3.4**.

## 2. Automated Bot & Balance Watch Items

- **`AutoPlayer` melee/Assassin talent gap:** `tests/auto_player.gd` under-uses melee/Assassin active talents (`flurry`, `shadow_step`, `arterial_cut`, `coup_de_grace`), biasing automated balance reads against melee/stealth callings. Tracked under **T1.4**.
- **Bot numbers are not human calibration:** All soak metrics (including `t1_dev_check` and earlier `balance/CHANGES.md` runs) reflect scripted bot policies on Linux, not human feel. Structured human playtesting remains open (`docs/PLAYTEST.md`).
- **Spent validation salts:** Salts recorded in `balance/validation_ledger.txt` (`balance`, `heldout`, `m6_final_validation`, `m7_final_validation`, `m9_rc1_validation`, `diffpass_validation`) must never be reused for development tuning.
- **Depth-2 Vault Enumerator & mid-boss pacing:** Historically flagged across dev/held-out runs as pacing checks; human playtest should judge whether the current arrival-level warning and progression curve feel fair.

## 3. Technical & Maintenance Debt

- **Monolith file sizes:**
  - `src/sim/world.gd` (~4,667 lines)
  - `src/ui/main.gd` (~4,637 lines)
  - `src/sim/cosmology.gd` (~856 lines)
  - `src/ui/map_view.gd` (~752 lines)
  - `src/ui/explain.gd` (~716 lines)
  - `src/sim/assist.gd` (~717 lines)
  - No blanket rewrite is planned; extract cohesive modules only when directly modifying a subsystem.
- **Dedicated screen-reader support:** Accessibility covers typography scaling (`85%–175%`), colorblind palettes, high contrast, reduced motion, instant actions, and universal `Explain` tooltips, but native screen-reader announcement bridges remain open.

## 4. External Runtime & Release Gates (`NOT_RUN`)

- **Windows runtime execution:** Export builds cleanly via `tools/export.sh windows`, runtime execution remains `NOT_RUN`.
- **Web browser IndexedDB persistence & audible audio retest:** Local headless audio-bus layout fix exists (`default_bus_layout.tres`); real browser/device audible playback and IndexedDB save persistence remain `NOT_RUN`.
- **Physical Android device re-test:** Debug APK builds and verifies signature, but physical device install/touch/kill-save testing remains `NOT_RUN`.
- **Android release signing:** Requires owner-managed keystore outside the repository.
- **Structured human playtesting:** `docs/PLAYTEST.md` remains open.
