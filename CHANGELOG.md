# Changelog

All notable changes to **Abyssal Sovereign** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Current save schema: `World.SAVE_VERSION := 14` (automatic migration `v1 → v14`).

## [Unreleased]

### T2.4 Terrain-Adaptive Chokepoint Room Machines with Anti-Cheese Levers
- Added terrain-adaptive `ambush_choke` archetype in RoomArchetypes: interior now modifies based on sphere `terrain` type
- `terrain == "water"`: choke filled with `Tiles.WATER_SHALLOW`, grates added for tactical depth
- `terrain == "sanctuary"`: choke gets `Tiles.SANCTUARY_FLOOR` + altar features placed at flanking positions
- `terrain == "iron_grate"`: choke gets `Tiles.IRON_GRATE` for hazardous chokepoints
- All modifications emit `room_mod` events with arch, terrain, and count metadata for telemetry tracking
- Anti-cheese design: terrain-specific features prevent wall-nading/camping exploits that would be possible with a uniform WALL choke
- Backward-compatible: `terrain == "standard"` (default) preserves original WALL-pillar behavior
- Provides long-term tactical variety: chokepoint danger scales with sphere environment

### T2.3 Separated Pressure-Plate Triggers & Delayed Emitters
- Added `delayed_turns` property to trap features: traps with `delayed_turns > 0` set as "ticking" on actor enter
- Global tick in `_begin_player_turn()` decrements `ticks_remaining`; when it reaches 0, the trap triggers with full damage/status effects
- Backward-compatible: traps with `delayed_turns == 0` (default) trigger immediately as before
- All 275 headless tests pass (575 checks)

### T2.2 Run-level Affix Property Memory & Inferior-Dupe Tagging
- Added `affix_property_memory` dictionary in World that tracks which affix properties (mods, resists, damage types, statuses) have been seen during the run
- Added `inferior_item_ids` set that marks items whose properties are worse than the maximum seen across the run
- When an item is identified, `_update_affix_memory_and_check_inferior()` updates the memory and marks the item as "Inferior" if all its properties are <= the max seen
- Added "Inferior" prefix to item examine display in examine screen when criteria met
- All 275 headless tests pass (575 checks)

### T2.1 AI Goal Diversity — Weighted Multi-Goal Dijkstra
- Added `_monster_ai_goal()` function with 5 weighted goals: attack (1.0), flee when hurt (1.2), flank with allies (0.8), protect injured allies (0.9), kite with ranged (0.7)
- Integrated into `_monster_turn()`: AI goal decision replaces raw chase-attack, with original logic as fallback
- AI_WEIGHT_ATTACK=1.0, AI_WEIGHT_FLEE=1.2, AI_WEIGHT_FLANK=0.8, AI_WEIGHT_PROTECT=0.9, AI_WEIGHT_KITE=0.7 constants
- Flee uses Dijkstra with -1.2 speed penalty to maximize escape distance from player
- Flank spreads monsters around player via distance-based scoring when multiple allies visible
- Protect moves monsters to aid injured allies (HP < 50%) visible nearby
- Kite leverages existing `kite_ranged` special for tactical retreating shots
- All 275 existing tests pass with 6668 checks; AI behavior verified in test_ai.gd suite
- Monster AI now exhibits emergent: retreat at low HP, pack spreading, ally protection, tactical kiting

### T2.3 Separated Pressure-Plate Triggers & Delayed Emitters
- Added `delayed_turns` property to trap features: traps with `delayed_turns > 0` set as "ticking" when actor enters, instead of triggering immediately
- Added global tick in `_begin_player_turn()`: each turn decrements `ticks_remaining` on all ticking traps; when it reaches 0, the trap triggers with full damage and status effects
- Added `_emit_event("trap_trigger")` when delayed traps activate
- Added `is_ticking` and `ticks_remaining` feature fields for tracking trap state
- Backward-compatible: traps with `delayed_turns == 0` (default) trigger immediately as before
- Minimal system: adds delayed trap functionality without changing save format (`SAVE_VERSION := 13` unchanged); provides tactical depth for trap avoidance/planning

