# Handoff: ABYSSAL SOVEREIGN

For the next agent: Antigravity, Gemini, Codex, Claude or any other. Read `AGENTS.md` first; its rules win over this file. Update this file at every stop.

## Current state (2026-12-25, mobile-first UI/UX optimization pass, `SAVE_VERSION := 15`)

- **Mobile-first UI/UX pass implemented on `ux/mobile-first-pass` (merged to `main`):**
  - **Mobile web detection (`src/ui/game_settings.gd`):** `_init()` now detects `OS.has_feature("web_android")` and `OS.has_feature("web_ios")` alongside native `mobile`, enabling touch controls and mobile defaults (`text_scale_index = 2`, `control_scale_index = 3`, `tile_size_index = 4`, `camera_zoom = 1.5`).
  - **Scrollbar theme (`src/ui/ui_theme.gd`):** Added `_apply_scrollbar_theme()` with explicit static types; hides stepper buttons on all platforms, uses transparent tracks + slim passive gold grabbers (`content_margin_left = 2.0`) on touch, and recessed tracks + gold/false-sun grabbers on desktop.
  - **Whole-container touch scrolling, pinned `MobileCoreBar`, breakpoints, & safe areas (`src/ui/main.gd`):** Added `_is_touch_scroll_ui()`, `_configure_scroll()`, `_enable_touch_scroll_passthrough()` across all `ScrollContainer`s; added web CSS safe-area inset bridge (`window.__abyssalSafeInsets`); added pinned 5-button `MobileCoreBar` (`Bag`, `Get`, `Fight`, `Act`, `Rest`, `>=44px` targets, primary `Bag` styling) in portrait and mobile/narrow landscape while omitting duplicates from the secondary grid (`exclude_core = true`); removed nested `drawer_l` `ScrollContainer` in mobile landscape; raised `×` close buttons to `48px` on touch (`44px` desktop) and tab/quick-bar buttons to `>=44px` on touch; preserved 1024px/1440px+ desktop layout unchanged.
  - **Web single-touch lock (`export_presets.cfg`):** Configured `html/head_include` with `100dvh`, `viewport-fit=cover`, `touch-action:none`, `overscroll-behavior:none`, `env(safe-area-inset-*)` + `__abyssalSafeInsets()`, `16px` form font floor, and `passive:false` `preventDefault()` listeners.
  - **Tests (`tests/test_ux_overhaul.gd`):** Added `test_scrollbar_theme_touch_and_desktop` and `test_web_export_head_include_locks_touch_and_safe_areas`.
- **Verified (local, Linux, 2026-12-25):**
  - `./tools/test.sh`: **`311 tests, 311 passed, 0 failed, 7,033 checks, 218.1s`**, 0 engine errors.
  - `ui_smoke.gd` (`godot --headless --audio-driver Dummy`, `xvfb-run` unavailable in container): `39/39` (`0` failures, `0` errors) at **`390x844`**, **`844x390`**, **`768x1024`**, and **`1440x900`**.
- **Still `NOT_RUN`:** Real-phone browser verification of single-touch lock, safe-area insets, and touch scroll feel, plus Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `v1.0.0-rc.7` tagged & pushed from `main`, `SAVE_VERSION := 15`)

- **Release `v1.0.0-rc.7` prepared & packaged:** Bumped `project.godot`, `Main.APP_VERSION`, and `tools/package_rc.sh` default to `1.0.0-rc.7`; synced `README.md`, `CHANGELOG.md`, `docs/INSTALL.md`, `docs/release/{RELEASE_NOTES,CREDITS_AND_LICENSES,PRODUCT_KIT,ITCH_IO_LAUNCH_KIT}.md`.
- **Packaged archives (`build/release/`, zero-leak & `SHA256SUMS.txt` verified):** Linux `.tar.gz` (`77M`), Windows `.zip` (`86M`), Web `.zip` (`59M`), Android debug APK (`105M`); installed desktop binary at `~/.local/opt/abyssal-sovereign/abyssal-sovereign.x86_64` updated and smoke-tested (`--quit-after 15`, 0 errors).
- **CI verified:** Run `50690534608` on `b09e424` **passed** (`2099996` CI `50690254232` was superseded/cancelled); GitHub Pages deploy `50690254215` on `2099996` **passed**. Full `./tools/verify.sh` passed at `2099996` (`298/298` tests, `6,971` checks, `ui_smoke` `39/39` × 3, `ui_rc2_adversarial` `40/40` × 2).
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` after `0dc373e` — ALL Tier 1–4 milestones & follow-ups complete, `SAVE_VERSION := 15`)

- **Final three software follow-ups implemented & verified (`World.SAVE_VERSION := 15` and `CODEX_VERSION := 1` unchanged):**
  - **T2.4 Portcullis & override lever (`src/gen/room_archetypes.gd`, `src/sim/ecology.gd`, `src/sim/world.gd`, `src/ui/main.gd`):** 11th room archetype `"portcullis_chamber"` with two open `IRON_GRATE` `"portcullis"` gates linked via `link_id` to a repeatable interior `"override_lever"`. Toggles empty gates between `IRON_GRATE` (`:`) and `WALL` (`|`), refuses to crush occupying actors, and updates FOV.
  - **T2.5 Codex conduct seals (`src/sim/codex.gd`, `src/ui/main.gd`):** Zero-power `Codex.SEAL_DEFS` & `Codex.seals` (`untouched`, `unmended`, `steel_only`), awarded strictly on Victory with intact conducts, backward-compatible with legacy `user://codex.json`, surfaced in Codex Overview and new `"Seals"` tab.
  - **T3.1 Live `Replay` recorder & viewer (`src/sim/replay.gd`, `src/sim/world.gd`, `src/ui/main.gd`):** Transient `World.replay_recorder` captures live `player_*` actions (`_rec_lock` deduplicated); `Replay.replay_to_step()` reconstructs any turn with full-floor visibility; `_show_end()` adds `"Watch Replay (N steps)"` opening an interactive ASCII omniscience viewer (`|<`/`-10`/`-1`/`Play`/`Pause`/`+1`/`+10`/`>|` + SHA-256 verification badge + safe timer teardown).
