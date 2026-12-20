# Research-to-Engineering Audit & Roadmap

**Repository:** `Abyssal-Sovereign` (Godot `4.7.2.stable`, `GL Compatibility`, typed GDScript; audit baseline `SAVE_VERSION := 13`, current `main` `SAVE_VERSION := 15` at `2099996`)  
**Baseline commit:** `e774f1a` (`feat(cosmology+combat): living mythology expansion, boss Phase II shifts, combos & balance pass`)  
**Implementation status:** **ALL Tiers 1–4 milestones, UI wiring, bulk QoL, and optional follow-ups are IMPLEMENTED** (including `"portcullis_chamber"` + `"override_lever"`, persistent Codex conduct seals & `"Seals"` tab, and live `Replay` recorder + post-run omniscience Replay viewer overlay). Only external runtime/hardware/playtest gates remain open.  
**Source dossier:** *The Anatomy of Exceptional Roguelikes, Roguelites, and Systemic Indie Games* (67-page research synthesis covering traditional roguelikes, roguelites, systemic sims, PCG, AI, UX/readability, balance telemetry, and indie maintainability).  
**Date:** 2026-12-20

This document translates applicable research findings into concrete, data-driven, reversible engineering milestones that preserve the game's identity (offline, turn-based, deterministic, liturgical-occult traditional roguelike).

---

## Phase 1 — Research-to-Repository Audit

### 1.1 Existing Systems Inventory

| Layer | Files | Responsibility | Status |
|---|---|---|---|
| Core (`src/core/`) | `rng.gd`, `grid.gd`, `dice.gd`, `palette.gd` | PCG32 deterministic RNG (`get_state_string`, FNV-1a `derive`), 8-way grid math, dice parsing/rolling | Mature, pure `RefCounted` |
| Content (`src/content/`) | `content_db.gd`, `content_schema.gd` | JSON loader with multi-pack override support (`load_pack`), strict schema validation, fingerprint hashing | Mature; 14+ content kinds |
| Generation (`src/gen/`) | `dungeon_gen.gd`, `room_archetypes.gd` | Seeded rooms-and-corridors PCG, guaranteed connectivity, role-based squads (D3+), elites ramp, ecology & room archetypes | Functional; uniform loot room pick & hidden D1 traps |
| Simulation (`src/sim/`) | `world.gd` (4,667 lines), `actor.gd`, `item.gd`, `affixes.gd`, `combat.gd`, `ecology.gd`, `pathing.gd`, `cosmology.gd` (856 lines), `assist.gd` (648 lines), `morgue.gd`, `codex.gd`, `telemetry.gd`, `traits.gd`, `tiles.gd`, `masks.gd`, `item_sets.gd`, `difficulty.gd`, `hints.gd` | Complete turn-based energy scheduler, combat, statuses, elemental combos, Boss Phase II, cosmology, 28 floors (7 spine + 21 branches), 8 two-pole factions, 18 NPCs, 24 threads, save/load & `v1 -> v13` migration | Deep and feature-rich; `world.gd` has monolith debt |
| Persistence (`src/persistence/`) | `save_io.gd`, `save_check.gd`, `morgue_io.gd`, `codex_io.gd` | Atomic save/load with structural validator (`SaveCheck`), plain-text Morgue archiving, persistent non-power Codex | Solid; single permadeath slot |
| Presentation (`src/ui/`) | `main.gd` (4,621 lines), `map_view.gd` (752 lines), `explain.gd` (703 lines), `game_settings.gd`, `ui_theme.gd`, `audio_mgr.gd` | Tiles + CP437 glyph modes, colorblind palettes, touch dock, floating tooltips, minimap/dungeon map/atlas, 6-bus audio | Polished; `main.gd` has monolith debt; several stale tooltip strings in `explain.gd` |
| Verification (`tests/`, `tools/`) | `run_tests.gd`, 15+ `test_*.gd` suites, `auto_player.gd`, `soak.gd`, `verify.sh`, `ui_smoke.gd`, `ui_rc2_adversarial.gd`, `m8_smoke.gd`, `m8_perf_bench.gd` | Headless deterministic tests, save migration matrix (`v1 -> v13`), tactical soak harness, 3-viewport UI smoke & adversarial checks, perf benchmark | Strong CI backbone |

### 1.2 Existing Mechanic Inventory