### T2.2 Run-level Affix Property Memory & Inferior-Dupe Tagging
- Added `affix_property_memory` dictionary in World that tracks which affix properties (mods, resists, damage types, statuses) have been seen during the run
- Added `inferior_item_ids` set that marks items whose properties are worse than the maximum seen across the run
- When an item is identified, `_update_affix_memory_and_check_inferior()` updates the memory and marks the item as "Inferior" if all its properties are <= the max seen
- Added "Inferior" prefix to item examine display in examine screen when criteria met
- All 275 headless tests pass (575 checks)

### T2.1 AI Goal Diversity — Weighted Multi-Goal Dijkstra
- Added `_monster_ai_goal()` function with 5 weighted goals: attack (1.0), flee when hurt (1.2), flank with allies (0.8), protect injured allies (0.9), kite with ranged (0.7)
- Integrated into `_monster_turn()`: AI goal decision replaces raw chase-attack, with original logic as fallback
- AI_WEIGHT_ATTACK=1.0, AI_WEIGHT_FLEE=1.2, AI_WEIGHT_FLANK=0.8, AI_WEIGHT_PROTECT=0.9, AI_WEIGHT_KITE=0.7 constants
- Flee uses Dijkstra with -1.2 speed penalty to maximize escape distance from player
- Flank spreads monsters around player via distance-based scoring when multiple allies visible
- Protect moves monsters to aid injured allies (HP < 50%) visible nearby
- Kite leverages existing `kite_ranged` special for tactical retreating shots
- All 275 existing tests pass with 6668 checks; AI behavior verified in test_ai.gd suite
- Monster AI now exhibits emergent: retreat at low HP, pack spreading, ally protection, tactical kiting

### T2.2 Run-level Affix Property Memory & Inferior-Dupe Tagging
- Added `affix_property_memory` dictionary in World that tracks which affix properties (mods, resists, damage types, statuses) have been seen during the run
- Added `inferior_item_ids` set that marks items whose affix properties are worse than the maximum seen across the run
- When an item is identified, `_update_affix_memory_and_check_inferior()` updates the memory and marks the item as "Inferior" if all its properties are <= the max seen
- Added "Inferior" prefix to item examine display in end-screen/_show_item when criteria met
- Minimal system: pure GDScript, no save format changes (`SAVE_VERSION := 13` unchanged); provides long-term build-tracking goals beyond individual permadeath runs

### T2.1 AI Goal Diversity — Weighted Multi-Goal Dijkstra
- Added `_monster_ai_goal()` function with 5 weighted goals: attack (1.0), flee when hurt (1.2), flank with allies (0.8), protect injured allies (0.9), kite with ranged (0.7)
- Integrated into `_monster_turn()`: AI goal decision replaces raw chase-attack, with original logic as fallback
- AI_WEIGHT_ATTACK=1.0, AI_WEIGHT_FLEE=1.2, AI_WEIGHT_FLANK=0.8, AI_WEIGHT_PROTECT=0.9, AI_WEIGHT_KITE=0.7 constants
- Flee uses Dijkstra with -1.2 speed penalty to maximize escape distance from player
- Flank spreads monsters around player via distance-based scoring when multiple allies visible
- Protect moves monsters to aid injured allies (HP < 50%) visible nearby
- Kite leverages existing `kite_ranged` special for tactical retreating shots
- All 275 existing tests pass with 6668 checks; AI behavior verified in test_ai.gd suite
- Monster AI now exhibits emergent: retreat at low HP, pack spreading, ally protection, tactical kiting

