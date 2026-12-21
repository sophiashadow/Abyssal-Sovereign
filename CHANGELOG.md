# Changelog

All notable changes to **Abyssal Sovereign** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Current save schema: `World.SAVE_VERSION := 15` (automatic migration `v1 → v15`).

## [1.0.0-rc.7] - 2026-12-20

### Final Research Follow-Ups — T2.4 Portcullis, T2.5 Codex Seals & T3.1 Replay Viewer (2026-12-20)
- **T2.4 — Portcullis & override lever room machine (`src/gen/room_archetypes.gd`, `src/sim/ecology.gd`, `src/sim/world.gd`, `src/ui/main.gd`):** Added 11th composable room archetype `"portcullis_chamber"` placing two linked `"portcullis"` gates (starting open as `IRON_GRATE` for 100% map connectivity) and an interior repeatable `"override_lever"` (`link_id`-coupled). Pulling the lever toggles empty linked gates between `IRON_GRATE` (`:`) and `WALL` (`|`), refuses to crush occupying actors, and updates FOV.
- **T2.5 — Persistent Codex conduct mastery seals & Seals tab (`src/sim/codex.gd`, `src/ui/main.gd`):** Added zero-power `Codex.SEAL_DEFS` (`untouched`, `unmended`, `steel_only`) and `Codex.seals` (`earned`, `best_depth`, plus run-entry `"seals"`), awarded strictly on Victory with intact conducts (`CODEX_VERSION := 1` backward-compatible: missing `"seals"` loads empty). Added `"Seals"` tab and overview summary in `_show_codex()`.
- **T3.1 — Live `Replay` recorder & post-death omniscience Replay viewer (`src/sim/replay.gd`, `src/sim/world.gd`, `src/ui/main.gd`):** Added transient `World.replay_recorder` (`SAVE_VERSION := 15` and RNG untouched) capturing all live `player_*` actions with `_rec_lock` deduplication. Expanded `Replay.dispatch()` (`pickup_all`, `drop_many`, `take_covenant`, `take_curse_bargain`, `burn_oath`) and added `Replay.replay_to_step()` with omniscience visibility. Wired `"Watch Replay (N steps)"` into `_show_end()` with ASCII floor map, `|<`/`-10`/`-1`/`Play`/`Pause`/`+1`/`+10`/`>|` controls, timer cleanup on close, and SHA-256 verification badge.
- **Verification:** Added 3 tests across `tests/test_dungeon_variety.gd`, `tests/test_codex.gd`, and `tests/test_replay.gd`. Full `./tools/verify.sh` passed: **`298/298` headless tests (`6,971` checks, `318.2s`, 0 engine errors)**; `ui_smoke.gd` `39/39` × 3 viewports; `ui_rc2_adversarial.gd` `40/40` × 2 viewports.

### PR #4 Reconciliation & Repo Sync (2026-12-20)
- **PR #4 (`fe7a64f`) merge & equip-time reveal fix (`7519e89`, `80031ec`):** Merged `origin/main` (retaining the verified `5477d39` tree and `v14 → v15` save schema for `covenants_state`/`rivals_state`/`desperation`, rebuilding `affix_memory` on load) and ported PR #4's equip-time `identify_item()` calls in `World.player_use_at()` so equipping an unidentified item (or attempting to swap a cursed one) updates `World.affix_memory`.
- **Docs & test sync:** Updated `docs/KNOWN_ISSUES.md`, `docs/RESEARCH_ROADMAP.md`, `docs/INSTALL.md`, `README.md`, and `docs/HANDOFF.md` to `SAVE_VERSION := 15` and current verified milestone state; added equip-time `affix_memory` assertion in `tests/test_tier2_systems.gd`.

### UI Wiring & Bulk QoL Pass (2026-12-20)
- **Multi-drop & bulk pickup (`src/sim/world.gd`, `src/ui/main.gd`):**
  - Added `World.player_drop_many(indices)` (deduped, descending removal, 1 turn total) and `World.player_pickup_all(skip_dropped)` (collects until pack limit, 1 turn total).
  - Upgraded Drop mode into **Multi-Drop** with persistent `[✓]`/`[ ]` selection, `"Drop Selected (N)"` (single confirm if any precious item selected, respecting `confirm_destructive`), one-click `"Drop [low] (M)"`, `"All"`/`"None"` toggles, and a `"Multi-Drop"` / `"Done Dropping"` switch inside Pack.
  - Added `"Take All Underfoot (N)"` button at the top of Pack when `>= 2` items lie on your tile, plus a `"×"` clear button beside the Pack search bar.
- **UI wiring for Tier 3–4 systems (`src/ui/main.gd`, `src/ui/game_settings.gd`, `src/ui/explain.gd`):**
  - Added `_show_covenants()` overlay (linked from Pause and Build) to swear patron covenants (`quiet_witness`, `iron_debt`, `ash_penitent`) or seal a Curse-Lock Bargain (`oath_lock`) onto an equipped slot with confirmation; Build lists active and broken covenants.
  - Added emergency `"Burn Oath (Emergency Escape)"` button in Pause when `hp <= 35%` and unused (confirmed modal explaining the Contract break / `-2` Max HP scar and `Auditor-Hunter`).
  - Added opt-in `load_mods` (`user://mods/` safe startup loading) and `echoes_enabled` (local `user://morgues/` Fallen Exile echoes) toggles in `GameSettings` & Settings, both defaulting off.
