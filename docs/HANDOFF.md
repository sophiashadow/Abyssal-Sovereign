# Handoff: ABYSSAL SOVEREIGN

For the next agent: Antigravity, Gemini, Codex, Claude or any other. Read `AGENTS.md` first; its rules win over this file. Update this file at every stop.

## State as of 2026-11-27 (`v1.0.0-rc.2` complete locally on `main`; `v1.0.0-rc.1` published on GitHub)

- **Branch:** `main` (default branch on `origin`, github.com/sophiashadow/Abyssal-Sovereign), preserving full commit history from `ccr-c6f8b898-fu2jtp` and `fac51e8`.
- **Milestones:** M0–M5 (`fac51e8`, Depth Pass complete), **M6 Breadth Pass (M6.1–M6.10 COMPLETE, save v11):**
  - **M6.1** Atlas of Terra Tenebrae (`28` floors across 7 Spheres, regional terrain & portals, save v9).
  - **M6.2** The Inhabitants (`76` monster archetypes, `15` named bosses/guardians, 10 tactical AI behaviors, 8 elite mutations, squad grouping).
  - **M6.3** Origins & Callings (`8` origins, `8` callings, `104` talents across 24 trees, 10 traits, Android-readable creation UI).
  - **M6.4** The Armory and Treasury (`165` base items, `46` affixes, `12` sets with `subjugation_cap_bonus`, `26` unique artifacts, `16` Work-vs-Transmute relics, distributed loot pools).
  - **M6.5** People, Institutions & Allegiances (`18` recurring NPCs across `8` two-minded institutions, standing `-2..+3`, no good/evil scalar, save v10).
  - **M6.6** Threads Beneath the Record (`24` multi-stage threads, seeded 8-thread per-run pool, goal/sacrifice/refusal/abandonment resolution paths, delayed aftermath scheduler, Thread Journal `j`, save v11).
  - **M6.7** Dungeon Variety & Emergent Encounters (`10` composable `RoomArchetypes` preserving 100% connectivity + `rune_puzzle`, `abandoned_rite`, `sanctuary_hearth`, `echo_cache`).
  - **M6.8** Discovery, Codex & Run History (`user://codex.json`, knowledge-only, zero power, zero spoilers, Codex overlay `k`, enriched end-of-run summaries).
  - **M6.9** Portable Worldbuilding Manifest (`content/lore/world_manifest.json` `schema_version: 1` + `docs/WORLD_MANIFEST.md` + validator).
  - **M6.10** Integration, Reachability (`tests/test_reachability.gd`), Final Held-Out Validation Soak, Platform Exports (`tools/export.sh all`), & M7 Handoff.
- **M7 Refinement Pass (M7.1–M7.10 COMPLETE, save v12):** merged in PR #1; details and evidence in the M7 section below and `docs/M7_REPORT.md`. The "Last verified" block that follows is the M6.10 record.
- **Last verified (local, Linux, M6.10):**
  - `tools/verify.sh` (M6.10):
    - `tools/test.sh`: `131` tests, `131` passed, `0` failed, `3883` checks, `142.7s` (`0` engine errors).
    - `tools/ui_smoke.gd` at `1280×720` and `2340×1080`: `21` steps, `0` failures each.
  - Fresh held-out final validation soak (`godot --headless --path . --script res://tools/soak.gd -- --seeds=3 --salt=m6_final_validation`, `192` runs across all `64` pairs, `497.6s`):
    - Overall: `144 / 192` wins (`75%`), mean `870` turns.
    - Origins (`24` each): `ashborn 22/24`, `human 19/24`, `ironbound_ward 19/24`, `cambion 18/24`, `penitent 18/24`, `revenant 17/24`, `unrecorded 16/24`, `veilkin 15/24`.
    - Callings (`24` each): `false_light_alchemist 22/24`, `occultist 21/24`, `preliator_warden 21/24`, `assassin 19/24`, `fallen_knight 18/24`, `tithe_marksman 17/24`, `ophite_binder 16/24`, `rite_weaver 10/24`.
    - Telemetry: `avg_talents=7.16`, `avg_npcs=0.22`, `avg_threads_seen=0.64`, `avg_threads_settled=0.00`, `branch_visits=0` (`AutoPlayer` follows spine exits directly).
  - Platform exports (`tools/export.sh all`):
    - Linux release: `build/linux/abyssal-sovereign.x86_64` (`71M`, `--audio-driver Dummy --quit-after 30` exited `0` cleanly, `0` script/content errors).
    - Android debug APK: `build/android/abyssal-sovereign-debug.apk` (`56M`, `177` files, `apksigner verify` SHA-256 `777545a61a5baa73f685da7d04c543ab18bbb2a4bb7d6dc266a20546787a00e5`).
    - Windows export: `build/windows/abyssal-sovereign.exe` (`105M`); Web export: `build/web/index.html` (`5.5K`).
- **NOT_RUN:** Windows runtime execution, Web browser `user://` IndexedDB persistence check, physical Android device install/playtest (no `adb` device connected), release-signed Android APK (no owner keystore outside repo), and M5.2–M6.10 human playtesting. There is no CI.

## M7 Refinement Pass: complete and merged (PR #1, merge commit `361a40f`, 2026-11-27)

Spec: `docs/M7_SPEC.md`. Owner authorized a push after each task (2026-11-26); no merge, release or publish.

- **M7.1 Instrumented Abyss: implemented and tested locally.** `src/sim/telemetry.gd` (local observer), `tests/policy_player.gd` (8 policies), `tools/m7_soak.gd`, `tools/m7_report.gd`, `tools/m7_run.sh`, `balance/validation_ledger.txt`. `tools/test.sh`: 137 tests, 137 passed, 3917 checks. No validation salt spent; dev salt `m7dev`.
- **Datasets (bot play, dev seeds, not human play):** `balance/b1_summary.md` (1248 runs, all policies), `balance/b2_summary.md` (384 runs; specialist, explorer and narrative re-run after bot fixes and mask discipline), `balance/mk1_summary.md` (occultist mask-discipline probe). Reproduce: `tools/m7_run.sh TAG --seeds=N [--policies=...]`. Raw JSONL is gitignored.
- **Findings so far:**
  - Rite Cantor and Occultist weakness under generic bots was a bot-competence gap (specialist rite_weaver wins 16/16 in b2; occultist with mask discipline rose from 50% to 79% in mk1, n=24).
  - d2 mortality is largely dive pace (specialist enters d2 at level 1.6).
  - Veil-Touched and Unrecorded trail by 15 to 20 points under generic play; radiant is 20.7% of damage taken and void 7.4%, so Veil-Touched's void +35 is near-worthless while its radiant -25 bites.
  - Ophite Binder is weakest in explorer (31%).
  - 14 active talents were never used by any policy in b2 (backstep, chain_reversal, cleanse_vapor, fade_to_ash, philosophers_loan, quiet_absolution, rite_blink, slip_the_margin, transmute_pain, unbroken_wall, unwork_chains, unyielding_march, vault_step, volatile_salve).
  - `the_taken_name` contract: 21 broken vs 2 fulfilled in narrative and explorer runs; to be read in M7.6.
  - Threads silently auto-abandon after 350 turns at depth 5 or deeper.