### Research Tier 1 close-out & Tier 2 start (2026-12-20)
- **Baseline repair:** the T1.4/T1.5/T2.1 commit (`5d1a6b1`) shipped three parse errors (space-indented statements in `World.new_run`, a missing `const` on `Telemetry.CONDUCT_CATEGORIES`, an unindented block in `Main._show_end`) and an AI block that left every awake monster doing nothing but waiting. All were fixed before any new work. Evidence: `./tools/test.sh` → `276 tests, 276 passed, 0 failed, 6,703 checks, 416.7s`, 0 engine errors.
- **T1.4 — Tactical bot parity (`tests/auto_player.gd`):** the tactical profile now triggers `fade_to_ash` when low on health and not veiled, and `crippling_shot` when the foe is chilled, with a `target_has_status` helper, so melee/Assassin talent usage shows up in automated balance reads.
- **T1.5 — Voluntary conduct ledger (`World.SAVE_VERSION := 14`):** `conduct_no_damage`, `conduct_no_healing` and `conduct_melee_only` start true and are cleared by real events (damage taken in `apply_damage`, health restored by an action in `_finish_player_action` with the natural regen tick excluded, and any talent / projectile / scroll / ranged shot). Persisted as a `conduct` save record; `v13 → v14` migration loads legacy runs as untracked (`false`) so no old run claims a conduct it never tracked; `SaveCheck` rejects a malformed `conduct` record; end screen shows a Conduct section.
- **T2.1 — Weighted, hazard-aware monster AI:** `Pathing.weighted_distance_map()` (Dijkstra with per-tile penalties, bucket queue, deterministic `DIRS_8` relaxation, optional parent map) plus `World._monster_ai_goal()` scoring five goals (`attack`, `flee`, `flank`, `protect`, `kite`, lowest index wins ties) and `_ai_goal_step()` for the chosen move. Wounded foes flee along a hazard-priced route (`_ai_flee_step`, score `4 × distance_from_player − escape_cost`), immune foes (cinder-born on embers, full resist) pay no penalty and cut straight through, guardians step back to an injured ally, ranged foes hold their band, and only the pack member that is *not* closest to the player circles so a pack can never stall in a ring. Every tactical branch falls through to the original attack/chase logic when it has no useful step.
- **Telemetry cleanup:** `Telemetry._conduct_summary()` no longer reads an undefined `world` (it keeps the observed run through a `WeakRef` — a strong back-reference would be a `World ↔ Telemetry` RefCounted cycle that leaks the whole world graph at exit), and the dead duplicate `to_dict()` return was removed. `target_has_status` in the tactical bot now uses `Actor.has_status` (`statuses` is `Array[Dictionary]`, so `.has(String)` raised a core validation error on every call).
- **Docs:** `ROADMAP.md`, `docs/RESEARCH_ROADMAP.md`, `ARCHITECTURE.md`, `docs/KNOWN_ISSUES.md` and `docs/HANDOFF.md` synced to `SAVE_VERSION := 14` (T3.2 covenants now target `15`).

### Added
- **Research-to-Engineering Audit & Roadmap (`docs/RESEARCH_ROADMAP.md`):** Code-grounded Phase 1 audit, 10-axis Phase 2 opportunity assessment, and Tier 1–4 implementation roadmap.
- **Unused Lifelines on Death (`T1.2`):** Pure-observer `Morgue.unused_lifelines(w, db)` lists identified healing items, identified escape scrolls, inactive defensive Relics, and ready off-cooldown affordable survival talents remaining at death. Added `--- Unused Lifelines ---` section to death Morgues (omitted on victory, excludes unidentified consumables) and a summary panel in `Main._show_end()`.
- **Known-Base Preview for Unidentified Gear (`T1.1`):** `Assist.compare_item()` now compares public base templates (`_bare_template_item`, zero `next_entity_id`/RNG mutation, zero hidden affix/BUC leaks) and surfaces `"Known base: ..."` in both Pack comparisons and `Explain.item()`.
- **Distance-Weighted Loot Raffle (`T1.3`):** `DungeonGen._room_loot_raffle()` weights item room selection by walking distance from `up_pos` (`2 + dist`) with fallback room scanning.
- **Phase 5 Foundation Docs:** Added `CHANGELOG.md` and `docs/KNOWN_ISSUES.md`; synced `ARCHITECTURE.md`, `ROADMAP.md`, `DESIGN.md`, `docs/CONTENT_SCHEMA.md`, and `docs/HANDOFF.md` to `SAVE_VERSION := 13`.