- **Character builds:** 8 origins (`species`), 8 callings (`classes`), 104 talents across 24 trees (Tier 1–3 actives and passives), 4 resource types (Stamina, Resonance, Poise, etc.), attribute progression (Might, Agility, Will), Mask Stances (Bare Face, Nyx, Eris, Lilith, Lux Venefica) with risk clock.
- **Equipment & items:** 165 base items, 46 affixes, 12 item sets, 26 artifacts, 16 Relic items with Work/Transmute duality, Blessed/Uncursed/Cursed (`buc`) states, unidentified consumables/gear with run-specific aliases, `scroll_of_identify`, `scroll_of_unbind`.
- **Combat & hazards:** Melee + ranged (`Combat.resolve`, `Combat.resolve_ranged`), soft evasion cap (`8 + (eva - 8) / 2`), defense piercing (`infernal_blood`, `steady_aim`), 5 elemental/physical damage types, 51+ statuses, 8 elemental combo reactions (Thermal Shock, Steam, Seal Break, Eclipse, Ignite, Quench, Shatter, Glare), Boss Phase II shifts & telegraphed slams, 4 hazard tiles (`ASH_EMBER`, `RIME_ICE`, `MIASMA`, `SOLAR_GLARE`).
- **World & cosmology:** 28 floors (7 Planetary Sphere spine + 21 regional branches), Eight Chains Subjugation clock, Way of Return / Serpent's Way / Apotheosis axes (4 Victory endings, 3 named Loss types), 46 mythic entities, 12 super-mobs, 8 divine factions, 18 legendary artifacts, 4 Contracts.
- **Player agency & UX:** Safe Auto-Explore, cautious Auto-Fight, `Assist.compare_item` with `[▲]`/`[▼]` badges, inventory sort/filter/search, Look cursor & POI dungeon map, `Explain` hover/focus tooltip registry, onboarding hints, offline Daily Seed, Morgue auto-save + clipboard export, zero-power Codex.

### 1.3 Architecture Assessment

- **Strength:** Strict simulation purity — `src/core/`, `src/content/`, `src/gen/`, `src/sim/`, and `src/persistence/` are 100% `RefCounted`, Node-free, rendering-free, input-free. All randomness flows through PCG32 `Rng` with FNV-1a derived sub-streams (`"play"`, `"floor:N"`, `"atlas"`, `"threads"`, `"cosmology"`, `"cosmo_floor:" + fid`, `"threat:" + fid + ":" + expires_turn`).
- **Strength:** Content-driven JSON schemas (`14+` kinds) with `ContentDB.load_pack()` override support and `ContentSchema` validation tests (`test_content.gd` checks every doc field and trait!).
- **Weakness:** Monolith concentration in `src/sim/world.gd` (4,667 lines) and `src/ui/main.gd` (4,621 lines) increases review cost and coupling when adding systemic mechanics.
- **Weakness:** `explain.gd` duplicates several simulation formulas as hardcoded prose strings (`REGEN_TURNS`, `LOW_HP_PCT`, hit-chance bounds, XP level-up cadence), causing silent drift when `world.gd` or `combat.gd` changes.
- **Weakness:** `balance/validation_ledger.txt` tracks spent salts strictly, which is great discipline, but `docs/HANDOFF.md`, `ARCHITECTURE.md`, `ROADMAP.md`, and `DESIGN.md` drifted behind `e774f1a` (`SAVE_VERSION := 13`, `soul_siphon`, `adaptable`, `steady_aim`).

### 1.4 Missing Capabilities (from Dossier)

1. **Ranged & qualitative equipment comparison** (`Assist.compare_item` ignores `ranged` weapon stats and qualitative damage-type / on-hit status changes).
2. **Post-death diagnostic reflection ("Unused Lifelines")** — `Telemetry` tracks `heals_in_pack`, but players never see unused identified heals, escape scrolls, defensive Relics, or off-cooldown survival talents on the death screen or Morgue.
3. **Weighted / multi-goal Dijkstra AI** — monsters use unweighted BFS and 1-step greedy kiting (`pathing.gd`, `world.gd:3583`), causing predictable cornering and poor hazard navigation.
4. **Run-level item/affix discovery memory & inferior-dupe tagging** — players cannot easily spot duplicate lower-stat gear or see previously witnessed affix properties across a run.
5. **Separated environmental cause-and-effect machines** — traps and shrines are single-tile point features; there are no pressure-plate triggers coupled to delayed emitters or terrain-adaptive chokepoint mechanisms with anti-cheese levers.
6. **Voluntary conduct tracking & mastery seals** — no passive ledger tracking self-imposed challenges (e.g., Bare Face only, no False Light, zero transmutations) for Morgue/Codex prestige.
7. **Deterministic command-log replay** — PCG32 + pure `World` makes replay recording cheap, yet no action-log recorder or omniscience post-mortem replay viewer exists.
8. **Player-facing mod pack loader & validator CLI** — `ContentDB.load_pack()` exists internally, but there is no `user://mods/` discovery or standalone headless validator for third-party packs.