- **Tooltip & Help accuracy fixes (`src/ui/explain.gd`, `src/ui/main.gd`):**
  - Added `[low] Inferior duplicate` to `Explain.badge_legend()` and descriptions for `load_mods` / `echoes_enabled`.
  - Fixed stale `_show_help()` hit-chance formula (`5%–95%` → live `Combat.MIN_HIT` `15%`–`95%` plus soft evasion cap above `8`).
- **Verification:** Added `tests/test_qol_bulk.gd` (`3/3`, `23` checks). Full `./tools/verify.sh` passed: **`295/295` headless tests (`6,873` checks, `278.1s`, 0 engine errors)**; `ui_smoke.gd` `39/39` × 3 viewports; `ui_rc2_adversarial.gd` `40/40` × 2 viewports.

### Tier 3 & Tier 4 Close-Out — T3.2, T3.3, T4.1, T4.3 (`SAVE_VERSION := 15`, 2026-12-20)
- **T3.2 — Conduct-driven patron covenants & curse-lock bargains (`src/sim/covenants.gd`, `src/sim/actor.gd`, `src/sim/world.gd`, `src/persistence/save_check.gd`):** Added `Covenants` (`quiet_witness`, `iron_debt`, `ash_penitent`, `oath_lock`), `World.player_take_covenant()`, `World.player_take_curse_bargain(slot)`, and `_check_covenant_taboos()` (removes broken covenant, adds `+1` Subjugation, never instakills). Wired boons cleanly through `Actor._mod_sum()` / `Actor.resist()` (`flags["covenants"]`).
- **T3.3 — Coarse-tick autonomous rival delvers (`src/sim/rivals.gd`, `src/sim/ecology.gd`, `src/sim/world.gd`):** Added `Rivals` simulating two offscreen exiles (*Brother Malen*, *Vespera of the Salt*) every `25` turns using a dedicated saved RNG stream (`Rng.derive(run_seed, "rivals")`), never entering `sealed_stair` or stealing quest items, and leaving inspectable `"rival_trace"` footprints on floors.
- **T4.1 — Depth-capped Fallen Exile echoes (`src/sim/echoes.gd`, `src/sim/world.gd`):** Added pure Morgue parser `Echoes.parse_morgue_text()`, floor-budget-capped `Echoes.build_echo_actor()`, and opt-in `World.spawn_echo_from_morgue(text)` (matching Sphere only; graceful no-op when empty).
- **T4.3 — Oath-burning desperation escape & Auditor-Hunter (`src/sim/world.gd`):** Added once-per-run `World.player_burn_oath()` at `<= 35%` HP: breaks active Contract (or applies `-2` max-HP scar), blinks to farthest safe tile, grants `veiled`, and summons a persistent patrolling `auditor_hunter` across floors until defeated.
- **Save schema (`World.SAVE_VERSION := 15`):** Added `v14 → v15` migration backfilling `covenants_state`, `rivals_state`, and `desperation`, plus `SaveCheck` validation and `tests/test_save.gd::test_v14_save_migrates_to_v15`.
- **Verification:** Added `tests/test_tier3_4_systems.gd` (`4/4`, `39` checks). Full `./tools/verify.sh` passed: **`292/292` headless tests (`6,850` checks, `287.0s`, 0 engine errors; `test_soak` `119.0s` vs `167.6s` pre-optimization = `-29.0%`)**; `ui_smoke.gd` `39/39` × 3 viewports; `ui_rc2_adversarial.gd` `40/40` × 2 viewports.

### Tier 4 — T4.4 "Witness the Labyrinth" Post-Death Epilogue (2026-12-20)
- **T4.4 (`src/sim/world.gd`, `src/ui/main.gd`, `tests/test_epilogue.gd`):** Added `World.witness_epilogue(max_turns := 15)` which clones the dead `World` via `World.from_dict(db, to_dict(), errs)`, marks full visibility (`m.visible.fill(1)`), and silently resolves ticking traps/emitters, monster statuses, and settling patrol steps for up to 15 turns without ever mutating the original dead `World`, its `Rng`, `Morgue`, or `Codex`. Surfaced as an `"Aftermath (15 turns later)"` panel in `Main._show_end()` on death (`World.SAVE_VERSION := 14` unchanged).

### Tier 4 — T4.2 Causal Mythic Artifact Biography (2026-12-20)
- **T4.2 (`src/sim/item.gd`, `src/sim/world.gd`, `src/ui/explain.gd`, `src/ui/main.gd`, `tests/test_artifact_bio.gd`):** Added bounded provenance history (`Item.MAX_BIO := 5`, `Item.record_bio()`, optional `"bio"` save key omitted when empty for zero churn on `World.SAVE_VERSION := 14`). Notable equipped items (`rare`, `artifact`, `relic`) record causal deeds on boss/guardian kills, curse unbinding, and new Sphere crossings (zero RNG, zero power). Surfaced in `_show_item()` and `Explain.item()` only when identified.