- **Last verified (local, Linux, 2026-12-20):**
  - `./tools/verify.sh` (with `user://` backup & automatic restore): **`298 tests, 298 passed, 0 failed, 6,971 checks, 318.2s`**, 0 engine errors; `ui_smoke.gd` `39/39` × 3 viewports (`1280x720`, `2340x1080`, `720x1280`); `ui_rc2_adversarial.gd` `40/40` × 2 viewports (`1280x720`, `720x1280`).
  - Rebuilt all 4 local exports via `./tools/export.sh all` (`build/linux/abyssal-sovereign.x86_64` 121M, `build/windows/abyssal-sovereign.exe` 155M, `build/web/index.html`, `build/android/abyssal-sovereign-debug.apk` 105M signed & verified).
  - Updated installed desktop binary at `/home/lux/.local/opt/abyssal-sovereign/abyssal-sovereign.x86_64` (`~/.local/bin/abyssal-sovereign`) and verified launch (`--quit-after 15`, 0 errors).
  - GitHub Pages deploy (`50690254215`) **passed** on `2099996`; CI run (`50690254232`) running at doc-sync time (`0dc373e` and `80031ec` CI runs both **passed**).
- **Remaining:** Only external runtime/hardware/release gates (`NOT_RUN`): Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`). `build/release/` and `project.godot` remain at tagged `v1.0.0-rc.6` (no new release tag cut).

## Historical state (2026-12-20, `main` at `80031ec`, pushed to `origin/main`, `SAVE_VERSION := 15`)

- **All branches merged & pushed:** Every local and remote branch (`ccr-c6f8b898-fu2jtp`, `fix/sim-audit-parity`, `origin/ccr-4b7d6997-36eyn5`, `origin/fix/world-gd-parse-errors`, `origin/hygiene-ci-doc-sync`) is an ancestor of `main`. PRs #1–#4 are all merged; `origin/HEAD` now points to `origin/main`.
- **PR #4 reconciliation (`7519e89`, `80031ec`):** Merged `origin/main` (`fe7a64f`) with `-s ours` to preserve the verified `5477d39` tree (`v14 → v15` schema owning `covenants_state`/`rivals_state`/`desperation`, rebuilding `affix_memory` on load), and ported PR #4's equip-time `identify_item()` calls into `World.player_use_at()`.
- **Docs & test sync:** Updated `docs/KNOWN_ISSUES.md`, `docs/RESEARCH_ROADMAP.md`, `docs/INSTALL.md`, `README.md`, `CHANGELOG.md`, and added equip-time `affix_memory` regression coverage in `tests/test_tier2_systems.gd`.
- **Last verified:**
  - Full `./tools/verify.sh` on `5477d39`: **`295/295` headless tests (`6,873` checks, `278.1s`, 0 engine errors)**; `ui_smoke.gd` `39/39` × 3 viewports; `ui_rc2_adversarial.gd` `40/40` × 2 viewports.
  - Post-merge targeted tests on `80031ec`: `test_equipment_discovery` (`5/5`), `test_tier2_systems` (`4/4`, `40` checks including equip-time `affix_memory`), `test_tier3_4_systems` (`4/4`), `test_qol_bulk` (`3/3`) — `0` errors.
  - GitHub Pages deploy (`50688491029`) and GitHub Actions CI (`50688490995`: headless tests, UI smoke, adversarial UI) both **passed** on `80031ec`.
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` after `ea8fb90` + UI wiring & bulk QoL, `SAVE_VERSION := 15`)

- **UI wiring & bulk QoL pass complete and verified locally (`World.SAVE_VERSION := 15` unchanged):**
  - **Multi-drop & bulk pickup:** `World.player_drop_many()` & `player_pickup_all()`; Pack **Multi-Drop** mode (`[✓]`/`[ ]`, `Drop Selected`, one-click `Drop [low]`, `All`/`None`), `"Take All Underfoot (N)"` button when `>= 2` items lie on your tile, and `"×"` search clear button.
  - **Tier 3–4 UI wiring:** `_show_covenants()` (from Pause & Build, plus active/broken list in Build), emergency `"Burn Oath (Emergency Escape)"` in Pause at `<= 35%` HP, and opt-in `load_mods` / `echoes_enabled` toggles in `GameSettings` & Settings (both default `false`).
  - **Tooltip & Help fixes:** `[low] Inferior duplicate` in `Explain.badge_legend()`, tooltips for `load_mods`/`echoes_enabled`, and `_show_help()` hit-chance formula synced to live `Combat.MIN_HIT` (`15%–95%` + soft evasion cap above `8`).
  - **Tests:** [tests/test_qol_bulk.gd](../tests/test_qol_bulk.gd) (`3/3`, `23` checks).