### 1.5 Underdeveloped Mechanics

- **Unidentified gear readability:** `Assist.compare_item` returns zero comparison info for unidentified equippables, hiding even the *public* base template stats (e.g., comparing a known mace vs. an unidentified longsword base).
- **Early-floor teaching via terrain:** Depth-1 traps start `revealed: false`, forcing new players to learn trap rules by hitting invisible hazards instead of seeing an armed Depth-1 trap and reading/disarming it.
- **Loot risk-reward gradient:** `DungeonGen` picks loot rooms uniformly from `0..rooms.size()-1`, putting equal loot weight in the safe spawn room (`rooms[0]`) as in deep far rooms.
- **Tactical bot parity:** `tests/auto_player.gd` under-uses melee/Assassin active talents (`flurry`, `shadow_step`, `arterial_cut`, `coup_de_grace`), biasing automated balance reads against melee/stealth callings.
- **Cosmology / faction feedback loops:** `cosmology.gd` and 8 two-pole factions exist, but deeper conduct-driven patron covenants, opt-in curse bargains, and myth-rewriting artifact biographies are not yet wired into systemic play.

### 1.6 Technical Constraints

- **Offline & deterministic:** Zero network calls, zero wall-clock or frame-rate dependencies inside sim, ordered iteration only.
- **Save compatibility:** `World.SAVE_VERSION := 13` with chained migrations `v1 -> v13`. Tier 1 Milestone 1 MUST keep `SAVE_VERSION := 13` (zero schema churn).
- **Badge parsing contract:** `src/ui/main.gd:4334–4341` determines `[▲]` / `[▼]` inventory badges by scanning `Assist.compare_item` lines for `"+"` and `"-"`. Qualitative comparison lines MUST avoid literal `+`/`-` characters (including `->` or hyphenated words like `non-physical`).
- **Test contracts:**
  - `tests/test_m7_assist.gd:330` requires `res["unknown"] == true` and `"Unidentified"` in `lines[0]`.
  - `tests/test_content.gd:92–100` enforces that every schema heading, field backtick, and trait backtick exists in `docs/CONTENT_SCHEMA.md`.
  - `tests/test_morgue.gd` requires `Morgue.format()` to preserve RNG state and omit `"Slain by"` on victory.
  - `tests/test_dungeon.gd` enforces full reachability, intact outer walls, zero monsters in `rooms[0]`, and `Tiles.FLOOR` spawns.
- **Salt hygiene:** Never run dev checks on salts listed in `balance/validation_ledger.txt` (`balance`, `heldout`, `m6_final_validation`, `m7_final_validation`, `m9_rc1_validation`, `diffpass_validation`).
- **External `user://` isolation:** `tools/ui_smoke.gd` and `tools/ui_rc2_adversarial.gd` write to live `user://`; always back up and restore around `verify.sh`.

### 1.7 Opportunities for Improvement

1. Fix truthfulness gaps immediately (`Assist`, `Explain`, `CONTENT_SCHEMA.md`, `DESIGN.md`) so players can trust every number on screen.
2. Turn every death into a sharper teaching moment via non-spoiling `Unused Lifelines`.
3. Improve Depth-1 onboarding and exploration pull via pre-revealed D1 traps and distance-weighted loot raffles.
4. Upgrade monster tactical quality via weighted Dijkstra maps and hazard-aware kiting.
5. Leverage existing determinism (`Rng` + pure `World`) for command-log replay and `ContentDB.load_pack()` for safe user mod packs.
6. Establish living Phase 5 documentation (`CHANGELOG.md`, `docs/KNOWN_ISSUES.md`, synced `ARCHITECTURE.md` / `ROADMAP.md` / `docs/HANDOFF.md`).

### 1.8 Features That Should NOT Be Added