- **M7.2 to M7.6 (audited, bot play on dev seeds; every row with evidence is in `balance/CHANGES.md`):**
  - One stat change: Veil-Touched base HP 3 to 5 and radiant resist -25 to -10; Unrecorded base HP 3 to 4. Same-seed A/B (o0 to o1): Veil-Touched 56% to 61%, Unrecorded 66% to 68%, controls identical. Veil-Touched is still the weakest origin; whether a residual gap is intended is a human-playtest question.
  - No change, with reasons: the 14 unused talents (all work, `tests/test_m7_talents.gd`); d2 Vault Enumerator (deaths follow arrival level: 16% at level 1, 8% at level 2, 0 of 563 at level 3 or more); Binder and Cantor (kit-dependent: 50% and 36% generic, 81% and 100% with a specialist); DoT and bursts (no unavoidable burst in 3,036 runs); healing and relic economy (`tests/test_m7_relics.gd`); Sphere pacing (even, narrative backtracking is a navigation problem).
  - Bot fix: bots crossed every Sphere Gate By Name, which the contract The Taken Name forbids. They now use the Serpent's Key under that contract (c1: broken 12 to 0, fulfilled 2 to 11).
  - Not instrumented, left to human playtest: per-Sphere mechanical identity; ending preference.
  - `tools/test.sh` after this batch: 146 tests, 146 passed, 4023 checks, 107.9s (commit `c4cb219`, pushed).
- **M7.7 Player agency and QoL: implemented, tested locally (commit `ca418cd`, pushed).** `src/sim/assist.gd` (Node-free): safe auto-explore, interruptible rest, travel between visited floors, quest/Atlas navigation, advisory descent warnings, equipment compare, inventory sort/filter/search, log filters, enemy inspection. Automation stops for hostiles, dangerous statuses, low or falling HP, hazards and revealed traps; it never uses features, signs contracts or crosses a new Sphere Gate. UI: Auto button (key O), configurable shortcuts, log filter, compare tooltips, confirmations for Transmute, dropping relics/rare gear and abandoning a thread, Atlas and Threads travel buttons, status details, options in Settings. The old Threads (J) and Codex (K) keys were shadowed by movement keys and never worked; defaults are now T and Z. `tools/test.sh`: 173 tests, 173 passed, 4187 checks (new: `test_m7_assist` 24, `test_m7_settings` 3). UI smoke: 39 steps, 0 failures. Limits: auto-explore cannot see hidden traps; the recommended-level hint is evidence-based for depth 2 only; touch layout and pacing feel need a human on a device.
- **M7.8 Profiles and onboarding (commits `d5c13cf`, `ba2438c`).** Four descent profiles in `content/core/difficulty.json` (names provisional), `src/sim/difficulty.gd`, optional hints in `src/sim/hints.gd`, `SAVE_VERSION` 12 (v11 loads as Exile; unknown ids refused), profile shown on the create screen, pause overlay and run history. Same-seed bot A/B: Initiate 81%, Exile 75%, Adversary 70%, Sovereign 67%; adjacent profiles are within noise.
- **M7.9 `docs/PLAYTEST.md` (`d9f4288`).** Coverage matrix, observation prompts, severity scale, local report template. No human playtest has run.
- **M7.10 Final gate (2026-11-27).**
  - Local, at code commit `d5c13cf` (later commits touch only docs, balance and the ledger): `tools/test.sh` 190 tests, 190 passed, 4323 checks, 110.6 s; UI smoke 39 steps, 0 failures.
  - Validation soak, fresh salt `m7_final_validation` (spent), Exile, 512 runs, four bot policies: 369 won (72.1%), 52 died, 91 hit the action cap. Not comparable with M6.10's 75%.
  - Exports (Godot 4.7.2 templates, SHA-512 checked): Linux built and launched under xvfb (exit 0, gameplay not driven); Windows built, runtime NOT_RUN; Web built, persistence NOT_RUN; Android debug APK built, `apksigner verify` passes, device install NOT_RUN.
  - Report: `docs/M7_REPORT.md` (datasets, reproduction commands, known defects, playtest requirements, structured M8 recommendations).
- **Merged:** PR #1 into `main` on owner instruction (2026-11-27). Nothing released or published. M8 not started.
- **NOT_RUN:** human playtest, Windows runtime, Web persistence, physical Android install, release-signed APK, CI (none exists).

## Known-Defect & Observation Register (M6.10 items, status after M7)

1. **`rite_weaver` calling win-rate trails peers (`10/24` in `m6_final_validation`; `penitent/rite_weaver` and `revenant/rite_weaver` `0/3`, plus `veilkin/ophite_binder` `0/3`):** Review `rite_weaver` durability/early Resonance economy and active talent usage (`Rite Cantor` lacks early physical mitigation compared to `Bastion Warden` / `Seam Alchemist`).
2. **`d2 The Vault Enumerator` early mortality spike (`11` of `48` total deaths in `m6_final_validation`):** Evaluate Depth 2 spine boss stat/accuracy/telegraph tuning relative to level 2–3 builds.
3. **Bot coverage scope (`branch_visits=0`, `avg_threads_settled=0.00` in `soak.gd`):** `AutoPlayer` paths directly to main-spine `down_pos`/`exit_pos`, so branch floors, alt-routes, and active thread goal chasing are verified by targeted unit tests (`test_atlas`, `test_threads`, `test_reachability`) rather than end-to-end soak traversal.

**Status after M7 (bot play; see `docs/M7_REPORT.md`):** (1) Rite Cantor weakness was mostly a bot-competence gap (specialist wins 16/16 in b2); no stat change. (2) Vault Enumerator deaths follow arrival level; answered with an advisory warning, no nerf; still the largest death cluster on the validation salt (19 of 52 deaths at depth 2). (3) Branch and thread coverage remains test-based; Work-relic bot behaviour is still missing.

## Setup

1. Install Godot **4.7.2** (standard build, not .NET).
2. Make it reachable as `$GODOT`, as `godot` on `PATH`, or as a `./.tools/godot` symlink (gitignored).
3. Run `tools/verify.sh` (or `tools/test.sh`); it must exit 0 before you change anything.
4. Android physical-device install (once USB debugging is enabled and `adb devices` shows your device): `adb install -r build/android/abyssal-sovereign-debug.apk`.

## Where things are

- `ARCHITECTURE.md`: layers, determinism, saves (`SAVE_VERSION := 12`), decisions D1–D8.
- `DESIGN.md`: rules, numbers, balance tables (`m6_final_validation` recorded).
- `ROADMAP.md`: Milestone summary and M7 next work.
- `docs/LORE.md`: every lore element tagged Canon / Canon-derived / Interpretation / Proposed, plus excluded material.
- `docs/WORLD_MANIFEST.md` & `content/lore/world_manifest.json`: portable setting manifest (`schema_version: 1`).
- `docs/CONTENT_SCHEMA.md`: the JSON content format enforced by `tests/test_content.gd`.

## Next assignment: Milestone 8 — The Incarnation Pass (In Progress)

Spec: `docs/M8_SPEC.md`.