- **Last verified (local, Linux, 2026-12-20):**
  - `./tools/verify.sh` (with `user://` backup & automatic restore): **`295 tests, 295 passed, 0 failed, 6,873 checks, 278.1s`**, 0 engine errors; `ui_smoke.gd` `39/39` × 3 viewports (`1280x720`, `2340x1080`, `720x1280`); `ui_rc2_adversarial.gd` `40/40` × 2 viewports (`1280x720`, `720x1280`).
- **Next:** Push local commits (`837c9ab`..`HEAD`) to `origin/main` when authorized by owner (replaces non-compiling `8542215`). Optional follow-up: post-death `Replay` UI viewer overlay.
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` after `6a0f861` + T3.2/T3.3/T4.1/T4.3 — committed as `ea8fb90`)

- **All research-driven Tiers 1–4 milestones are implemented and verified locally (`World.SAVE_VERSION := 15`, `v1 → v15` migration intact).**
  - **T3.2:** [src/sim/covenants.gd](../src/sim/covenants.gd) (`quiet_witness`, `iron_debt`, `ash_penitent`, `oath_lock`), `World.player_take_covenant()`, `player_take_curse_bargain()`, `_check_covenant_taboos()`.
  - **T3.3:** [src/sim/rivals.gd](../src/sim/rivals.gd) (2 autonomous rivals on dedicated RNG stream, every 25 turns, `"rival_trace"` footprints in `Ecology`).
  - **T4.1:** [src/sim/echoes.gd](../src/sim/echoes.gd) (pure Morgue parser + floor-budget-capped echo builder, `World.spawn_echo_from_morgue()`).
  - **T4.3:** `World.player_burn_oath()` (once-per-run `<= 35%` HP escape breaking active contract or `-2` max-HP scar + persistent patrolling `auditor_hunter`).
  - **Tests:** [tests/test_tier3_4_systems.gd](../tests/test_tier3_4_systems.gd) (`4/4`, `39` checks) + `test_save::test_v14_save_migrates_to_v15` (`19/19`, `127` checks).
- **Last verified (local, Linux, 2026-12-20):**
  - `./tools/verify.sh` (with `user://` backup & automatic restore): **`292 tests, 292 passed, 0 failed, 6,850 checks, 287.0s`**, 0 engine errors (`test_soak` `119.0s` vs `167.6s` pre-Dijkstra optimization = **`−29.0%`**); `ui_smoke.gd` `39/39` × 3 viewports (`1280x720`, `2340x1080`, `720x1280`); `ui_rc2_adversarial.gd` `40/40` × 2 viewports (`1280x720`, `720x1280`).
- **Next:** Push local commits (`837c9ab`..`HEAD`) to `origin/main` when authorized by owner (replaces non-compiling `8542215`). Optional UI polish: replay viewer overlay, covenant/curse-bargain shrine menu, mod toggle UI, opt-in echo toggle, and oath-burn button/confirm modal.
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` after `964c3c0` + T4.4 — committed as `6a0f861`)

- **Latest committed base:** `964c3c0` (**T4.2** bounded causal artifact biography, optional `"bio"` save key). Prior local commits: `039f30a` (**T3.4** safe `user://mods/` pack loader + `tools/validate_mod.gd`), `2827bbf` (**T3.1** `Replay` + CLI verifier + **T2.1** Dijkstra AI `-20.5%` wall-clock), `837c9ab` (repaired **T2.2–T2.4** + **T2.5** conduct seals; `280/280` tests, `6,738` checks, `ui_smoke` `39/39` × 3, `ui_rc2_adversarial` `40/40` × 2).
- **T4.4 — "Witness the Labyrinth" post-death epilogue (`SAVE_VERSION := 14` unchanged):**
  - `src/sim/world.gd`: `World.witness_epilogue(max_turns := 15)` clones the dead `World`, reveals the floor, and advances ticking traps/emitters, monster statuses, and patrol steps silently (strictly immutable original `World`, `Rng`, `Morgue`, `Codex`).
  - `src/ui/main.gd`: renders `"Aftermath (15 turns later)"` panel on death in `_show_end()`.
  - `tests/test_epilogue.gd`: `1/1` (`8` checks).
- **Next:** **Push `main`** (`837c9ab`..`HEAD`) when authorized by owner to replace non-compiling `8542215` on `origin/main`. Remaining major features: **T3.2** (conduct-driven patron covenants & curse-lock bargains, `SAVE_VERSION := 15`), **T3.3** (coarse-tick autonomous rival delvers), **T4.1** (Fallen Exile echoes), and **T4.3** (oath-burning escape & auditor-hunter).
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` after `039f30a` + T4.2 — committed as `964c3c0`)

- **Latest committed base:** `039f30a` (**T3.4** safe `user://mods/` pack loader, `Morgue` mod flag, `tools/validate_mod.gd`). Prior local commits: `2827bbf` (**T3.1** `Replay` + CLI verifier + **T2.1** Dijkstra AI `-20.5%` wall-clock) and `837c9ab` (repaired **T2.2–T2.4** + **T2.5** conduct seals; `280/280` tests, `6,738` checks, `ui_smoke` `39/39` × 3, `ui_rc2_adversarial` `40/40` × 2).
- **T4.2 — Causal mythic artifact biography (`SAVE_VERSION := 14` unchanged):**
  - `src/sim/item.gd`: `MAX_BIO := 5`, `bio`, `record_bio()`, optional `"bio"` save key omitted when empty.
  - `src/sim/world.gd`: records boss/guardian kills, curse unbinding, and new Sphere entries on notable gear (`rare`/`artifact`/`relic`), zero RNG/power.
  - `src/ui/explain.gd` & `src/ui/main.gd`: surfaces provenance only when identified.
  - `tests/test_artifact_bio.gd`: `2/2` (`18` checks).