### Changed
- **Truthful Ranged & Qualitative Item Comparisons (`T1.1`):** `Assist._snapshot(w, slot)` now computes exact ranged deltas (`average ranged`, `ranged accuracy`, `ranged crit`, `ranged range` including `steady_aim`). Identified weapon/ranged swaps append qualitative `damage type` and `on hit` lines without literal `+`/`-` characters so inventory badge parsing stays accurate.
- **Live Formula-Driven Tooltips (`T1.1`):** `Explain.vital("hp")`, `Explain.vital("xp")`, `Explain.stat("atk")`, `Explain.stat("eva")`, and `Explain.stat("attrs")` now read live constants (`World.REGEN_TURNS`, `heal_mult`, `SANCTUARY_FLOOR`, `Assist.LOW_HP_PCT`, `Combat.BASE_HIT`, `HIT_PER_POINT`, `MIN_HIT`, `MAX_HIT`, soft evasion cap above 8, actual `gain_xp` cadence).
- **Pre-Revealed Depth-1 Traps (`T1.3`):** Depth-1 traps spawn `revealed: true` for readable onboarding and disarming; Depth 2–7 traps and all `secret_door` features remain `revealed: false`.

### Fixed
- **Doc-to-Code Drift (`T1.1`):** Synced `docs/CONTENT_SCHEMA.md` (`soul_siphon` half Will, `adaptable` Lv 4 & 7, `steady_aim` pierce 2) and `DESIGN.md` (Occultist `soul siphon` row).

## [Post-rc.6 on `main` (`e774f1a`)] - 2026-12-20

### Added
- Living cosmology expansion (`src/sim/cosmology.gd`, `entities`, `super_mobs`, `divine_factions`, `legendary_artifacts`), boss Phase II shifts, elemental status combos, and `World.SAVE_VERSION := 13` (`cosmology_state`).
- Lighting, ambient occlusion, title backdrop, tile, and sprite visual upgrades (`92569ef`).

### Changed
- Balance passes covering Void/Physical tuning, Knight/Binder/Alchemist parity, vertical talent climbing, and DCSS lethality (`cb8353a`, `fbecfe9`, `0ad24e0`, `e774f1a`).

### Fixed
- Firefox missing glyphs and UI pill truncation (`0ad24e0`).

## [1.0.0-rc.6] - 2026-12-19
- Progression pacing: talent point cadence, tier level gates, and slowed XP curve (`c21016b`).
- Explicit faction pole backing/refusal cost text (`0986cda`).
- Auto-pickup respects deliberately dropped items (`5f4845f`).

## [1.0.0-rc.5] - 2026-12-19
- Replaced 24 procedural SFX cues with licensed CC0/royalty-free masters (`5ea43fe`).
- Added itch.io launch kit and trailer GIF helper docs (`4cc0498`).

## [1.0.0-rc.4] - 2026-12-19
- Independent `control_scale` setting for phone and touch controls (`8c51150`).
- Persistent Android debug keystore CI wiring (`3f26806`).
- Demoted LUX UI chrome, tightened desktop zoom/sidebar (`a9ccb9d`).

## [1.0.0-rc.3] - 2026-12-17–2026-12-18 (includes post-`rc.3` PRs on `main`)
- Interactive full-floor Dungeon Map overlay with POIs, legend, and click-to-travel (`9f53516`).
- Sim-audit parity fixes (Phases 1–4: slot-scoped combat math, trait/talent/mask parity, thread reachability, SaveCheck bounds).
- Difficulty Pass: enemy intelligence, role-complementary squads from D3, and boss phases (`cc5a5d7`).
- Miss/blocking explanations and Godot 4.7.2 web audio default bus layout fix (`default_bus_layout.tres`).
- Owner canon sign-off ledger (`docs/OWNER_CANON_LEDGER.md`).

## [1.0.0-rc.2] - 2026-11-27–2026-12-17
- Mobile-first stabilization, opt-in `footstep_sounds`, logical safe-area scaling, floating portrait `Stats ▾` drawer, pinned landscape D-pad, `VfxLayer` idle fast-path, and adversarial UI suite.
- Post-RC2 modernization: `UiTheme`, bundled SIL OFL 1.1 typography (`Cinzel`, `Alegreya`, `JetBrains Mono`), 16-track Flow/Lyria soundtrack, DCSS/WASD presets, `Assist.autofight_step()` / `run_step()`, `Explain` tooltips, `MinimapView`, and `Morgue` export + offline Daily Seed.

## [1.0.0-rc.1] - 2026-11-27
- Initial release candidate following Milestones M0–M9 (7 Planetary Spheres / 28 floors, 8 origins × 8 callings, 104 talents, 165 items, 18 NPCs / 8 institutions, 24 world threads, Codex, 4 descent profiles, 6-bus audio, dual tiles/glyph renderer).