- **M8.0 Foundation & Outstanding Refinement (complete, verified locally):**
  - Diagnosed and resolved the M7 unfinished bot runs in `tests/policy_player.gd` (fixed `narrative` stair ping-pong in `_may_descend()`/`_has_pending_thread_travel()`, `explorer` branch exit pathfinding in `_explore_goal()`/`_branch_exit_pos()`, `pinned` non-combat stall in `_walk_to()`, 16-turn FOV-corner oscillation loop-breaker, and mask-switching cooldown; added Relic Work behavior for `explorer`, `narrative`, and `specialist` while leaving `baseline`/`AutoPlayer` unchanged).
  - Post-fix dev check (`m8_diag_post`, 12 runs across `explorer`, `narrative`, `specialist` on `human/veilkin × occultist/assassin`): 0 unfinished runs (`explorer` 4/4 mean 5135 turns, `narrative` 4/4 mean 4002 turns, `specialist` 3/4 mean 514 turns), 82 Relic Work calls recorded.
  - Added pure-observer Sphere mechanical identity (`sphere_turns`, `sphere_damage_taken`, `sphere_actions`, `sphere_statuses`) and relic usage (`relic_work`, `relic_transmute`) telemetry to `src/sim/telemetry.gd`, `src/sim/world.gd`, and `tools/m7_report.gd`.
  - Added `tests/test_m8_telemetry.gd` (3 tests, 14 checks).
- **M8.1 The Visual Codex (complete):**
  - Authored `docs/ART_DIRECTION.md`: Gnostic/occult-medieval visual identity, 8-color foundational palette (`VOID`, `IRON`, `PORPHYRY`, `GOLD`, `FALSE_SUN`, `IVORY`, `LUX`, `SILVER`, `BLOOD`), functional color meanings + mandatory non-color signifiers, Deuteranopia/Protanopia/Tritanopia/High-Contrast modes, 32×32 tile grid & 16×16/64×64 specs, 8px spacing / 48px touch targets, lighting/FOV & 60–180ms animation rules, asset naming/provenance schema, and the Ossuary Warrens vertical-slice treatment.
- **M8.2 The Dual Rendering Architecture (complete, verified locally):**
  - Extended `src/ui/palette.gd` (M8 palette constants, Sphere accents, `color_for_mode` R/G & B/Y colorblind + high-contrast transforms) and `src/ui/game_settings.gd` (`render_mode`, `TILE_SIZES`, `integer_scale`, `camera_zoom`, `decorative_lighting`, `color_mode`, `high_contrast`, `left_handed`).
  - Added `src/ui/asset_registry.gd` (`AssetRegistry`) loading `content/presentation/asset_registry.json` and `asset_provenance.json` with safe `null` fallback.
  - Created `tools/gen_sprites.py` generating the Ossuary Warrens (Moon, Sphere 1) vertical-slice 32x32 tileset and core entity/item sprites (`assets/tiles/sphere_1_moon.png`, `assets/sprites/{avatars,monsters,npcs,items}.png`).
  - Upgraded `src/ui/map_view.gd` to support both `"tiles"` and `"glyph"` modes, `TEXTURE_FILTER_NEAREST`, integer scaling, mouse-wheel/setting camera zoom, FOV falloff, remembered dimming, optional decorative lighting, non-color signifiers (hostile brackets, NPC diamond, elite crown, boss aureole, HP micro-bar, telegraph icon, hazard patterns), and per-cell glyph fallback.
  - Verified `test_m8_renderer` (3/3, 13 checks), `test_m7_settings` (3/3, 80 checks), and `tools/ui_smoke.gd` at `1280x720` (`39` steps, `0` failures).
- **M8.3 The Seven Spheres Incarnate (complete, verified locally):**
  - Expanded `tools/gen_sprites.py` to generate distinct 32x32 environmental tile & feature atlases for all Seven Spheres (`assets/tiles/sphere_1_moon.png` .. `sphere_7_saturn.png`) covering Ossuary Warrens, Tithe Vaults, Gilded Choir, False Solar Court, Iron Scriptorium, Chamber of Decrees, and Sealed Stair, plus regional modulation in `MapView`.
  - Verified all 7 Sphere atlases (`test_m8_renderer` 4/4, 182 checks; `tools/ui_smoke.gd` 39 steps, 0 failures).
- **M8.4 Inhabitants, Relics & the Material World (complete, verified locally):**
  - Expanded `tools/gen_sprites.py` and `AssetRegistry` to generate and map 13 atlases with 100% content coverage: 8 Origins + 8 Callings + 5 Masks (`assets/sprites/avatars.png`), 86 monsters + 15 bespoke bosses (`assets/sprites/monsters.png`), 18 distinct NPCs (`assets/sprites/npcs.png`), 165 items + 16 bespoke relics + 26 unique artifact treatments (`assets/sprites/items.png`), 16x16 icons for 51 statuses / 24 talent trees / 8 elite mutations / Eight Chains / 4 contracts (`assets/sprites/icons.png`), and 64x64 woodcut emblems for Title / 7 Spheres / 8 Institutions / Endings / Named Losses (`assets/portraits/emblems.png`).
  - Created `docs/ASSET_REGISTRY.md` and `tests/test_m8_assets.gd`; all asset rects and provenance metadata (`content/presentation/asset_provenance.json`) validated (`test_m8_assets` 3/3, 65 checks; `test_m8_renderer` 4/4, 182 checks).
- **M8.5 The Sovereign Interface (complete, verified locally):**
  - Refined `src/ui/main.gd` with occult-medieval theme borders & high-contrast support, Title crest emblem, live layered Character Creation avatar preview, progressive-disclosure HP/Resource/Subjugation progress bars + Sphere emblem + quick `Tiles/Glyph` & `Z-/Z+` controls, responsive landscape (`1280x720`, `2340x1080`) and portrait (`720x1280`) layouts with safe-area padding and left/right-handed touch option, item sprites in Inventory & Item Inspection, institution emblems + two-pole bars + NPC sprites in People, Sphere emblems in Atlas, and Ending/Named Loss emblems on End screen.
  - Verified `tools/ui_smoke.gd` (`39` steps, `0` failures at `1280x720`, `2340x1080`, and `720x1280`) and full `./tools/test.sh` (`203` tests, `203` passed, `4623` checks).
- **M8.6 Motion, Impact & Feedback (complete, verified locally):**
  - Added bounded, non-serialized, non-RNG `World.events` ring buffer (`src/sim/world.gd`) emitting movement, melee, ranged, damage, status, telegraph, trap, door, relic, mask, subjugation, death, and victory events.
  - Added `src/ui/vfx_layer.gd` (`VfxLayer`) integrated into `MapView` and `Main` with configurable `anim_speed`, `instant_actions`, `reduced_motion`, `screen_shake`, `particles`, `floating_text`, and `flash_intensity` in `GameSettings`.
  - Added `tests/test_m8_vfx.gd` and verified `test_m8_vfx`, `test_save`, `test_m8_renderer`, and `tools/ui_smoke.gd`.
- **M8.7 The Sound of Terra Tenebrae (complete, verified locally):**
  - Created `tools/gen_audio.py` generating 24 deterministic dark occult SFX (`assets/audio/sfx/*.ogg`) and 7 sample-exact seamless Sphere ambience loops (`assets/audio/ambience/sphere_1_moon.ogg`..`sphere_7_saturn.ogg`) via numpy + ffmpeg (`libvorbis -q:a 1 -ar 22050`), with provenance entries merged into `content/presentation/asset_provenance.json`.
  - Extended `src/ui/game_settings.gd` with `[audio]` controls (`audio_enabled`, `vol_master`, `vol_music`, `vol_ambience`, `vol_combat`, `vol_interface`, `vol_narrative`).
  - Added `src/ui/audio_manager.gd` (`AudioManager`) configuring 6 `AudioServer` buses (`Master`, `Music`, `Ambience`, `Combat`, `Interface`, `Narrative`), isolated cosmetic RNG pitch variation, pooled SFX playback from `World.events` + UI triggers, seamless Sphere ambience transitions, and pause/focus muting, wired into `src/ui/main.gd`.
  - Verified `test_m7_settings`, `test_m8_assets`, and `tools/ui_smoke.gd` (`39` steps, `0` failures).