### Tier 3 — T3.4 Declarative Mod Pack Loader & Validator CLI (2026-12-20)
- **T3.4 (`src/content/content_db.gd`, `src/sim/morgue.gd`, `tools/validate_mod.gd`, `tests/test_mods.gd`):** Added `ContentDB.USER_MODS_DIR` (`user://mods`), `discover_packs()` (sorted, skips `.` / `_` disabled dirs), `load_default_safe()` (rejects invalid packs into `rejected_mods` with warnings without corrupting core content or other valid packs), `is_modded()`, and `mod_fingerprint()`. Flagged modded runs in `Morgue.format()` (`Mods: <names> (<fp>)`). Added standalone headless validator CLI `tools/validate_mod.gd`. Zero changes to `World` RNG or `World.SAVE_VERSION := 14`.

### Tier 3 — T3.1 Deterministic Replay & T2.1 Dijkstra Optimization (2026-12-20)
- **T3.1 — Deterministic command-log recorder & CLI verifier (`src/sim/replay.gd`, `tools/replay_verify.gd`, `tests/test_replay.gd`):** Pure `Replay` module records compact `{t, a, args}` commands against `World`'s public `player_*` API and verifies bit-identical reproduction via sorted-JSON SHA-256 (`Replay.world_hash()`). Zero impact on `World` RNG or `World.SAVE_VERSION := 14`.
- **T2.1 AI performance optimization (`src/sim/pathing.gd`, `src/sim/world.gd`):** Added `Pathing.local_weighted_distance_map()` (`(2*R+1)^2` allocation instead of full-floor array for flee searches), reused bucket arrays via `clear()` (zero per-level allocations), reused cached `player_distance_map()` inside `_ai_flee_step()`, and replaced per-edge `m.actor_at(p)` linear scans with an `O(1)` occupancy dictionary in `_ai_flee_step()` and `_ai_hazard_avoiding_step()`. Bit-identical `test_soak` outcomes (`8 won, 39 died, 1 timed out, mean final depth 4.19`); `test_soak` runtime dropped **`167.6s → 133.2s` (−20.5% wall-clock)**.

### Tier 2 — T2.2 to T2.5 repair & mastery seals (2026-12-20)
- **Replaced non-compiling commits (`de41172`, `c5e2c70`, `8542215`):** Those three commits contained GDScript syntax errors (JS ternaries, Python `for k, v`, `:=` inside literals/assignments, missing `Ecology.`, invalid `match`/`elif`, calling `_emit_event` from static `RoomArchetypes`, duplicate `apply_status`), a stray file `0`, and inaccurate test/`SAVE_VERSION` notes. All three were fixed forward cleanly while keeping `World.SAVE_VERSION := 14`.
- **T2.2 — Run-level affix memory & inferior-duplicate tagging (`src/sim/world.gd`, `src/sim/assist.gd`, `src/ui/main.gd`):** Added `World.affix_memory` (`record_affix_memory`, `knows_affix`, rebuilt automatically on load in `from_dict` for zero save-schema churn). Added pure-observer `Assist.is_inferior_duplicate()` (strict numeric downgrade against equipped identified gear; preserves unidentified items and qualitative upgrades like damage type, on-hit status, set, artifact, or blessed). Tagged in Pack with `[low]` and in item inspect as `"Inferior ..."`.
- **T2.3 — Pressure-plate traps & delayed emitters (`src/sim/world.gd`, `src/sim/ecology.gd`, `src/sim/assist.gd`):** Added `_tick_delayed_traps()` called from `_begin_player_turn()`. Traps with `delayed_turns > 0` arm without immediate damage and link by `link_id` to `"emitter"` features (optional `radius`). When the countdown reaches zero, blasts hit only actors actually occupying the target tile(s) — never the player if they stepped away. `Assist.avoid_set()` avoids ticking traps and emitters. Added `"emitter"` glyph/color/label/description in `Ecology`.
- **T2.4 — Terrain-adaptive `ambush_choke` (`src/gen/room_archetypes.gd`):** Passed `floor_def` into `_stamp_room()` (default `{}`). `ambush_choke` now adapts to `terrain` (`water` -> shallow water + center grate; `sanctuary` -> sanctuary floor; `iron_grate` -> iron grates; `standard` -> original wall pillars) without emitting events from pure generation.
- **T2.5 — Voluntary conduct mastery seals (`src/sim/morgue.gd`, `src/ui/main.gd`):** Added pure-observer `Morgue.conduct_seals(w)` surfacing `Seal: Untouched` / `Unmended` / `Steel Only` on victory (`Held:` on death) in both `Morgue.format()` (`--- Conducts & Seals ---`) and `Main._show_end()`.
- **Verification:** Added `tests/test_tier2_systems.gd` (4 tests, 35 checks). Full `./tools/verify.sh` passed: **`280/280` headless tests (`6,738` checks, `376.0s`, 0 engine errors)**; `ui_smoke.gd` `39/39` × 3 viewports; `ui_rc2_adversarial.gd` `40/40` × 2 viewports.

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
