# Known Issues & Open Limits

Last updated: **2026-12-20** (`main` after `80031ec`, `World.SAVE_VERSION := 15`).

## 1. Optional Follow-Ups (Post Tiers 1–4)

All planned **Tier 1–4** core systems and primary UI surfaces from [docs/RESEARCH_ROADMAP.md](RESEARCH_ROADMAP.md) are implemented and verified. Remaining optional enhancements:

- **Post-death `Replay` UI viewer overlay (T3.1):** `src/sim/replay.gd` and headless CLI `tools/replay_verify.gd` are complete; an in-game post-death omniscience replay viewer overlay has not been built yet.
- **Portcullis / internal lever room archetype (T2.4):** Terrain-adaptive `ambush_choke` is implemented; a gated portcullis with internal override lever remains an optional future archetype.
- **Codex conduct-seal tab (T2.5):** Voluntary conduct mastery seals (`Untouched` / `Unmended` / `Steel Only`) appear in `Morgue.format()` and `Main._show_end()`; persistent Codex seal history remains optional.

## 2. Automated Bot & Balance Watch Items

- **Bot numbers are not human calibration:** All soak metrics (including `t1_dev_check` and earlier `balance/CHANGES.md` runs) reflect scripted bot policies on Linux, not human feel. Structured human playtesting remains open (`docs/PLAYTEST.md`).
- **Spent validation salts:** Salts recorded in `balance/validation_ledger.txt` (`balance`, `heldout`, `m6_final_validation`, `m7_final_validation`, `m9_rc1_validation`, `diffpass_validation`) must never be reused for development tuning.
- **Depth-2 Vault Enumerator & mid-boss pacing:** Historically flagged across dev/held-out runs as pacing checks; human playtest should judge whether the current arrival-level warning and progression curve feel fair.

## 3. Technical & Maintenance Debt

- **Monolith file sizes:**
  - `src/sim/world.gd` (~5,454 lines)
  - `src/ui/main.gd` (~4,852 lines)
  - `src/sim/cosmology.gd` (~856 lines)
  - `src/sim/assist.gd` (~761 lines)
  - `src/ui/map_view.gd` (~752 lines)
  - `src/ui/explain.gd` (~720 lines)
  - No blanket rewrite is planned; extract cohesive modules only when directly modifying a subsystem.
- **`SAVE_VERSION := 15` note (PR #4 reconciliation):** Local `ea8fb90` and PR #4 (`cbdffed`) both bumped `SAVE_VERSION` to `15` independently. `main` uses the `ea8fb90` schema (`covenants_state`, `rivals_state`, `desperation`) and rebuilds `affix_memory` automatically from identified items on load in `from_dict()`.
- **Dedicated screen-reader support:** Accessibility covers typography scaling (`85%–175%`), colorblind palettes, high contrast, reduced motion, instant actions, and universal `Explain` tooltips, but native screen-reader announcement bridges remain open.

## 4. External Runtime & Release Gates (`NOT_RUN`)

- **Windows runtime execution:** Export builds cleanly via `tools/export.sh windows`, runtime execution remains `NOT_RUN`.
- **Web browser IndexedDB persistence & audible audio retest:** Local headless audio-bus layout fix exists (`default_bus_layout.tres`); real browser/device audible playback and IndexedDB save persistence remain `NOT_RUN`.
- **Physical Android device re-test:** Debug APK builds and verifies signature, but physical device install/touch/kill-save testing remains `NOT_RUN`.
- **Android release signing:** Requires owner-managed keystore outside the repository.
- **Structured human playtesting:** `docs/PLAYTEST.md` remains open.