| Dossier Pattern | Why Rejected for `Abyssal-Sovereign` |
|---|---|
| **Meta-progression stat/power unlocks** | Violates core roguelike fairness identity; Codex MUST stay zero-power (cosmetic/record only). |
| **Online leaderboards / live multiplayer / telemetry upload** | Violates 100% offline privacy & determinism contract. Daily Seed stays local and offline. |
| **Real-time action timers / reflex QTEs** | Breaks turn-based tactical accessibility and mobile/instant-action support. |
| **Full architectural rewrite of `world.gd` or `main.gd`** | High regression risk for zero player-facing gain; extract narrowly only when touching a cohesive subsystem. |
| **Artificial difficulty multipliers / bullet-sponge scaling** | Already explicitly rejected in `Difficulty` design; prefer role composition, elites, and hazard/economy pressure. |
| **Unidentified item spoilers in tooltips or Morgue** | Undermines witness/identification risk-reward loop. |
| **RNG-driven uncounterable instakills** | Violates telegraphing and tactical counterplay principles (keep telegraphs and `deathless` / lifeline agency). |
| **Procedural LLM-generated lore at runtime** | Breaks offline, deterministic, cohesive literary voice and testability. |

### 1.9 Existing Strengths Worth Preserving

- 100% pure, headless-testable, deterministic simulation (`RefCounted`, PCG32 + FNV-1a).
- Comprehensive `v1 -> v13` save migration test matrix and `SaveCheck` validation.
- Two-mode presentation (32×32 tiles + CP437 glyphs), colorblind palettes, and mobile touch dock parity.
- Strong CI/verification culture (`verify.sh`, `m8_smoke.gd`, `m8_perf_bench.gd`, `soak.gd`, `validation_ledger.txt`).
- Distinctive occult-liturgical identity (Eight Chains, Masks, False Light / Reckoning, Way of Return / Serpent's Way, Apotheosis, Unwritten Door).
- Zero-power Codex and explicit anti-spoiler discipline.

---

## Phase 2 — Opportunity Assessment (10-Axis Matrix)

Scale: **L** = Low, **M** = Medium, **H** = High. Priority favors high player value relative to engineering cost and low regression/save risk.

| ID | Feature | Tier | Player Exp | Depth | Replay | Emergent | Impl Cost | Perf Cost | Balance Risk | Maint Burden | Dependencies | Identity Fit |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **T1.1** | Truthful pre-commit deltas & live tooltip parity (`Assist` ranged + qual + known-base; `Explain` live constants; doc sync) | T1 (M1) | H | M | L | L | L | Negligible | None | L (reduces drift) | None | H |
| **T1.2** | Unused Lifelines in Morgue & death screen (zero-spoiler) | T1 (M1) | H | M | M | L | L | Negligible | None | L | None | H |
| **T1.3** | Pre-revealed D1 traps & distance-weighted loot raffle | T1 (M1) | H | M | M | L | L | Negligible | L | L | None | H |
| **T1.4** | Early-floor safe-entrance audit & tactical bot melee/Assassin talent parity | T1 | M | M | M | L | L | None (test-only) | L (improves readings) | L | None | H |
| **T2.1** | Weighted multi-goal & `-1.2` flee Dijkstra AI w/ hazard-immunity overrides | T2 | H | H | H | H | M | L–M | M | M | None | H |
| **T2.2** | Run-level affix ("rune") property memory & inferior-dupe tagging | T2 | H | M | M | L | M | Negligible | L | L | T1.1 | H |
| **T2.3** | Separated pressure-plate triggers & delayed emitters | T2 | M | H | H | H | M | L | M | M | `Ecology` | H |
| **T2.4** | Terrain-adaptive chokepoint room machines w/ anti-cheese internal levers | T2 | M | H | H | H | M | L | M | M | T2.3, `RoomArchetypes` | H |
| **T2.5** | Voluntary conduct tracking & deep-Sphere mastery seals | T2 | M | M | H | L | M | Negligible | None | L | `Morgue`, `Codex` | H |
| **T3.1** | Deterministic command-log recorder & omniscience replay viewer | T3 | H | M | H | M | H | L (write) | None | M | Pure `World` | H |
| **T3.2** | Conduct-driven patron covenants & opt-in curse-lock bargains | T3 | H | H | H | H | H | Negligible | H | M | `Cosmology`, `SAVE_VERSION` 15 | H |
| **T3.3** | Coarse-tick autonomous rival delvers leaving footprints | T3 | M | H | H | H | H | M | M | H | T2.1, `World` | M–H |
| **T3.4** | Declarative `user://mods/` pack loader & headless validator CLI | T3 | M | M | H | H | H | Negligible | L | M | `ContentDB`, `ContentSchema` | H |
| **T4.1** | Depth-capped Fallen Exile echo encounters | T4 | M | M | H | M | M–H | Negligible | M | M | `Morgue`, `Codex` | H |
| **T4.2** | Causal mythic artifact biography rewriting | T4 | M | M | M | M | M | Negligible | None | M | `Cosmology`, `Item` | H |
| **T4.3** | Diegetic oath-burning desperation escape & auditor-hunter | T4 | H | H | H | H | H | L | H | M | T2.1, `Cosmology` | H |
| **T4.4** | Post-death 15-turn "Witness the Labyrinth" autonomous epilogue | T4 | M | L | M | M | M | L | None | L | T2.1 | H |

---

## Phase 3 — Implementation Roadmap (Tiers 1–4)

### Tier 1 — Immediate Improvements

#### T1.1 — Truthful Pre-Commit Deltas & Live Tooltip Parity *(Milestone T1-M1 — IMPLEMENTED)*
- **Design spec:**
  - Extend `Assist._snapshot(w, slot)` to compute exact ranged stats (`avg_ranged` in tenths including `r_dmg_bonus`, `ranged_accuracy`, `ranged_crit`, `ranged_range` incl. `steady_aim`) when `slot == "ranged"`. Keep `avg_melee` for non-ranged slots.
  - Extract `Assist._diff_snapshots(before, after)` and `Assist._bare_template_item(template_id)` (never touches `next_entity_id` or `rng`).
  - For unidentified equippables, preserve `unknown: true` and `"Unidentified"` in `lines[0]`, and append `"Known base: ..."` in `lines[1]` comparing public base templates only (zero hidden affix/BUC leaks).
  - For identified weapons/ranged gear, append qualitative `"damage type: <type>"` and `"on hit: <status>"` lines when changed, containing zero literal `+` or `-` characters so badge detection in `main.gd` remains intact.
  - Bind `Explain` vital/stat tooltips directly to live constants (`World.REGEN_TURNS`, `heal_mult`, `Tiles.SANCTUARY_FLOOR`, `Assist.LOW_HP_PCT`, `Combat.BASE_HIT`, `HIT_PER_POINT`, `MIN_HIT`, `MAX_HIT`, soft evasion cap formula, actual `gain_xp` cadence). Append `Known base` line in `Explain.item()` for unidentified equippables.
  - Sync drifted trait/class docs in `docs/CONTENT_SCHEMA.md` (`soul_siphon`, `adaptable`, `steady_aim`) and `DESIGN.md` (Occultist row).
- **Acceptance criteria:** Ranged swaps report exact numeric deltas; qualitative weapon shifts never trigger false `[▲]`/`[▼]` badges; unidentified gear leaks zero hidden affixes/BUC and never mutates `next_entity_id` or `rng`; `Explain` strings match runtime constants; `test_content` passes.
- **Dependencies:** None (`SAVE_VERSION := 13`).
- **Test requirements:** Unit tests covering ranged comparison, qualitative shift (no `+`/`-`), unidentified base preview (no leak, no state mutation), and live `Explain` parity.
- **Expected player-facing result:** Every inventory comparison badge and HUD tooltip tells the truth about what equipping or leveling will actually do.

#### T1.2 — Unused Lifelines in Morgue & Death Screen *(Milestone T1-M1 — IMPLEMENTED)*
- **Design spec:**
  - Add pure `Morgue.unused_lifelines(w: World, db: ContentDB) -> PackedStringArray` returning empty on `WON`.
  - Include: identified healing consumables (`effect == "heal"` or `spell == "reclaim_vigor"`), identified escape scrolls (`phase_step`, `blink_swap`, `sanctuary_ward`, `haste_litany`, `audit_banish`, `quiet_shroud`), unactive affordable defensive Relics (`work_status` in defensive list and `hp > work_cost_hp`), and ready off-cooldown affordable survival active talents.
  - Strictly exclude unidentified consumables (zero-spoiler rule).
  - Add `--- Unused Lifelines ---` section to `Morgue.format()` before `--- Final Moments ---` on deaths.
  - Render an `Unused Lifelines` panel in `Main._show_end()` on death showing up to 4 entries plus overflow count referencing Morgue.
- **Acceptance criteria:** Preserves RNG state; omits section on victory; excludes unidentified consumables, active/unaffordable relics, cooldown/unaffordable talents.
- **Dependencies:** None (`SAVE_VERSION := 13`).
- **Test requirements:** `test_morgue.gd` covering all four lifeline categories, all exclusion rules, victory omission, and RNG preservation.
- **Expected player-facing result:** Players immediately see actionable survival tools left unspent at death, accelerating skill mastery without spoilers.

#### T1.3 — Pre-Revealed Depth-1 Traps & Distance-Weighted Loot Raffle *(Milestone T1-M1 — IMPLEMENTED)*
- **Design spec:**
  - In `DungeonGen._place_ecology()`, set `"revealed": m.depth == 1` for `"kind": "trap"`. Traps on Depth 2–7 and all `secret_door` features stay `revealed: false`.
  - Add `DungeonGen._room_loot_raffle(m, dist)` weighting each room `ri` by `2 + maxi(0, dist[m.idx(_center(m.rooms[ri]))])`.
  - Pick loot rooms via `rng.pick_weighted(loot_rooms)` with a fallback scan across all rooms if full.
- **Acceptance criteria:** D1 traps are visible on arrival; D2–D7 traps and secret doors remain hidden; loot placement stays deterministic, keeps counts in bounds, spawns <15% in `rooms[0]` across 80 D2 seeds, and produces higher mean walking distance than uniform room selection.
- **Dependencies:** None (`SAVE_VERSION := 13`).
- **Test requirements:** Multi-seed tests in `test_dungeon.gd` checking trap reveal depth, loot determinism, spawn room share, and mean distance gain.
- **Expected player-facing result:** First-floor players learn trap reading/disarming fairly by sight, and deeper exploration is consistently rewarded.

#### T1.4 — Early-Floor Safe-Entrance Audit & Tactical Bot Melee/Assassin Talent Parity *(IMPLEMENTED 2026-12-20)*
- **Design spec:** Audit D1–D2 entrance adjacency (no ranged/elite ambush on turn 1 line-of-sight). Teach `tests/auto_player.gd` tactical profile to evaluate and trigger melee/Assassin active talents (`flurry`, `shadow_step`, `arterial_cut`, `coup_de_grace`) under appropriate HP/awareness/cooldown conditions.
- **Acceptance criteria:** D1 entrance tiles have guaranteed buffer or clear sightline read; tactical bot invokes Assassin/melee actives in soak runs without illegal actions; soak report separates baseline vs. improved bot metrics on a fresh dev salt.
- **Dependencies:** None.
- **Test requirements:** Seeded D1 entrance audit test + tactical bot unit checks + paired soak comparison.
- **Expected player-facing result:** Fairer opening turns and more trustworthy automated balance measurements across all 8 callings.

### Tier 2 — System Enhancements

#### T2.1 — Weighted Multi-Goal & `-1.2` Flee Dijkstra AI with Hazard-Immunity Overrides *(IMPLEMENTED 2026-12-20)*
- **Design spec:** Add weighted Dijkstra map builder to `src/sim/pathing.gd` supporting traversal costs (hazards, water, traps, allied congestion) and per-actor immunity overrides (e.g., cinder-born ignores embers). Build inverted flee map (`-1.2 * dist` re-relaxation) so ranged/wounded monsters retreat smartly around corners instead of 1-step greedy kiting.
- **Acceptance criteria:** Deterministic tie-breaking; hazard-vulnerable foes route around lethal tiles when a reasonable detour exists; immune foes cut straight through; `m8_perf_bench.gd` stays within turn budget (<15% AI regression).
- **Dependencies:** None.
- **Test requirements:** Pathing unit tests (hazard avoidance, immunity bypass, multi-goal, flee cornering) + perf benchmark.
- **Expected player-facing result:** Smarter, more believable squad behavior that rewards flanking, trap placement, and terrain control.

#### T2.2 — Run-Level Affix ("Rune") Property Memory & Inferior-Dupe Tagging *(IMPLEMENTED 2026-12-20, `SAVE_VERSION := 14`)*
- **Design spec:** Track identified affix ids seen this run in `World` (derived or optional field in save with default `[]`). Surface subtle `[dup]`/`[low]` cues in Pack view when carrying a strictly worse identified duplicate of an equipped slot item (same slot, no unique qualitative advantage).
- **Acceptance criteria:** Zero leaks for unidentified items; preserves qualitative upgrades (e.g., elemental weapons or on-hit statuses are never tagged strictly worse); backwards-compatible save migration if persisted.
- **Dependencies:** T1.1.
- **Test requirements:** Unit tests for strict dominance checks, qualitative exemptions, and save compatibility.
- **Expected player-facing result:** Less inventory clutter and faster gearing decisions mid-run.

#### T2.3 — Separated Pressure-Plate Triggers & Delayed Emitters *(IMPLEMENTED 2026-12-20)*
- **Design spec:** Extend `Ecology` features with `"plate"` (trigger linked by `link_id` to a nearby emitter/gate) and `"emitter"` (fires telegraph turn `t`, erupts `t+1` with fire/cold/void/radiant pulse affecting both actors and hazards).
- **Acceptance criteria:** Always telegraphed ≥1 turn before firing; players can lure monsters onto plates or trigger combos safely; `Assist` auto-explore treats armed emitters as hazards.
- **Dependencies:** `Ecology`, `DungeonGen`.
- **Test requirements:** Deterministic trigger→telegraph→erupt tests, monster-on-plate interaction, auto-explore stop check.
- **Expected player-facing result:** Memorable systemic room puzzles and emergent environmental kills.

#### T2.4 — Terrain-Adaptive Chokepoint Room Machines with Anti-Cheese Internal Levers *(IMPLEMENTED 2026-12-20: terrain-adaptive `ambush_choke` + `portcullis_chamber` / `override_lever`)*
- **Design spec:** Add room archetypes using terrain-adaptive portcullis/grate doors and internal reset/override levers so players cannot trivially kite infinitely across thresholds without committing or solving the room.
- **Acceptance criteria:** Guaranteed solvable & reachable (no softlocks; flood-fill passes); internal lever always accessible from inside the sealed pocket; compatible with `RoomArchetypes` and `test_reachability.gd`.
- **Dependencies:** T2.3, `RoomArchetypes`.
- **Test requirements:** 100+ seed reachability & anti-softlock suite.
- **Expected player-facing result:** Higher tactical variety across Spheres with distinct set-piece chambers.

#### T2.5 — Voluntary Conduct Tracking & Deep-Sphere Mastery Seals *(IMPLEMENTED 2026-12-20: T1.5 ledger + `Morgue.conduct_seals()` + persistent `Codex.seals` & Codex `Seals` tab)*
- **Design spec:** Pure observer tracking run conducts (e.g., *Unlit* — no False Light, *Bare Face* — no active Mask, *Unbroken* — no Transmutation, *Silent Step* — zero alarms/traps sprung). Record earned mastery seals in `Morgue` and `Codex` (zero gameplay power).
- **Acceptance criteria:** Preserves RNG; zero power grants; survives save/load; displayed cleanly on victory Morgue and Codex.
- **Dependencies:** `Morgue`, `Codex` (optional `SAVE_VERSION` bump if persisted cleanly with defaults).
- **Test requirements:** Conduct violation/retention tests, save/load round-trip, Morgue formatting check.
- **Expected player-facing result:** Rich replay motivation for veteran players seeking self-imposed mastery runs.

### Tier 3 — Major Systems

#### T3.1 — Deterministic Command-Log Recorder & Omniscience Replay Viewer *(IMPLEMENTED 2026-12-20: `Replay`, `tools/replay_verify.gd`, live `World.replay_recorder`, & post-run omniscience UI viewer)*
- **Design spec:** Record compact `{turn, action, args}` command stream per run (bounded ring or append log in `user://replays/`). Add headless replay verifier and optional post-death omniscience viewer showing monster awareness/FOV during key turns.
- **Acceptance criteria:** Replaying a recorded run from `run_seed` + command log reproduces bit-identical final `World` hash, turn count, and HP; zero impact on live simulation RNG.
- **Dependencies:** Pure `World` API.
- **Test requirements:** Full-run record→replay hash identity test across 5 seeds.
- **Expected player-facing result:** Shareable post-mortem replays and exact bug-reproduction transcripts.

#### T3.2 — Conduct-Driven Patron Covenants & Opt-In Curse-Lock Bargains *(IMPLEMENTED & UI-WIRED 2026-12-20, `SAVE_VERSION := 15`)*
- **Design spec:** Connect `Cosmology` entities to active covenants granting distinct passive boons and ongoing conduct taboos, plus opt-in curse-lock bargains (power in exchange for locking an equipment slot or advancing Subjugation). Requires `SAVE_VERSION := 15` with migration defaulting covenants to empty.
- **Acceptance criteria:** Complete `v13 -> v14` migration + `SaveCheck` rules; breaking a taboo triggers readable warning & fair penalty (never unannounced instakill).
- **Dependencies:** `Cosmology`, `SAVE_VERSION := 15`.
- **Test requirements:** Migration test, covenant grant/violation tests, balance soak on dedicated dev salt.
- **Expected player-facing result:** Dramatic build-defining bargains that intertwine cosmology and tactics.

#### T3.3 — Coarse-Tick Autonomous Rival Delvers Leaving Footprints *(IMPLEMENTED 2026-12-20, `SAVE_VERSION := 15`)*
- **Design spec:** Simulate 1–2 offscreen rival exiles moving between Atlas floors on coarse turn intervals (e.g., every 25 turns), leaving readable traces (looted shrines, slain marks, dropped notes) and occasional encounters.
- **Acceptance criteria:** Bounded CPU cost; deterministic from `Rng.derive(run_seed, "rivals")`; never steals mandatory quest/key items or softlocks the Unwritten Door.
- **Dependencies:** T2.1, Atlas graph.
- **Test requirements:** Determinism, non-softlock invariants, perf benchmark.
- **Expected player-facing result:** The labyrinth feels inhabited and urgent even outside direct combat.

#### T3.4 — Declarative `user://mods/` Pack Loader & Headless Validator CLI *(IMPLEMENTED & UI-WIRED 2026-12-20)*
- **Design spec:** Surface existing `ContentDB.load_pack()` for safe, data-only JSON packs placed in `user://mods/`, plus a headless validator tool (`tools/validate_mod.gd`) reporting schema errors, broken refs, and fingerprint deltas.
- **Acceptance criteria:** Disabled or bad packs fail gracefully without corrupting core content or saves; mod fingerprint clearly flags modded runs in Morgue/Codex.
- **Dependencies:** `ContentDB`, `ContentSchema`.
- **Test requirements:** Valid pack load, malformed pack rejection, fingerprint isolation tests.
- **Expected player-facing result:** Sustainable community extensibility with zero code execution risk.

### Tier 4 — Experimental Features (Prototype Separately)

#### T4.1 — Depth-Capped Fallen Exile Echo Encounters *(IMPLEMENTED & UI-WIRED 2026-12-20)*
- **Design spec:** Prototype spawning a depth-capped echo (ghost/memory) of a previous dead run from local `user://morgues/` (strictly cosmetic/optional, opt-in toggle, stat-capped to floor budget).
- **Acceptance criteria:** Never unbalances early floors; toggleable off; graceful when no Morgue exists.
- **Dependencies:** `Morgue`, `Codex`.
- **Test requirements:** Stat-cap clamp test, missing-morgue fallback, opt-out toggle.
- **Expected player-facing result:** Poignant personal history woven back into subsequent descents.

#### T4.2 — Causal Mythic Artifact Biography Rewriting *(IMPLEMENTED 2026-12-20, `SAVE_VERSION := 14`)*
- **Design spec:** Track key causal events on artifact/legendary items (bosses slain, Spheres crossed, curses broken) and dynamically append concise provenance lines to the item's inspection card.
- **Acceptance criteria:** Bounded history array (max 5 lines); deterministic; zero gameplay power creep.
- **Dependencies:** `Cosmology`, `Item`.
- **Test requirements:** Event recording, cap trimming, save round-trip.
- **Expected player-facing result:** Every relic carries a unique, earned story from the run.

#### T4.3 — Diegetic Oath-Burning Desperation Escape & Auditor-Hunter *(IMPLEMENTED & UI-WIRED 2026-12-20, `SAVE_VERSION := 15`)*
- **Design spec:** Prototype a once-per-run desperation action when pinned at low HP: burn an active Oath/Contract or max-HP scar to phase safely away, summoning a persistent patrolling Auditor-Hunter across subsequent floors.
- **Acceptance criteria:** Explicit confirmation modal; fair hunter telegraphs and escape routes; never trivializes regular combat.
- **Dependencies:** T2.1, `Cosmology`.
- **Test requirements:** Resource/scar application, hunter spawning/persistence, escape validity.
- **Expected player-facing result:** Unforgettable high-drama survival stories at genuine long-term cost.

#### T4.4 — Post-Death 15-Turn "Witness the Labyrinth" Autonomous Epilogue *(IMPLEMENTED 2026-12-20, `SAVE_VERSION := 14`)*
- **Design spec:** After death, optionally step the floor AI for 15 turns with full visibility so the player watches survivors fight, hazards burn out, or the boss return to patrol. Pure read-only copy/state after Morgue & save deletion are finalized.
- **Acceptance criteria:** Never alters final Morgue, Codex, turn count, or seed; skippable in 1 keypress; zero impact on permadeath deletion.
- **Dependencies:** T2.1.
- **Test requirements:** Post-death immutability check on Morgue/Codex/save state.
- **Expected player-facing result:** Haunting closure turning deaths into living world moments.