- **M8.8 The Liturgical Soundtrack (complete, verified locally):**
  - Created `content/presentation/soundtrack_manifest.json` documenting all 16 liturgical contexts (`main_title`, `character_creation`, 7 Sphere themes, `sanctuaries`, `boss_encounters`, 4 Victory endings, `death_named_losses`), all explicitly tagged `status: "placeholder_liturgical_temp"` and `license_status: "project-original-placeholder"` for drop-in VENEFICA LUX stem replacement.
  - Extended `tools/gen_audio.py` to synthesize 16 seamless placeholder liturgical organ/bell stems (`assets/audio/music/*.ogg`) and record provenance in `content/presentation/asset_provenance.json`.
  - Extended `src/ui/audio_manager.gd` with `play_music_context()` + dual-deck crossfading and wired contextual transitions into `src/ui/main.gd`.
  - Added `tests/test_m8_audio.gd` and verified `test_m8_audio`, `test_m8_assets`, and `tools/ui_smoke.gd`.
- **M8.9 Narrative Presentation & Accessibility (complete, verified locally):**
  - Created `content/presentation/narrative_frames.json` (`localization_ready: true`, `loc_key` keys for Opening Descent, all 7 Spheres, Boss Sightings, Gate Threshold, Contract Pact, and Mask Aspect, preserving Canon tagging without promoting `Proposed` lore) and `src/ui/narrative_frames.gd` (`NarrativeFrames`).
  - Added non-blocking, click/tap-dismissible, reduced-motion-safe Opening Descent, Sphere Transition, and Boss Sighting framing banners plus Gate/Mask atmospheric framing and the `Narrative framing: on/off` preference (`GameSettings.narrative_banners`) in `src/ui/main.gd`.
  - Added `tests/test_m8_narrative.gd` and verified `test_m8_narrative`, `test_m7_settings`, and `tools/ui_smoke.gd`.
- **M8.10 Performance, Portability & Internal Beta Gate (complete, verified locally; see `docs/M8_REPORT.md`):**
  - Fixed top-banner wrapping across landscape & portrait viewports (`src/ui/main.gd`), replaced `.is_boss` with `tags.has("boss") or unique` checks (`main.gd`, `audio_manager.gd`), added `is_inside_tree()` playback guards (`AudioManager`), and excluded `docs/*` in `export_presets.cfg` on all 4 presets.
  - Added & ran `tools/m8_perf_bench.gd` (`ContentDB` load `34.10 ms`, presentation `6.87 ms`, 200-turn mean `2.171 ms` / p95 `8.687 ms`, save `66,743` B in `3.70 ms` / load `6.48 ms`, peak static memory `76.71 MB`, `assets/` `816 KB`) and `tools/m8_smoke.gd` (`4` presentation/accessibility combinations, `0` errors, invariant RNG).
  - Captured verified screenshots (`docs/screenshots/m8/{desktop,mobile_landscape,mobile_portrait}/`) at `1280x720`, `2340x1080`, and `720x1280` (`tools/ui_smoke.gd`: `39` steps, `0` failures each).
  - Full test suite (`./tools/test.sh`): `210` tests, `210` passed, `0` failed, `4,918` checks (`214.4s`).
  - Fresh M8 dev soak (`m8_final_check`, 32 runs): `explorer 8/8`, `narrative 8/8`, `specialist 8/8` (`0` unfinished), `baseline 6/8` (`1` death, `1` action-capped), `86/86` monsters killed, `28/28` floors visited, `229` Relic Work + `32` Transmute events, complete 7-Sphere identity telemetry.
  - Cross-platform export (`./tools/export.sh all`): Linux (`72M`, headless launch verified exit `0`), Windows (`106M`, runtime `NOT_RUN`), Web (`40M`, runtime `NOT_RUN`), Android Debug APK (`57M`, `unzip -l` verified atlases/OGGs/JSONs present & `0` `docs/*`, `apksigner verify` v2+v3 valid; physical Android runtime `NOT_RUN` — `adb devices` empty).