- **Next:** **Push `main`** (`837c9ab`..`HEAD`) when authorized by owner to replace non-compiling `8542215` on `origin/main`. Next feature candidates: **T3.2** (conduct-driven patron covenants & curse-lock bargains, `SAVE_VERSION := 15`) or **T3.3** (coarse-tick autonomous rival delvers).
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` after `2827bbf` + T3.4 — committed as `039f30a`)

- **Latest committed base:** `2827bbf` (**T3.1** deterministic `Replay` + CLI verifier + **T2.1** Dijkstra AI optimization `-20.5%` wall-clock on identical `test_soak` outcomes). Prior commit `837c9ab` repaired **T2.2–T2.4** and added **T2.5** conduct seals (`280/280` tests, `6,738` checks, `ui_smoke` `39/39` × 3, `ui_rc2_adversarial` `40/40` × 2).
- **T3.4 — Declarative `user://mods/` pack loader & headless validator CLI (`SAVE_VERSION := 14` unchanged):**
  - `src/content/content_db.gd`: `USER_MODS_DIR`, `discover_packs()`, `load_default_safe()` (quarantines invalid packs without corrupting core), `is_modded()`, `mod_fingerprint()`.
  - `src/sim/morgue.gd`: flags modded runs in Morgue header (`Mods: <names> (<mod_fp>)`).
  - `tools/validate_mod.gd`: standalone headless validator CLI.
  - `tests/test_mods.gd`: `2/2` (`14` checks).
- **Next:** **T3.2** conduct-driven patron covenants & opt-in curse-lock bargains (`SAVE_VERSION := 15`, with `v14 → v15` migration + `SaveCheck` tests) or **T3.3** coarse-tick autonomous rival delvers. Note: `origin/main` is still behind local `837c9ab` + `2827bbf` (+ this commit) until pushed by owner.
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` after `837c9ab` + T3.1 & Dijkstra optimization — committed as `2827bbf`)

- **Latest committed base:** `837c9ab` (repaired **T2.2–T2.4** from broken commits `de41172`/`c5e2c70`/`8542215`, added **T2.5** conduct mastery seals, removed stray file `0`; verified `280/280` tests, `6,738` checks, 3-viewport `ui_smoke` `39/39`, 2-viewport `ui_rc2_adversarial` `40/40`).
- **T3.1 — Deterministic command-log recorder & headless CLI verifier (`SAVE_VERSION := 14` unchanged):**
  - Added pure [src/sim/replay.gd](../src/sim/replay.gd), CLI verifier [tools/replay_verify.gd](../tools/replay_verify.gd), and [tests/test_replay.gd](../tests/test_replay.gd) (`2/2`, `28` checks, bit-identical SHA-256 across 5 seeds).
- **T2.1 Dijkstra AI optimization (zero behavior change):**
  - Added `Pathing.local_weighted_distance_map()`, reused bucket arrays via `clear()`, reused cached `player_distance_map()` in `_ai_flee_step()`, and replaced per-edge `m.actor_at()` linear scans with `O(1)` occupancy dictionaries in `_ai_flee_step()` and `_ai_hazard_avoiding_step()`.
  - `test_soak` outcome remained bit-identical (`8 won, 39 died, 1 timed out, mean final depth 4.19`), runtime dropped **`167.6s → 133.2s` (−20.5% wall-clock)**. `test_ai`: `7/7` (`193` checks).
- **Next:** **T3.2** conduct-driven patron covenants & opt-in curse-lock bargains (`SAVE_VERSION := 15`, with `v14 → v15` migration + `SaveCheck` tests), or **T3.4** declarative `user://mods/` pack loader & validator CLI (no `SAVE_VERSION` bump).
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` at `8542215` + local repairs for T2.2–T2.4 and T2.5 — committed as `837c9ab`)

- **Commits `de41172` (T2.2), `c5e2c70` (T2.3), and `8542215` (T2.4) did not compile** despite claiming "All 275 headless tests pass (575 checks)". Fixed forward locally on top of `8542215` (keeping `World.SAVE_VERSION := 14`; do **not** push without owner authorization):
  - **T2.2:** `World.affix_memory` (rebuilt in `from_dict()` from identified items), pure-observer `Assist.is_inferior_duplicate()` (strict numeric downgrade preserving unidentified gear and qualitative advantages), `[low]` Pack tag and `"Inferior ..."` inspect title.
  - **T2.3:** `World._tick_delayed_traps()` advances armed `delayed_turns` traps and `link_id`-coupled `"emitter"` features (with optional `radius`), damaging only actual tile occupants (never the player after stepping away). `Assist.avoid_set()` treats ticking traps/emitters as hazards; `Ecology` renders `"emitter"` features.
  - **T2.4:** `RoomArchetypes._stamp_room()` accepts optional `floor_def`; `"ambush_choke"` adapts to `water`, `sanctuary`, `iron_grate`, or `standard` wall pillars with zero event/node calls.
  - **T2.5:** `Morgue.conduct_seals(w)` surfaces `Seal: Untouched` / `Unmended` / `Steel Only` on victory (`Held:` on death) in both `Morgue.format()` and `Main._show_end()`.
  - **Tests:** Added [tests/test_tier2_systems.gd](../tests/test_tier2_systems.gd) (4 tests, 35 checks).
- **Last verified (local, Linux, 2026-12-20):**
  - `./tools/verify.sh` (with `user://` backup & automatic restore): **`280 tests, 280 passed, 0 failed, 6,738 checks, 376.0s`**, 0 engine errors; `ui_smoke.gd` `39/39` × 3 viewports (`1280x720`, `2340x1080`, `720x1280`); `ui_rc2_adversarial.gd` `40/40` × 2 viewports (`1280x720`, `720x1280`).
  - *Perf observation:* `test_soak` runtime increased from `52.6s` (pre-T2.1) to `153.5s` (post-T2.1 weighted Dijkstra AI). Worth profiling before adding T3.3 offscreen rivals.