- **Next assignment:** Milestone 9 — The Ascension Pass (`docs/M9_SPEC.md`, `v1.0.0-rc.1` target):
  - **M9.0 Production Audit (complete, verified locally):** Verified clean M8 baseline (`./tools/test.sh`: `210` tests, `210` passed, `4,918` checks, `201.4s`). Audited M8 screenshots, exported APK (`build/android/abyssal-sovereign-debug.apk`), `m8_perf_bench.gd`, audio/asset manifests, and source code. Authored `docs/M9_SPEC.md` and prioritized `docs/M9_DEFECT_REGISTER.md` (1 P0 packaging leak, 6 P1 UI/perf/copy defects, 5 P2 polish/audio/packaging items, 1 P3 external gate).
  - **M9.1 Artistic Mastery (complete, verified locally):** Upgraded `tools/gen_sprites.py` with top-left/bottom-right shading, distinct humanoid silhouettes for 8 origins + 8 callings + 5 masks, 15 bespoke boss sprites, 18 institution-styled NPCs, 16 bespoke relics + 26 ornate artifacts, 24 distinct 64×64 woodcut emblems (`assets/portraits/emblems.png`), and 7 launcher/Android adaptive icons (`assets/icons/`), all tagged `provisional_m9_asset` while preserving audio provenance. Replaced `MapView` hard square tile lighting with soft concentric lantern/hearth radial light (`_draw_player_lantern`). Added O(1) memoized `_region_cache` and `_tile_cache` in `AssetRegistry` (100-frame tile prep dropped from `1587.41 ms` to `230.21 ms`). Created `tools/gen_comparison_sheets.py`, 4 comparison sheets (`docs/screenshots/m9/comparison/`), and `docs/ASSET_BACKLOG.md`. Verified `test_m8_assets` (65 checks), `test_m8_renderer` (182 checks), `test_m8_audio` (257 checks).
  - **M9.2 The Mobile-First Experience (complete, verified locally):** Redesigned `src/ui/main.gd` portrait & touch-landscape HUD with a compact top vital bar, collapsible `Stats ▾` drawer, maximum map space, and a fixed zero-scroll bottom dock placing the 3×3 D-pad and 4-column action grid side-by-side (`left_handed` swaps sides). Refactored `_open_overlay()` with sticky `[×]` headers and height-bounded internal scrolling, added `×` top back buttons on Settings/Codex/Controls, fixed `HBoxContainer` label wrapping in `_show_atlas()` and `_show_people()`, completed `NOTIFICATION_WM_GO_BACK_REQUEST` / `KEY_ESCAPE` routing across `TITLE` sub-screens and `Screen.END`, fixed portrait banner top offset, and fixed `tools/ui_smoke.gd` frame-0 screenshot timing + viewport-bounds checks (`39` steps, `0` failures, `0` leaks across `1280x720`, `2340x1080`, `720x1280`).
  - **M9.3 Interaction and Game Feel (complete, verified locally):** Added `"actor_id"` to `melee_hit`/`melee_miss` non-serialized `World.events` (`src/sim/world.gd`), smooth melee attacker lunge (`VfxLayer._add_lunge`) respecting `reduced_motion`/`instant_actions`, and 1px dark drop-shadow behind floating combat text (`src/ui/vfx_layer.gd`). Added context-sensitive action highlights (`_update_action_highlights()` for `Get`, `Use`, `Stairs`, `Build`, `Rest`, `Mask`), interactive Aim/Look/Auto touch mode bars (`_sync_mode_bar()`), seamless NPC counsel & merchant multi-purchase modal flow, Forsake-contract confirmation safeguard, inline inventory status/comparison tags (`[?]`, `[✦]`, `[☠]`, `[▲]`, `[▼]`), and `AudioManager` tween cleanup on exit (`src/ui/audio_manager.gd`). Added `tests/test_m9_polish.gd` (`3/3`, `12` checks) and verified `test_m8_vfx`, `test_save` (`16/16`, `96` checks), and desktop + portrait `ui_smoke.gd` (`39` steps, `0` failures).
  - **M9.4 Narrative and Atmospheric Polish (complete, verified locally):** Fixed boss sighting banner (`"description"` field + `"boss_seal"` emblem), updated Title footer to `v1.0.0-rc.1`, grouped duplicate starting items (`2×` / `3×`) in `_describe_choice()`, deduplicated `species.json` descriptions against `Traits.KNOWN`, replaced Exile meta-copy in `difficulty.json`, removed repeated `"damp"` in `narrative_frames.json`, polished `_show_end()` grammar + profile display, and authored `docs/OWNER_CANON_LEDGER.md` preserving deliberate theological ambiguity. Verified `test_content`, `test_manifest`, `test_m8_narrative`, `test_m7_difficulty`, and `test_save`.
  - **M9.5 Soundtrack and Audio Mastering (complete, verified locally):** Upgraded `tools/gen_audio.py` to 44.1 kHz `-q:a 3` with active RMS normalization and soft peak limiting (`SFX -15.5 dBFS RMS`, `Ambience -25 dBFS RMS / 8s loops`, `Music -19 dBFS RMS / 12s loops` + circular wrap-around reverb), keeping all 16 liturgical music stems tagged `placeholder_liturgical_temp` / `project-original-placeholder` pending VENEFICA LUX owner stems and tagging SFX/ambience `provisional_m9_asset`. Fixed `AudioManager.set_paused()` unmute-at-zero bug, upgraded Sphere ambience to dual-deck crossfading (`_ambience_decks`), added per-SFX `45 ms` cooldown + subtle volume jitter, and wired `discovery` (`level_up`), `identify`, `contract_sign`, `seal_break`, and `ui_confirm`. Verified `test_m8_audio` (`257` checks), `test_m8_assets` (`65` checks), `test_m9_polish` (`16` checks), and `test_save` (`96` checks).
  - **M9.6 Final Gameplay Integrity (in progress):** Run fresh dev-salt checks (`m9dev_profiles`, `m9dev_matrix`) and fresh claimed validation soak (`m9_rc1_validation`), recording honest findings in `balance/CHANGES.md` and `DESIGN.md`.

## Owner decisions still open