- **Docs synced:** `CHANGELOG.md` (removed triple-duplicated & inaccurate entries), `ROADMAP.md` (T2.2–T2.5 done, T3.1 next), `ARCHITECTURE.md` (T2.2–T2.5 notes), `docs/RESEARCH_ROADMAP.md`, `docs/HANDOFF.md`.
- **Next:** **T3.1** deterministic command-log recorder & omniscience replay viewer (or profile T2.1 Dijkstra AI hot path first), then **T3.2** conduct-driven patron covenants (`SAVE_VERSION := 15`).
- **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, `main` at `5d1a6b1` + local repairs & T1.4/T1.5/T2.1 — committed as `3a83090`)

- **`5d1a6b1` did not compile** despite claiming "All 275 tests pass". Fix-forwarded locally (do **not** push without owner authorization):
  - Parse repairs: space-indented conduct assignments in `World.new_run`, missing `const` on `Telemetry.CONDUCT_CATEGORIES`, broken/unindented conduct block in `Main._show_end`.
  - `src/sim/world.gd`: deleted the broken AI insert mid-`_monster_turn` (it ended in an unconditional `return COST_WAIT`, so awake monsters never acted); declared the conduct flags and gave them real clearing hooks (damage taken in `apply_damage`; action healing caught in `_finish_player_action` via the `_hp_before_action`/`_maxhp_before_action` snapshot refreshed after `_natural_regen`; talents / projectiles / scrolls / ranged shots break `melee_only`).
  - `src/sim/telemetry.gd`: `_conduct_summary()` reads the observed run through `Telemetry._world` (set by every `on_*` event); removed the dead duplicate `to_dict()` return, the stray `pass`, and the unused `w.player` read.