- Profile names and parameters (provisional); whether Veil-Touched's residual bot-play gap is intended.
- Human playtest results (`docs/PLAYTEST.md`) and physical Android / Windows / Web runtime verification (`NOT_RUN`).
- Release Android keystore creation (owner creates outside the repo) and external VENEFICA LUX soundtrack authorization/swap.
- Formal canon promotion review for `Proposed` M6 entities (PR #300 locations/people/institutions/threads remain `Proposed`).

### M9.6 — Final Gameplay Integrity (done)

- Executed 4×32-run dev profile sweeps (`m9dev_prof_{initiate,exile,adversary,sovereign}`: monotonic win rates `75.0% -> 68.8% -> 65.6% -> 56.2%`, `0-3` capped runs) and 256-run 64-pair dev matrix (`m9dev_matrix`: `211` won `82.4%`, `39` dead, `6` capped; `86/86` monsters, `28/28` floors, `24/24` threads; `suspects: []`).
- Claimed fresh salt `m9_rc1_validation` in `balance/validation_ledger.txt` and ran `v9_rc1_exile` (`256` runs: `219` won `85.5%`, `35` dead, `2` capped; `0` capped across `explorer`/`narrative`/`specialist`; Veil-Touched `25/32` `78.1%` vs Human `26/32` `81.2%`; `1,534` Relic Work, `246` Transmute; all 4 victory endings reached).
- Recorded non-tuned integrity verdicts in `balance/CHANGES.md` and `DESIGN.md`; Depth 2 Vault Enumerator pressure and Occultist/Ophite Binder early frailty remain flagged for human playtest (`docs/PLAYTEST.md`).

### M9.7 — Human Playtest and Accessibility Gate (done)

- Rewrote `docs/PLAYTEST.md` into an actionable external playtest package covering v1.0.0-rc.1 install/launch across Linux/Windows/Android/Web, verified Desktop & Touch controls, new-player tactical guide, explicit known limitations (`provisional_m9_asset`, `placeholder_liturgical_temp`, `NOT_RUN` hardware runtimes, debug APK), bug-reporting checklist, accessibility/viewport/mode coverage matrix, and 9-axis human playtest questionnaire.
- Preserved `Status: No human playtest has been run.` prominently; no human feedback was simulated.

### M9.8 — Distribution Architecture (done; fixes P0-1)

- Updated `project.godot` (`config/version="1.0.0-rc.1"`, `config/icon="res://assets/icons/icon_512.png"`) and all 4 presets in `export_presets.cfg` with strict exclude filters (`balance/*,build/*,docs/*,release/*,test-results/*,tests/*,tools/*,content/lore/*,*.md`), Web PWA icons (`144`/`180`/`512`), and Android version (`code=10000`, `name="1.0.0-rc.1"`) + adaptive launcher icons (`192`/`432`).
- Created `tools/package_rc.sh` and updated `tools/verify.sh` (adding `720x1280` portrait UI smoke and APK zero-leak hygiene check); verified `./tools/package_rc.sh` produces all 4 portable packages in `build/release/` (`linux-x86_64.tar.gz`, `windows-x86_64.zip`, `web.zip`, `android-debug.apk`) + `SHA256SUMS.txt` with zero leaked dev/lore/doc files. Godot's exporter signed (`Signed` + `Verifying APK...`) and bundled `META-INF/ANDROIDD.{RSA,SF}` (standalone `apksigner verify` on shell PATH requires `java`, not in default `PATH`).
- Created `docs/INSTALL.md` covering install/uninstall, OS `user://` save paths, backup/recovery, `v1`–`v12` save upgrade compatibility, 100% offline guarantee, and external owner keystore signing. Resolved `P0-1` in `docs/M9_DEFECT_REGISTER.md`.

### M9.9 — Product Identity and Release Materials (done; resolves P2-5)

- Replaced stale `v0.5-dev` `README.md` with accurate `v1.0.0-rc.1` overview, verified baseline counts, accessibility highlights, and build/test commands.
- Created `docs/release/PRODUCT_KIT.md`, `docs/release/RELEASE_NOTES.md`, `docs/release/PRIVACY.md`, and `docs/release/CREDITS_AND_LICENSES.md` (with Godot 4.7.2 MIT license notice, measured package sizes, `provisional_m9_asset` / `placeholder_liturgical_temp` provenance, zero telemetry/account guarantees, and explicit open human/external gates).
- Resolved `P2-5` in `docs/M9_DEFECT_REGISTER.md`.

### M9.10 — Release Candidate Gate & Final Verification (done; `v1.0.0-rc.1` complete locally on `main`)

- Fixed Godot Dummy-driver audio playback leak (`AudioManager._can_output_audio()`) and added Windows numeric `file_version`/`product_version` (`1.0.0.1`) in `export_presets.cfg`.
- Re-verified full automated gate after the final edit: `./tools/test.sh` -> **`214 tests, 214 passed, 0 failed, 4947 checks, 195.2s`**; `m8_smoke.gd` (`4 combinations passed, RNG invariant -4367008355839543814`); `m8_perf_bench.gd` (`prep_100frames_tile_ms=236.88`, `save_bytes=66743`, `valid_reload=true`); `ui_smoke.gd` at `1280x720`, `2340x1080`, and `720x1280` (`39 steps, 0 failures`, 0 exit leaks, screenshots visually inspected); `./tools/package_rc.sh v1.0.0-rc.1` (`SHA256SUMS.txt` verified); Linux exported binary launch (`--quit-after 30` exited 0, 0 leaks).
- Authored `docs/M9_REPORT.md`, `docs/RELEASE_CHECKLIST.md`, and updated `ROADMAP.md`. Milestone 9 (`v1.0.0-rc.1`) is pushed to `origin/main` and published as a GitHub pre-release (`https://github.com/sophiashadow/Abyssal-Sovereign/releases/tag/v1.0.0-rc.1`); external human/hardware gates remain open (`docs/RELEASE_CHECKLIST.md`).

### RC2 — Stabilization, Bug Fixes, Usability & Optimization (done locally on `main` as `v1.0.0-rc.2`)

- Resolved owner-reported RC1 human playtest issues (`RC2-P1-1` movement footsteps, `RC2-P0-1` Android alignment/movement lockup) and all audited RC2 defects (`RC2-P1-2`..`RC2-P2-2`) in [docs/RC2_DEFECT_REGISTER.md](RC2_DEFECT_REGISTER.md).
- Added opt-in `footstep_sounds` (default `false`) in `GameSettings` + Settings UI, `MAX_SFX_PER_BATCH` spam cap, `load_from_path`/`save_to_path` corruption recovery, mobile `camera_zoom = 1.5`, `_on_viewport_resized`, logical safe-area scaling, floating portrait `Stats ▾`, pinned landscape D-pad, `Fit` / `Reset layout & view`, `MapView.cancel_press()`, two-row wrapping Inventory + accurate tradeoff badges, Settings scroll/Close rebuild, `VfxLayer.step()` idle fast-path, `tests/test_rc2_stability.gd`, and `tools/ui_rc2_adversarial.gd`.
- Verified `221/221` tests (`4998` checks), `m8_smoke.gd`, 3-viewport `ui_smoke.gd` (`39 steps, 0 failures`), 4-viewport `ui_rc2_adversarial.gd` (`40 steps, 0 failures` including `480x800` at `1.75×` scale), `./tools/package_rc.sh v1.0.0-rc.2`, and local Linux RC2 binary launch. Reinstalled `~/.local/opt/abyssal-sovereign/` for laptop playtesting. Awaiting owner authorization to push/publish `v1.0.0-rc.2`.

### Quality & Modernization Pass (2026-12-17, complete locally on `main`)

- **Core Hygiene & Persistence:** Typed remaining `var fl: Variant` declarations in `src/sim/world.gd` (`_migrate()`); added `minimap_enabled` and atomic `.tmp`-then-rename writes in `GameSettings.save_to_path()` (`src/ui/game_settings.gd`); added `_atlas_tex_cache` memoization plus `monster_region()` / `item_template_region()` in `AssetRegistry` (`src/ui/asset_registry.gd`).
- **UI Architecture & Visual Polish:** Extracted `UiTheme` (`src/ui/ui_theme.gd`) and procedural astrolabe `TitleBackdrop` (`src/ui/title_backdrop.gd`, respecting `reduced_motion`); upgraded `VfxLayer` (`src/ui/vfx_layer.gd`) with directional melee slashes and critical cross-slash + ring effects; upgraded `MapView` (`src/ui/map_view.gd`) with reusable draw caches, wall-to-floor ambient shadows, subtle vignette, desktop hover reticle + `tile_hovered` signal, and a tactical minimap overlay.
- **UX, Ergonomics & Bug Fixes (`src/ui/main.gd`):** Moved Opening Descent / Sphere banner emission from `_reset_layout_and_view()` into `_start_game()`; modernized Title and Character Creation cards + live build chip; wired status/contract/mask pills, quick-cast `[1]–[6]` active talent buttons, inline inspect sprites + hover readout, inventory equipped sprites, Build tree icons + rank pips, tabbed Codex (`Overview | Foes | Places | Armory | Runs`), tabbed Settings (`All | Display | Access | Motion | Audio | Play`) + Minimap toggle, `_activate_talent()`, and full keyboard cursor navigation in `aim_mode` and `look_mode`.
- **Verification (local Linux, Godot `4.7.2.stable`, `GL Compatibility`):**
  - `./tools/verify.sh`: `./tools/test.sh` **`226 tests, 226 passed, 0 failed, 5032 checks, 247.4s`** (includes new `tests/test_modernization.gd`), `tools/ui_smoke.gd` at `1280x720`, `2340x1080`, `720x1280` (`39 steps, 0 failures` each), and `tools/ui_rc2_adversarial.gd` at `1280x720`, `720x1280` (`40 steps, 0 failures` each).
  - Additional viewports: `tools/ui_rc2_adversarial.gd` at `480x800` and `1600x720` (`40 steps, 0 failures`, 0 errors, 0 leaks).
  - `tools/m8_smoke.gd`: `4 combinations passed, RNG invariant (-4367008355839543814)`.
  - `tools/m8_perf_bench.gd`: `content_load_ms=40.93`, `pres_load_ms=18.97`, `turn_mean_ms=2.666` (`p95 10.392`), `prep_100frames_glyph_ms=154.70`, `prep_100frames_tile_ms=277.35`, `save_bytes=66743` (`valid_reload=true`), `static_mem_mb=37.90`, `peak_static_mem_mb=77.55`.
  - Visual screenshot inspection (`test-results/shots_modern/{desktop,mobile_portrait}/`): verified Title, Create, In-Game, Inventory, Settings, and Portrait Touch views.
  - Platform exports (`--exports`) and held-out soak (`--soak`) were `NOT_RUN` in this pass.
- **Google Flow Music Soundtrack Integration (2026-12-17, complete — 16/16 tracks replaced & verified):**
  - Created `docs/SOUNDTRACK_FLOW_PROMPTS.md` (16 dark occult-medieval liturgical Lyria prompts) and `tools/import_soundtrack.py` (44.1 kHz stereo decode, silence trim, 3.0s equal-power tail-to-head loop crossfade for looping stems and 20ms/0.8s fades for one-shots, `-19.0 dBFS` active RMS / `-3.0 dBFS` peak ceiling, `libvorbis -q:a 5`, and `soundtrack_manifest.json` + `asset_provenance.json` updates).
  - Updated `.gitignore` (`staging/`), `export_presets.cfg` (`staging/*` excluded), and `tests/test_m8_audio.gd` (accepts `placeholder_liturgical_temp`, `approved_flow_lyria`, `approved`).
  - Imported, mastered, and seamlessly looped all **16/16** owner-generated Google Flow Music (Lyria 4) WAV tracks into `assets/audio/music/*.ogg` (`48M` total; all 16 contexts in `content/presentation/soundtrack_manifest.json` updated to `approved_flow_lyria` and `asset_provenance.json` updated to `approved`).
  - Wired explicit `(stream as AudioStreamOggVorbis).loop = want_loop` in `AudioManager._load_stream()` (`src/ui/audio_manager.gd`), sanctuary `region_kind == "sanctuary"` music context routing in `Main._sync_audio_context()` (`src/ui/main.gd`), and `>60s` `AudioStreamOggVorbis` import verification in `tests/test_m8_audio.gd`.
  - Re-imported assets (`godot --headless --path . --import`), exported fresh Linux release binary (`./tools/export.sh linux`, `120M`), verified headless launch (`--audio-driver Dummy --quit-after 30` exit 0), and updated local installs (`~/.local/opt/abyssal-sovereign/` and `~/Applications/abyssal-sovereign/`, SHA-256 parity verified).
  - Verified after final code edits: `test_m8_audio` (`3/3`, `273 checks`), `test_m8_assets` (`3/3`, `65 checks`), `test_m9_polish` (`6/6`, `25 checks`), `test_modernization` (`5/5`, `34 checks`), `tools/ui_smoke.gd` at `1280x720` (`39 steps, 0 failures`), and `tools/ui_rc2_adversarial.gd` at `720x1280` (`40 steps, 0 failures`, 0 errors, 0 exit leaks). Full 226-test soak + Windows/Web/Android exports (`--exports`) were `NOT_RUN` after the audio swap.
  - **Modern Roguelike UI, DCSS Controls, Universal Explainability & Typography Pass (2026-12-17, complete & documented on `main`):**
    - **Occult-Medieval Typography (`assets/fonts/`, `src/ui/ui_theme.gd`, `src/ui/map_view.gd`, `content/presentation/asset_provenance.json`, `docs/release/CREDITS_AND_LICENSES.md`):** Bundled SIL OFL 1.1 variable TTFs (`Cinzel` display, `Alegreya` + `Alegreya-Italic` body/narrative, `JetBrains Mono` tabular stats/keycaps/Glyph mode) with Unicode fallbacks and `UiTheme.clear_font_cache()` exit cleanup; all 4 fonts tagged `SIL OFL 1.1` / `approved` in `asset_provenance.json`.
    - **DCSS-Inspired Controls & Cautious Auto-Fight (`src/sim/assist.gd`, `src/ui/game_settings.gd`, `src/ui/main.gd`):** Added Node-free `Assist.autofight_step()` (`Tab`: melee, clear ranged shot, or safe approach; refuses `<35%` HP or `STOP_STATUSES`) and `Assist.run_step()` (`Shift+Direction`). Remapped Atlas to `Shift+O`, added `Q` (Quick-Use consumables), `D` (Quick-Drop), `?` (`Controls & Legend`), `Ctrl+L` (log filter), `Shift+5`/`R` (Rest), `Look` `Tab`-cycle/`Enter`-travel, `a`–`p` overlay row hotkeys, and `dcss` (`DCSS / Vi`) vs `wasd` (`Modern WASD`) control presets while keeping `KEY_V` unbound by default.
    - **Universal "Explain Everything" (`src/ui/explain.gd`, `src/ui/tooltip_layer.gd`):** Built custom viewport-clamped occult-ledger `TooltipLayer` + `Explain` registry covering every action, vital bar, stat chip, weapon/ranged/resists/Way/Apotheosis, Mask/Contract/Status pill, explored map tile (foes, NPCs, items, traps, hazards+combos, stairs, portals, walls/floors), Setting, Character Creation choice, Inventory item/badge, Build talent, and overlay keyboard focus footer (`_overlay_hint_lbl`).
    - **Desktop HUD & Layout Hierarchy (`src/ui/minimap_view.gd`, `src/ui/main.gd`):** Docked `MinimapView` in the desktop right sidebar (eliminating banner/minimap collision), placed tabular numbers inside vital bars, replaced the flat stat/key-help text walls with interactive hoverable chips, DCSS-style Visible Threats roster (hover tile highlight + inspect/aim), grouped 3×5 tactical action grid + 3×2 Sheet Strip with dynamic keycap badges (`UiTheme.attach_keycap()`), and clickable log filter pills (`All | Combat | Dangers | Story`), while preserving RC2's viewport-locked mobile portrait/touch controls.
    - **Repo Docs, Dev Logs, Screenshots & Local Install Sync:** Refreshed `README.md`, `docs/PLAYTEST.md`, `docs/release/{RELEASE_NOTES,PRODUCT_KIT,CREDITS_AND_LICENSES}.md`, `ROADMAP.md`, `docs/RELEASE_CHECKLIST.md`, `ARCHITECTURE.md`, `DESIGN.md`, `docs/ASSET_REGISTRY.md`, and staged verified UX screenshots in `docs/screenshots/ux/` (with `.gdignore`). Synced companion docs (`CREDITS_AND_LICENSES.txt`, `RELEASE_NOTES.txt`, `INSTALL.txt`, `PRIVACY.txt`), `install.sh` / `uninstall.sh`, and exported Linux binary in `~/.local/opt/abyssal-sovereign/` and `~/Applications/abyssal-sovereign/`.
    - **Prebuilt Playtester Distribution & Published `v1.0.0-rc.2` GitHub Pre-Release:**
      - Added 1-step `install.sh` / `uninstall.sh` inside the Linux tarball (`tools/package_rc.sh`), created `tools/setup_godot.sh` (`--templates` / `--run` helper fetching pinned Godot `4.7.2.stable` for source builders), and added a top-of-`README.md` `curl ... | tar -xz` 1-liner pointing directly to GitHub Releases.
      - Built and hygiene-checked all 4 `v1.0.0-rc.2` release archives via `./tools/package_rc.sh v1.0.0-rc.2`: `abyssal-sovereign-v1.0.0-rc.2-linux-x86_64.tar.gz` (`76M`), `abyssal-sovereign-v1.0.0-rc.2-windows-x86_64.zip` (`86M`), `abyssal-sovereign-v1.0.0-rc.2-web.zip` (`59M`), `abyssal-sovereign-v1.0.0-rc.2-android-debug.apk` (`105M`), and `SHA256SUMS.txt`.
      - Verified extracted Linux tarball launch (`bash -n install.sh uninstall.sh` and `DISPLAY=:0 ./abyssal-sovereign.x86_64 --audio-driver Dummy --quit-after 30` exit `0`) and published GitHub Pre-Release `v1.0.0-rc.2` on `origin`.
    - **Playtester UX Fixes (2026-12-17, post-RC2 publish on `main` -> refreshed on `v1.0.0-rc.2`):**
      - Reserved **`W` / `A` / `S` / `D`** strictly for movement in both presets (`RESERVED_KEYS` + `KEY_DIRS` 4-way WASD out of the box alongside Arrows/Numpad/Vi; switched default `drop` -> `Shift+G`, `abilities` -> `Shift+C`, `search` -> `Shift+X`; `WASD 8-Way` adds `Q/E/Z/C` diagonals).
      - Fixed hardcoded `'e'`/`'f'` key prompts: `World._describe_floor_here()` now logs `(use or tap to interact)`, `Main._format_log_text()` renders the active `interact` keybind (`E`/`N`/custom, or `(tap to use)` in touch mode), Aim hints use `_key_name("fire")`, and `Explain.tile()` takes `settings` to display live keycaps on explored features/traps/items/player tile.
      - Fixed playtester "stuck when shackled (`Pinned`) from >1 tile away" report: added `Actor.status_turns()`, updated `World.player_move()` pinned prompt to state remaining turns and `Space`/`.` turn advancement, made desktop `Wait` (`Space`) permanent even for `mask_stances` characters, highlighted `Wait` amber when `Pinned`, added contextual `Wait 1 Turn (Space) — Pinned (N)` / `Fire` / `Act` mode bar in `_sync_mode_bar()`, and guarded click-travel against queued stalls while `Pinned`. Added seeded proc-gen & Wait/Advance Turn docs to `README.md` / `docs/PLAYTEST.md`, plus regression tests in `tests/test_ux_overhaul.gd`.
    - **Morgue Export, Final Moments, Daily/Copy Seed, GitHub Actions CI & GitHub Pages Web Deploy (2026-12-17, pushed to `main`):**
      - Added Node-free `src/sim/morgue.gd` (`Morgue.format`, `Morgue.last_moments`, `Morgue.daily_label`, `Morgue.daily_seed`) and atomic `src/persistence/morgue_io.gd` (`MorgueIO.save` -> `user://morgues/`).
      - Wired **Daily Seed** button in Character Creation, **Copy Seed** in Pause and End screens, and **Final Moments** panel + **Copy Morgue** button in `Main._show_end()` (`src/ui/main.gd`), preserving `World` RNG determinism (`tests/test_morgue.gd` `3/3`, `17` checks).
      - Added `.github/workflows/ci.yml` (`./tools/test.sh` on push/PR) and `.github/workflows/pages.yml` (HTML5 WebGL2 deploy to `https://sophiashadow.github.io/Abyssal-Sovereign/`).
      - Verified `test_morgue` (`3/3`, `17` checks), `test_ux_overhaul` (`7/7`, `105` checks), `test_save` (`16/16`, `96` checks), `test_m7_settings` (`3/3`, `96` checks), `test_modernization` (`5/5`, `34` checks), `tools/ui_smoke.gd` (`39/39` at `1280x720` & `720x1280`), `tools/ui_rc2_adversarial.gd` (`40/40` at `1280x720` & `720x1280`), refreshed Linux export (`--audio-driver Dummy --quit-after 30` exit `0`), and local install sync. Live browser WebGL2/IndexedDB verification on GitHub Pages remains `NOT_RUN` locally until browser testing.
    - **CI/Pages Green & Automated Tag Release Workflow (2026-12-17, pushed to `main`):**
      - Confirmed GitHub Actions `CI` (`50208755857`) and `Deploy Playable Web Build to GitHub Pages` (`50208755720` / `50208754525`) succeeded (`HTTP/2 200` live at `https://sophiashadow.github.io/Abyssal-Sovereign/`).
      - Added `.github/workflows/release.yml`: triggered on `v*` tags (or manual `workflow_dispatch` dry-run/publish), runs `./tools/test.sh`, generates an ephemeral Android debug keystore, executes `./tools/package_rc.sh "$TAG"`, headlessly smoke-tests the Linux tarball, uploads artifacts, and creates/updates the GitHub Release automatically.
    - **Release `v1.0.0-rc.3` (2026-12-17):**
      - Bumped version to `1.0.0-rc.3` (`1.0.0.3` / `10003`) across `project.godot`, `export_presets.cfg`, `src/ui/main.gd`, and `tools/package_rc.sh`, updated docs/download links to `v1.0.0-rc.3`, synced local Linux installs, and pushed `main` + tag `v1.0.0-rc.3` to trigger automated 4-platform release packaging and publication via `.github/workflows/release.yml`.
    - **Interactive Full-Floor Dungeon Map (`2026-12-17`, post-`5035533` on `main`):**
      - Upgraded `src/ui/minimap_view.gd` with `expanded` full-floor rendering (walls, visible/remembered floor, water, sanctuary floor, hazards, stairs, branches, sealed/open door, explored loot, interactive features, visible NPCs/foes/bosses, `@` player, centered glyphs when `_cell >= 8.0`, and hover reticle), `tile_hovered`, `expand_requested`, and `MinimapView.points_of_interest(w)`.
      - Added `"dungeon_map"` shortcut (`Shift+M`), `Explain.action("dungeon_map", ...)`, `Main._show_dungeon_map()` overlay (interactive map, hover inspection readout, symbol legend, clickable POIs, switch-to-Atlas), sidebar `Map ⤢` button + right-click expand, Atlas link, and Pause menu entry (`ui_smoke` `39/39`, `ui_rc2_adversarial` `40/40` across `1280x720`, `720x1280`, and `480x800`, `test_ux_overhaul` `8/8` `111 checks`, `test_m7_settings` `3/3` `100 checks`, `test_modernization` `5/5`, `test_morgue` `3/3`).
      - Refreshed Linux export + local install sync, updated docs (`README.md`, `docs/PLAYTEST.md`, `docs/release/RELEASE_NOTES.md`), and pushed to `origin/main` (auto-updating live GitHub Pages Web build & `CI`).
    - **Verification (local Linux, Godot `4.7.2.stable`, `GL Compatibility`, `DISPLAY=:0`):**
      - `./tools/verify.sh`: `./tools/test.sh` **`231 tests, 231 passed, 0 failed, 5149 checks, 280.2s`** (includes new `tests/test_ux_overhaul.gd` `5/5`, `77 checks`); `tools/ui_smoke.gd` at `1280x720`, `2340x1080`, and `720x1280` (`39 steps, 0 failures` each); `tools/ui_rc2_adversarial.gd` at `1280x720`, `720x1280`, and extra `480x800` (`40 steps, 0 failures` each, 0 leaks).
      - Post-doc test subset (`test_m8_assets`, `test_m8_audio`, `test_content`, `test_ux_overhaul`) passed cleanly.
      - Visual screenshot inspection (`test-results/shots_ux/{desktop,mobile_portrait}/` -> `docs/screenshots/ux/`): verified Title, Character Creation, Desktop HUD, Inventory, Settings, and Portrait Touch views.
      - `NOT_RUN`: held-out balance soak (`--soak`) after UX pass, physical Windows runtime, Web IndexedDB persistence, physical Android RC2 re-test, and external human playtesting.

## Do not

- Modify FALSE LIGHT, Sovereign-Ops or any other repository. FALSE LIGHT documents are read-only sources.
- Push to a new branch, merge, publish or release without the owner's explicit authorization for that action.
- Add credentials, keystores, personal or biographical information, or persona and voice documents.
- Settle what the lore sources leave ambiguous, or tune balance against the held-out salt.
- Report a build, test or device result that did not run.