- **T1.4:** tactical AutoPlayer gains `fade_to_ash` (low HP, not veiled) and `crippling_shot` (chilled foe) via a `target_has_status` helper — `tests/auto_player.gd`.
- **T1.5 conduct ledger — `World.SAVE_VERSION := 14`:** `conduct` root record (`no_damage`/`no_healing`/`melee_only`), `v13 → v14` migration loads legacy runs untracked (`false`, so no old run claims a conduct it never had), `SaveCheck.problems()` rejects a non-object `conduct`, end screen shows the Conduct section. New `tests/test_save.gd::test_v13_save_migrates_to_v14`; `test_m7_difficulty`/`test_m9_polish` version assertions updated to 14.
- **T2.1 weighted hazard-aware AI:** `Pathing.weighted_distance_map()` (bounded Dijkstra, `0..7` per-tile penalties, deterministic `DIRS_8`, optional parents) + `FloorMap.pos_of()`; `World._monster_ai_goal()` scores `GOAL_ATTACK/FLEE/FLANK/PROTECT/KITE` (strict `>` keeps the lowest index, so `attack` wins ties) and `_ai_goal_step()` runs `_ai_flee_step` (score `4 × distance_from_player − escape_cost`), `_ai_hazard_avoiding_step` (protect detours; cinder-born `ASH_EMBER` immunity and full `Combat.mitigate` resist pay 0), `_ai_kite_step` (holds band, `projectile_trace` line of fire), `_ai_flank_step` (only the non-closest pack member circles). Every branch falls through to the original attack/chase logic when it has no useful step.
- **Docs synced:** `CHANGELOG.md` (replaces the false test claims), `ARCHITECTURE.md` (new Save v14 section), `ROADMAP.md` (T1.4/T1.5/T2.1 done, T2.2 next), `docs/RESEARCH_ROADMAP.md` (T1.4/T2.1 implemented, T2.5 partially, T3.2 bumped to save 15), `docs/KNOWN_ISSUES.md`.
- **Next:** **T2.2** run-level affix property memory & inferior-dupe tagging; **T2.3** separated pressure-plate triggers & delayed emitters; **T2.4** terrain-adaptive chokepoint rooms with anti-cheese levers; **T2.5** mastery seals on the T1.5 conduct ledger; Tier 3+ per RESEARCH_ROADMAP.md. Run `./tools/verify.sh` before any release-sized claim; commit locally once tests are green, push only with owner go-ahead.
- **Last verified (local, Linux, 2026-12-20, after all repairs):** `./tools/test.sh` → `276 tests, 276 passed, 0 failed, 6,703 checks, 416.7s`, no engine errors (the +1 test is `test_v13_save_migrates_to_v14`; the earlier run's `Array[Dictionary].has(String)` errors from `target_has_status` and the exit-time `World ↔ Telemetry` RefCounted leak are both fixed — the back-reference is now a `WeakRef`).
- **Still `NOT_RUN`:** this session's full `tools/verify.sh` (UI smoke, exports, soak beyond the in-suite `test_soak`), Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-20, T1-M1 complete, `e774f1a` + local — later committed as `5d1a6b1`)

- **Milestone T1-M1 (Research-Driven Readability, Lifelines & Onboarding PCG — local, verified):**
  - Translated the 67-page roguelike design dossier into [docs/RESEARCH_ROADMAP.md](RESEARCH_ROADMAP.md) (Phase 1 code audit, Phase 2 10-axis matrix, Phase 3 Tiers 1–4 roadmap).
  - Implemented **T1.1** (ranged & qualitative `Assist.compare_item()` without `+/-` badge pollution, zero-leak unidentified known-base preview, live formula-driven `Explain` tooltips, synced `CONTENT_SCHEMA.md` & `DESIGN.md`), **T1.2** (pure-observer zero-spoiler `Morgue.unused_lifelines()` + death-screen panel), and **T1.3** (pre-revealed Depth-1 traps + distance-weighted `DungeonGen._room_loot_raffle()`).
  - Phase 5 foundation docs added/synced: [CHANGELOG.md](../CHANGELOG.md), [docs/KNOWN_ISSUES.md](KNOWN_ISSUES.md), [ARCHITECTURE.md](../ARCHITECTURE.md), [ROADMAP.md](../ROADMAP.md), [balance/CHANGES.md](../balance/CHANGES.md).
  - **Save version:** `World.SAVE_VERSION := 13` (unchanged by T1-M1; `v1 → v13` migration intact).
  - **Last verified (local, Linux, 2026-12-20):**
    - `./tools/verify.sh` (with `user://` backup & restore): `275/275` headless tests (`6,668` checks, `143.2s`, 0 engine errors); `ui_smoke.gd` `39/39` × 3 viewports (`1280x720`, `2340x1080`, `720x1280`); `ui_rc2_adversarial.gd` `40/40` × 2 viewports (`1280x720`, `720x1280`).
    - `tools/m8_smoke.gd`: `4/4` combinations passed, RNG invariant (`5134041588718268456`).
    - `tools/m8_perf_bench.gd`: `turn_mean_ms=2.482`, `turn_p95_ms=11.146`, `save_bytes=50979`, `save_ms=3.17`, `load_ms=5.69`, `valid_reload=true`, `peak_static_mem_mb=88.67`.
    - `tools/soak.gd -- --seeds=1 --salt=t1_dev_check --tactical`: `16/64` wins (`25%`), `2` timeouts, mean `1,118` turns (`117.6s`); see `balance/CHANGES.md` §9.
  - Conduct flags `no_damage`/`no_healing` tracked in soak (observable via telemetry counters).
  - **Next:** **T1.5** conduct tracking & mastery seals; **T2.1** weighted multi-goal Dijkstra AI; Tier 2 **T2.2–T2.5** remaining per RESEARCH_ROADMAP.md
  - **Still `NOT_RUN`:** Windows runtime, Web IndexedDB persistence & real-browser audio retest, physical Android re-test, Android release signing, and structured human playtesting (`docs/PLAYTEST.md`).

## Historical state (2026-12-18, `main` at `1e8d488`, after `v1.0.0-rc.3`)

- **Released:** `v1.0.0-rc.3` is the latest GitHub Pre-Release (tag at `5035533`), with Linux, Windows, Web and Android debug packages plus `SHA256SUMS.txt`. `main` has **14 commits after the `v1.0.0-rc.3` tag**: the full-floor Dungeon Map, the sim-audit parity fixes, the difficulty pass, and the UX clarity / web-audio pass. The version string is still `1.0.0-rc.3`; no newer tag or release exists.
- **Live web build:** GitHub Pages (https://sophiashadow.github.io/Abyssal-Sovereign/) deploys from `main`, so it includes the post-`rc.3` commits.
- **CI:** GitHub Actions CI (`.github/workflows/ci.yml`) has been active since 2026-12-17 and runs on pushes and pull requests to `main`. Earlier "There is no CI" notes below are historical records from M6.10 and M7.
- **Save version:** `World.SAVE_VERSION := 12`.
- **Next gate:** External Playtest & Final `v1.0.0` Release Gate (open; see `ROADMAP.md` and `docs/RELEASE_CHECKLIST.md`). Still open: structured human playtesting (`docs/PLAYTEST.md`), Windows runtime, Web IndexedDB persistence, physical Android re-test, Android release signing, and the audible web-audio retest on the reporting player's device.
- **Web audio silence (2026-12-18):** the live GitHub Pages build was silent even after the gesture-restart fix. Root cause: on single-threaded Godot 4.7.2 web exports, the runtime `AudioServer.add_bus()` calls in `AudioManager.ensure_buses()` disconnect Master from the browser `AudioDestinationNode` (Godot issue #119026; fix is milestoned for 4.8). Fix on local branch `hygiene-ci-doc-sync` (not pushed): `default_bus_layout.tres` declares `Master`, `Music`, `Ambience`, `Combat`, `Interface` and `Narrative` at startup, so `ensure_buses()` finds every bus and no longer calls `add_bus()` (kept only as a fallback); the web first-gesture unlock also accepts `InputEventScreenTouch`; `tools/web_audio_smoke.py` now requires a non-zero output level (AnalyserNode RMS/peak) after a desktop click and a mobile tap, and fails if Master is disconnected from the destination; `tests/test_web_audio_buses.gd` covers the layout. Local headless-Chrome measurement of the fixed export showed non-zero output; audible playback on a real browser/device, and the reporting player's retest, remain `NOT_RUN` until the fix is deployed and Lux tests it.
- **Owner Canon Sign-Off:** completed 2026-12-18 (`docs/OWNER_CANON_LEDGER.md`); Legal, Distribution & Release authorization remains open.
- The sections below are kept as the milestone-by-milestone record.

## Historical state as of 2026-11-27 (`v1.0.0-rc.2` complete locally on `main`; `v1.0.0-rc.1` published on GitHub)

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
- **NOT_RUN:** Windows runtime execution, Web browser `user://` IndexedDB persistence check, physical Android device install/playtest (no `adb` device connected), release-signed Android APK (no owner keystore outside repo), and M5.2–M6.10 human playtesting. There is no CI. *(Historical, as of M6.10: GitHub Actions CI has been active since 2026-12-17.)*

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
- **NOT_RUN:** human playtest, Windows runtime, Web persistence, physical Android install, release-signed APK, CI (none exists). *(Historical, as of M7: GitHub Actions CI has been active since 2026-12-17.)*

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

## Historical assignment: Milestone 8 — The Incarnation Pass (completed 2026-11-27; current next gate is External Playtest & Final `v1.0.0`, see Current state above)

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

### Difficulty Pass — Enemy Intelligence & Encounter Composition (2026-12-17, complete; committed and merged to `main` on owner instruction, release builds refreshed)

- **State at start:** working tree already held an uncommitted AI draft (`src/sim/world.gd`, `tests/test_bestiary.gd`: boss phase 2, adaptive ward, ranged LOS sidestep, support prioritisation, elite second specials). Preserved and audited rather than discarded; this pass was then committed and merged to `main` on owner instruction (2026-12-17), with release builds refreshed and local installs synced. No new tag/GitHub release was created.
- **Audit:** specials fired on flat coin flips regardless of player state; kite retreats ignored firing lanes; ranged foes walked at the player when blocked by a pillar; support healed first-in-list allies; same-room squads were independent picks; elites were flat 1/2 with no D7 step; bosses had no phases. Spine is depths 1-7 only (no D8/D9 floors exist).
- **Implemented (`src/sim/world.gd`, `src/gen/dungeon_gen.gd`):** fixed draft bug (`_player_is_turtling`: `wait_turn == turns`, not `turns - 1`); phase 2 + adaptive ward gated to depth >= 3 named bosses (ward capped at 2 adaptations / 75%, logged, resets on type switch) so the D2 Vault Enumerator spike is not amplified; LOS-weighted kite retreats; ranged sidestep-to-LOS kept; fast/pounce/ambush foes flank on equal-distance ties; support picks neediest ally (boss > elite > injured) and cleanses one negative status; cinder/grave-chill combos prioritised; exploit +1 restricted to elite/unique/speed>=115; role-complementary squads from D3 (`World._monster_roles()` + `DungeonGen._squad_pick`, weights/counts preserved, no schema change); elite ramp 1/2/3 at D2-D3/D4-D6/D7. Serpent's Recurver untouched. No save-shape change.
- **Evidence (bot play, Exile, 128 runs = 64 pairs x baseline/specialist, dev salt `diffpass_dev`):** HEAD 63.3% wins (Enumerator deaths 6) -> untuned draft 44.5% (14) -> this pass 49.2% (7), specialist 53.1%. Held-out confirmation on claimed salt `diffpass_validation` (now spent in `balance/validation_ledger.txt`; nothing tuned on it): 46.1%, Enumerator 5, largest cluster D3 Choir Cantor Prime (11) — flagged for human playtest, not re-tuned. Summaries: `balance/diffpass_{head,before,after2,validation}_summary.md`; full record `balance/CHANGES.md` section 7 and the DESIGN.md difficulty-pass table.
- **Verified:** targeted `test_bestiary` 7/7, `test_dungeon` 6/6, `test_ai` 7/7, `test_save` 16/16, `test_m7_difficulty` 13/13; full `tools/test.sh` **250 tests, 250 passed, 5317 checks, 266.1s**, 0 engine errors. UI smoke / exports / human playtest NOT_RUN in this pass.
- **Next:** human playtest of D3 Cantor Prime and D5 Iron Auditor pressure (validation clusters); consider explorer/narrative policy soak on a fresh dev salt before any further tuning.
- **Merge & builds (2026-12-17, owner-instructed):** committed as `5c85065` on branch `difficulty-pass`, merged `--no-ff` to `main` as `cc5a5d7` and pushed to `origin/main`. `tools/verify.sh --exports`: exit 0 (250/250 tests, UI smokes 39/39 x3 viewports and adversarial 40/40 x2, platform exports, Linux export smoke OK, APK hygiene OK; first attempt hit a flaky portrait UI-smoke failure — steps 9/31 — that passed on rerun and in the full verify). `tools/package_rc.sh`: exit 0, all SHA256SUMS verified (linux tarball `56119b52...`, windows zip `8461cff6...`, web zip `3c6b85ab...`, android apk `9f081410...`); version string remains `v1.0.0-rc.3`, no new tag/GitHub release. Local installs synced: `~/.local/opt/abyssal-sovereign/` (tarball `install.sh`) and `~/Applications/abyssal-sovereign/`; binary SHA-256 parity `c239f5bb...` across build and both installs; installed binary launch `--quit-after 30` exit 0. Windows/Web/Android runtime execution NOT_RUN (builds + hygiene only).

### UX Clarity Pass — Misses, Blocking & Web Audio (2026-12-18, complete; merged to `main` on owner instruction)

- **Report:** a GitHub Pages player could not tell why attacks missed, expected a shield/block action and found none, and heard no sound at all on web.
- **Misses (`src/sim/combat.gd`, `src/sim/world.gd`, `src/sim/hints.gd`):** `Combat.resolve*` results now carry the rolled `chance`; every miss log line appends it (`(72% to hit)`, `(38% to hit you)` for enemy misses) with no extra RNG. Once-only `miss` hint after the player's first miss explains 70 + 5x(Accuracy-Evasion), the ranged distance penalty, sneak auto-hits, and inspect. Transient `World.player_missed_once` (not saved).
- **Blocking, Tier A (`src/sim/hints.gd`, `src/ui/main.gd`, `content/core/classes.json`):** no shield slot/mechanic added (slots remain weapon/ranged/armor/amulet; armor is passive). Controls overlay gained a Blocking = Braced entry (Braced: +3 Defense, +1 Evasion, +15% physical resist, 5 turns; Shield Brace / Iron Posture; pill already showed turns left). Once-only `brace` hint when armor is equipped; Fallen Knight / Bastion Warden creation blurbs name their brace talent.
- **Web audio (`src/ui/audio_manager.gd`, `src/ui/main.gd`, `tools/web_audio_smoke.py`):** diagnosed in headless Chrome against the served export (temporary prints, since removed): driver is `AudioWorklet` (the Dummy-gate hypothesis was wrong), settings default enabled/0.85, streams load and Godot reports `playing=true`, but the AudioContext starts `suspended` and the title deck begins before unlock — pre-unlock sources can stay silent. Fix: on web, the first click/keypress restarts the active music/ambience decks (`AudioManager._input` + `_restart_decks`, seek-preserving); title screen on web notes sound starts after the first gesture. `tools/web_audio_smoke.py` (fresh Chrome profile every run — reused profiles serve stale service-worker cache and produced false negatives during diagnosis) asserts boot + `suspended -> running` on click + no page exceptions; PASS on the packaged build. Audible output on real hardware still needs the reporting player's retest (headless Chrome has no audible device); ask for browser/OS in the report.
- **Verified:** targeted `test_m7_hints` 7/7, `test_combat` 12/12, `test_m8_audio` 3/3, `test_content` 7/7; full `tools/test.sh` **253 tests, 253 passed, 5327 checks**; `tools/verify.sh --exports` exit 0; `tools/package_rc.sh` exit 0 (SHA256SUMS OK, version still `v1.0.0-rc.3`, no new tag/release); web smoke PASS. Windows/Android runtime NOT_RUN.
- **Merge & live check (2026-12-18):** committed `17a7e0e` on `ux-web-audio-pass`, merged `--no-ff` as `962be08`, pushed; Pages workflow run succeeded and the **live** build was verified in headless Chrome (fresh profile): boots clean, AudioContext `suspended -> running` on first click, no page exceptions. Local installs re-synced (binary SHA-256 `7890bdfd...` parity across build, `~/.local/opt`, `~/Applications`; release SHA256SUMS `a49200d4` linux / `7882b30f` windows / `d58b9584` web / `790a263c` android). Audible playback on the reporting player's browser/device remains the open retest item — ask for browser/OS if it persists.

### Control Scaling Pass — Phone & Touch Ergonomics (2026-12-19, uncommitted locally on `main`)

- **Problem:** No independent `control_scale` setting existed, and portrait/landscape touch controls were hard-clamped small (`52px`/`54px` D-pad, `42px`/`44px` action buttons, `40px` quick bar), making thumb controls tiny on phones (especially with Godot `canvas_items` + `expand` scaling).
- **Changed (`src/ui/game_settings.gd`, `src/ui/main.gd`, `src/ui/explain.gd`):**
  - Added `GameSettings.CONTROL_SCALES` (`[0.85, 1.0, 1.15, 1.3, 1.5, 1.75]`), `control_scale_index` (defaults to `1.0×` desktop, `1.3×` on `OS.has_feature("mobile")`), `control_scale()`, and `[display]` persistence + clamping.
  - Added `"Control size"` stepper under **Settings → Display** with tooltip explanation in `Explain.setting("control_scale")`.
  - Scaled quick bar, portrait dock (D-pad, action grid height/columns, font size, `Stats` button, collapsible Stats drawer offset), landscape touch sidebar (`side_w`, D-pad, action grid, font size, `Stats` button), and `_stepper()` `−`/`+` buttons by `control_scale()`, while clamping cleanly against usable viewport width and height so nothing overflows on narrow/short screens.
- **Verified (local Linux, Godot `4.7.2.stable`, `GL Compatibility`, `DISPLAY=:0`):**
  - `tests/run_tests.gd`: **`254 tests, 254 passed, 0 failed, 5331 checks, 234.3s`** (new `test_m7_settings::test_control_scale_clamps_and_persists`).
  - `tools/ui_rc2_adversarial.gd`: `40 steps, 0 failures` at `480x800`, `720x1280`, `1280x720`, and `2340x1080` (now asserts `up_b.size.x >= 44.0` at max `control_scale`).
  - `tools/ui_smoke.gd`: `39 steps, 0 failures` at `720x1280` and `1280x720`.
  - **NOT_RUN:** physical Android/phone install, platform exports, and commit/push.

## Do not

- Modify FALSE LIGHT, Sovereign-Ops or any other repository. FALSE LIGHT documents are read-only sources.
- Push to a new branch, merge, publish or release without the owner's explicit authorization for that action.
- Add credentials, keystores, personal or biographical information, or persona and voice documents.
- Settle what the lore sources leave ambiguous, or tune balance against the held-out salt.
- Report a build, test or device result that did not run.
