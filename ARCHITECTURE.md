# Architecture

## Layers

```
content/core/*.json        data: species, classes, talents, contracts, items, monsters, statuses, floors
src/core/                  Rng (seeded, saveable), Dice, Grid helpers
src/content/               ContentSchema (field rules), ContentDB (load, validate, look up)
src/gen/                   DungeonGen: pure function (floor def, seed) -> FloorMap + spawn plan
src/sim/                   World, Actor, Item, Affixes, ItemSets, Ecology, FloorMap, Tiles, Traits, Masks, Fov, Pathing, Combat, Cosmology, Assist, Morgue, Codex, Telemetry
src/persistence/           SaveIO (atomic file), SaveCheck (structural validation)
src/ui/                    main.gd (screens, input, autosave), MapView, Palette, GameSettings, AssetRegistry, AudioManager, VfxLayer, NarrativeFrames
tests/                     headless suite, helpers, AutoPlayer bot
tools/                     test.sh, verify.sh, export.sh, package_rc.sh, soak.gd (balance), m8_perf_bench.gd, ui_smoke.gd, ui_rc2_adversarial.gd, gen_sprites.py, gen_audio.py
```

Dependencies point one way, down the list. Nothing in `src/sim`, `src/gen`, `src/content` or `src/core` touches a Node, input or rendering. All of it is `RefCounted`. This is why the whole game runs headless in tests and the bot uses the same `World` API as the UI.

**World is the only API the UI calls.** `player_move`, `player_wait`, `player_pickup`, `player_drop`, `player_use`, `player_unequip`, `player_work_relic`, `player_transmute_relic`, `player_switch_mask`, `player_stairs`, `player_descend_gate`, `player_rest`, plus read-only queries (`describe_at`, `visible_hostiles`, `current_floor`, `needs_gate_to_descend`, `named_loss`, `victory_kind`). An action returns `true` when it spent time. The world then runs monsters until the player's turn comes round again.

## Determinism

- **Run RNG.** One `Rng` per run, seeded from `Rng.derive(run_seed, "play")`. Its state is saved, so a resumed run continues the same random stream. This is tested: a run saved and resumed midway serializes byte-identically to one played straight through (`tests/test_save.gd`).
- **Floor generation.** Each floor is seeded independently with `Rng.derive(run_seed, "floor:N")`, so the floor layout doesn't depend on what you did before arriving. (Monster spawn timing uses the run RNG.)
- **Seed derivation.** `Rng.derive` is FNV-1a over the seed and a salt. It has a golden-value test, so a refactor can't silently change every seed.
- **Iteration order.** No gameplay depends on Dictionary iteration over unordered keys, wall-clock time or frame timing.

## Content

JSON packs are validated against `ContentSchema` at load. The validator reports every error in one pass, each naming its file, entry and field. Ids are stable, and saves refer to content by id. A save records a content fingerprint and warns, without refusing, when the content has changed. Behaviour that needs code is a **trait**, named in content and implemented in `Traits`/`Combat`/`World`. A typo in a trait name is a validation error. See [docs/CONTENT_SCHEMA.md](docs/CONTENT_SCHEMA.md).

## Saves

- **Format.** `user://run.save.json`, holding a `save_version` (currently 15; v1–v15 saves migrate automatically), run state, all visited floors, and the log. Terrain and exploration are base64 byte arrays.
- **Writes are atomic:** the save goes to `.tmp`, then is renamed.
- **Loading.**
  1. Parse the JSON.
  2. Check the version.
  3. `SaveCheck` validates the structure, including content references.
  4. Only then build. A bad save gives readable errors and never a half-built world. The UI offers to discard it but never deletes it unasked.
- **Permadeath.** The save is deleted on death or victory.
- **Autosave triggers:** run start, floor change, every 20 turns, app pause, focus loss and window close.
- **Version changes.** A future `save_version` bump must ship a migration function and a test that loads a stored v1 fixture.

## Decisions

- **D1: Godot 4.7.2, GL Compatibility renderer.** This renderer gives the widest Android/Web coverage, and the game needs no 3D. The pin is recorded in `project.godot`. Upgrading means re-running the full suite and the UI smoke.
- **D2: typed GDScript only.** No C#, so Web export and Android stay simple and there is no .NET runtime.
- **D3: time-based scheduler**, not energy ticks. Speed is easy to read, and the player's tie-win is explicit and tested.
- **D4: glyph rendering via `draw_string` with the engine's default font.** No art pipeline was needed for M1, and the cells scale freely. A tileset can replace `MapView._draw` without touching the sim.
- **D5: UI built in code**, not in `.tscn` layouts. Text and tile scaling apply uniformly, and screens are rebuilt on settings change.
- **D6: generation produces a spawn plan; World instantiates it.** This keeps the generator pure and testable on its own.
- **D7: one save slot, deleted on death.** Permadeath is enforced by data, not by trust.
- **D8: tests are plain GDScript** with a 60-line runner, with no addon dependency. The runner fails on any engine error in the log as well as on assertions.

## Platform notes

- **Linux:** run from source with Godot 4.7.2 or exported via `tools/export.sh linux` (`build/linux/abyssal-sovereign.x86_64` verified launching cleanly).
- **Android:** full sensor orientation (`window/handheld/orientation=4`, supporting portrait and landscape via dynamic `_on_viewport_resized()` rebuilds) is set, and `import_etc2_astc` is enabled in `project.godot`. Touch controls default on for touch devices. The back button opens the menu and closes overlays. Autosave on pause covers process kills. Debug APK builds via `tools/export.sh android` and `tools/package_rc.sh` (`build/release/abyssal-sovereign-v1.0.0-rc.2-android-debug.apk`); physical device testing and release signing remain `NOT_RUN`.
- **Windows / Web:** no platform-specific code. Exported via `tools/export.sh windows web` (`build/windows/abyssal-sovereign.exe` and `build/web/index.html`). On Web, Quit is hidden, and `user://` maps to IndexedDB (browser runtime/persistence `NOT_RUN`; Windows runtime `NOT_RUN`).

## M5.1 Additions (Character Development)

- **Content:** `content/core/talents.json` (validated under `Schema.KINDS` `"talents"`) and `classes.resource` (`stamina`, `resonance`, `poise`); `statuses.json` adds `sundered`, `braced`, `apostate_focus`, `veiled`, `bleeding`; `traits.gd` adds `adaptable`.
- **Save schema:** `World.SAVE_VERSION := 4` with deterministic migration `v1 -> v2 -> v3 -> v4` adding `stat_points`, `talent_points`, `resource`, `talents`, and `cooldowns` to serialized actors (`SaveCheck.ACTOR_KEYS` updated).
- **World APIs:** `player_spend_stat(stat_name)`, `can_learn_talent(talent_id)`, `player_learn_talent(talent_id)`, `learned_active_talents()`, `nearest_visible_hostile(max_range)`, and `player_use_talent(talent_id)`.
- **UI:** `src/ui/main.gd` exposes `Build` (`c`, attribute allocation + 3 talent trees) and `Act` (`a` / `1`–`6`, active abilities) overlays plus class resource and unspent point counters in the HUD.

## M5.2 Additions (Combat Depth)

- **Core & Content:** `Grid.line(a, b)` Bresenham trace; `ContentSchema.DAMAGE_TYPES` (`physical`, `fire`, `cold`, `radiant`, `void`); `resists` field type checked in `ContentDB`; `ranged`, `projectile`, and `scroll` items plus elite/boss fields (`monsters.specials`, `ranged_damage`, `floors.boss`) in `content/core/*.json`.
- **Save schema:** `World.SAVE_VERSION := 5` with deterministic migration `v1 -> v2 -> v3 -> v4 -> v5` adding `resists`, `specials`, and `elite` to actors (`SaveCheck.ACTOR_KEYS` updated).
- **World & Combat APIs:** `Combat.mitigate`, `Combat.ranged_hit_chance`, `Combat.resolve_ranged`; `World.projectile_trace`, `World.player_fire`, `World.player_use_at`, `World.player_use_talent(tid, target_pos)`.
- **Targeting UI:** `MapView.aim_path` trajectory overlay and `Main` Aim Mode (`f` / `Fire`, `Throw`, `Cast`, `Tab` target cycling, tile tap confirmation).

## M5.3 Additions (Equipment & Discovery)

- **Core & Sim modules:** `src/sim/affixes.gd` (`Affixes`: prefixes, suffixes, `BUC`, run-shuffled aliases) and `src/sim/item_sets.gd` (`ItemSets`: 2pc/3pc set aggregation and Mask risk cap bonus); extended `Item` (`src/sim/item.gd`) with per-instance `rarity`, `affixes`, `buc`, `identified`, `mods`, `resists`, `bonus_damage_type`, `bonus_status`.
- **Save schema:** `World.SAVE_VERSION := 6` with deterministic migration `v1 -> ... -> v5 -> v6` adding root `id_known`, `id_aliases`, `uniques`, plus extended item fields (`rar`, `aff`, `buc`, `idn`, `mods`, `res`, `dt`, `st`) validated by `SaveCheck`.
- **World APIs:** `World.item_name`, `World.is_item_identified`, `World.identify_item`, `World.identify_pack`, `World.unbind_curses`, `scroll_of_identify`, `scroll_of_unbind`, and unique artifact spawning.
- **UI:** Set bonus summaries in `_show_build()`, rarity/BUC/affix/ID-aware `_item_stats()` and inventory labels in `src/ui/main.gd`, plus floor item rarity tinting in `MapView`.

## M5.4 Additions (Dungeon Ecology)

- **Core, Sim & Gen:** `Tiles` hazards (`ASH_EMBER`, `RIME_ICE`, `MIASMA`, `SOLAR_GLARE`), `src/sim/ecology.gd` (`Ecology` traps, hazards, Sphere profiles, site descriptors), `FloorMap.features` serialization, `DungeonGen._place_ecology()` deterministic hazard/trap/secret/site placement, and `vault_key` (`kind: "key"`).
- **Save schema:** `World.SAVE_VERSION := 7` with migration `v6 -> v7` backfilling `features` on serialized floors (`SaveCheck.FLOOR_KEYS` updated).
- **World APIs:** `World.player_search()`, `World.player_interact(pos, choice)`, `_on_actor_enter_tile()`, `_passive_detect()`, and `_open_secret_door()`.
- **UI:** `Palette` hazard visuals, `MapView` revealed feature rendering, `Main` `Srch` (`s`), `Use` (`e`), travel hazard/trap stops, and `_show_feature()` interactive overlays.

## M5.5 Additions (Metaphysical Depth)

- **Content & Schema:** Added `"contracts"` kind in `ContentSchema` (`content/core/contracts.json`), expanded `statuses.json` with chain/contract/allegiance/apotheosis statuses, and tagged monsters across all 8 `chain_*` abilities.
- **Core, Sim & Ecology:** Added `contract_lectern` (`SPHERE_PROFILES[2, 4, 6]`), `Actor.stat("damage_bonus")` `bonus_damage` support, `World.CHAIN_TAGS`, `World.SUBJUGATION_LIMIT := 6`, `World.chain_limit()`, `_chain_hit()`, `_entangle()`, `_tick_subjugation()`, `_update_allegiance()`, `World.player_sign_contract()`, `_contract_event()`, `_advance_contract()`, `_breach_contract()`, and `ritual_circle` `"attest"` interaction.
- **Save schema:** `World.SAVE_VERSION := 8` with migration `v7 -> v8` backfilling `subjugation`, `contract`, `contract_progress`, and `contract_log` (validated in `SaveCheck.problems()`).
- **UI:** Live Subjugation meter, active Contract tracker, and Way allegiance status in HUD, plus Lectern of Rites signing/forsaking and Ritual Circle oath attestation in `_show_feature()`.

## M6.1 Additions (The Atlas of Terra Tenebrae)

- **Content & Schema:** Extended `ContentSchema.FIELDS["floors"]` with `region_kind`, `branch`, `hazard`, `terrain`, `parent`, `alt_down`, `sites`, `provenance`, and `branch_end` exits (`content/core/floors.json` expanded to 28 floors: 7 spine + 21 regional sub-floors). `ContentDB.floor_for_depth()` and `max_depth()` preserve spine semantics; added `floor_def()`, `spine_floor_id()`, `branch_floors_for_depth()`, `all_floor_ids()`.
- **Terrain & Generation:** Added `Tiles.BRANCH_IN`, `BRANCH_OUT`, `WATER_SHALLOW` (+25 move cost, douses `burning`, +25% cold damage), `SANCTUARY_FLOOR` (2x regen rate, -1 Subjugation gain), and `IRON_GRATE` (wakes unaware foes within radius 5). `FloorMap` tracks `floor_id` and `portals`; `DungeonGen.generate()` places bidirectional branch portals and regional terrain/sites.
- **World & Save v9:** `World.floors` keyed by `floor_id`, deterministic per-run `_build_atlas()` selecting 2 of 3 branches per Sphere plus active `alt_down` cross-Sphere routes with Sphere Gate support, `SAVE_VERSION := 9` with `v8 -> v9` migration.
- **UI:** Region kind indicators in HUD, portal prompt/travel, and `_show_atlas()` (`Tab` / Pause menu).

## M6.2 Additions (The Inhabitants)

- **Content:** Expanded `content/core/monsters.json` to 76 archetypes across 10 families including 15 named bosses/guardians (12 new regional bosses across spine and branch floors).
- **Tactical AI & Encounter Composition:** Added `telegraph_slam` (2-turn telegraphed area blow), `kite_ranged`, `ambusher`, `support_ward`, `support_rally`, `drain_resource`, `lay_hazard`, `pull_chain`, `protect_ally` (physical shield aura), and `exploit_status` in `World`, 4 additional elite mutations (`radiant`, `swift`, `vampiric`, `warded`), and multi-role room squad grouping in `DungeonGen`.

## M6.3 Additions (Origins and Callings)

- **Content & Traits:** Expanded `content/core/species.json` to 8 origins and `content/core/classes.json` to 8 callings, all reusing `stamina`/`resonance`/`poise`; expanded `content/core/talents.json` to 104 talents (13 per calling across 3 trees each); added 10 traits in `src/sim/traits.gd` (`cinder_born`, `liminal_sight`, `ledger_forged`, `unfiled`, `penance_vigor`, `bulwark_stance`, `steady_aim`, `ritual_cadence`, `alchemical_potency`, `chain_binder`).
- **Simulation:** Wired all 10 origin/calling traits across `Actor`, `Combat`, `Ecology`, and `World`, added `ward_sigil` + `"snare"` trap features and `_tick_wards()`, and implemented active talent effects for all 5 new callings (`warden_bash`, `threshold_hold`, `bulwark_slam`, `warden_challenge`, `piercing_bolt`, `barbed_quarrel`, `twin_quarrel`, `pinning_volley`, `beacon_shot`, `execution_bolt`, `hex_sigil`, `summon_ward_sigil`, `place_snare`, `chain_shackle`, `unmaking_chorus`, `radiant_rebuke`, `sanctify_ground`, `alchemical_bomb`, `frost_tincture`, `thermal_catalysis`, `volatile_salve`, `philosophers_loan`).
- **UI:** Compacted `_show_create()` pill layout for phone readability while preserving smoke labels, and wired `steady_aim` `+1` ranged reach in Aim Mode.

## M6.4 Additions (Armory and Treasury)

- **Content:** Expanded `content/core/items.json` to `165` base items (`27` melee, `23` ranged/implements, `22` armor, `22` amulets including `26` unique artifacts; `18` heal/status consumables, `14` projectiles/bombs, `20` scrolls, `3` keys, `16` relics) and `statuses.json` with 17 consumable/scroll/relic statuses; updated `floors.json` loot tables.
- **Affixes & Sets:** Expanded `Affixes` (`24` prefixes + `22` suffixes = `46` affixes, `24` potion & `24` scroll disguise aliases) and `ItemSets` (`12` sets with 2pc/3pc bonuses including `subjugation_cap_bonus` wired into `World.chain_limit()`).
- **Simulation:** Added `15` new scroll spells in `World._cast_scroll()`, side-effects for new relics in `World.player_work_relic()`, and generic `kind == "key"` unlocking at `vault_gate`s.

## M6.5 Additions (People, Institutions and Allegiances)

- **Content & Schema:** Added `"factions"` (`8` two-minded institutions with competing `pole_a`/`pole_b` flags) and `"npcs"` (`18` recurring figures with preferred floors, deterministic services, and institutional leanings) in `ContentSchema` and `ContentDB._kind_rules()`.
- **Simulation & Save v10:** Deterministically places `"npc"` features (`_place_floor_npcs()`) per floor seed; tracks `npc_standing` (`-2..+3`), `faction_flags`, and `npcs_met` across save version `10` (`v9 -> v10` migration in `_migrate()` + validation in `SaveCheck`); implements `_interact_npc()` (`talk`, `service`, `pledge`, `refuse`, standing gating & opposing-pole shifts).
- **UI:** Extended `Ecology` + `_show_feature()` with `"npc"` dialogue/service/pledge controls and added `_show_people()` (`p` / Pause) showing institutional splits and met NPCs.

## M6.6 Additions (Threads Beneath the Record)

- **Content & Sim:** Added `"threads"` schema + `content/core/threads.json` (`24` multi-stage threads) and `src/sim/threads.gd` (`Threads` selecting an Atlas-matched seeded subset of `8` per run without forced completionism).
- **World & Save v11:** Added `threads_state` persistence (`pool`, `active`, `completed`, `refused`, `failed`, `pending`), `SAVE_VERSION := 11` (`v10 -> v11` migration + `SaveCheck`), event hooks across floor entry, boss kills, Relic Work/Transmute, contract attestation, and NPC dialogue, alternative `sacrifice` / `refuse` / `abandon` paths, and delayed aftermath ticks (`_tick_threads()`).
- **UI:** Added non-spoiler Thread Journal overlay (`j` / Pause `"Threads"`) and NPC thread offer/resolution actions inside `_show_feature()`.

## M6.7 Additions (Dungeon Variety and Emergent Encounters)

- **Generation:** Added `src/gen/room_archetypes.gd` (`RoomArchetypes`: `10` regional composable room archetypes invoked in `DungeonGen.generate()` without breaking walkability or flood-fill connectivity) and emergent site placement in `DungeonGen._place_ecology()`.
- **Sim & UI:** Extended `Ecology`, `World.player_interact()`, and `Main._show_feature()` with `rune_puzzle`, `abandoned_rite`, `sanctuary_hearth`, and `echo_cache`, keeping full `SAVE_VERSION := 11` compatibility.

## M6.8 Additions (Discovery, Codex and Run History)

- **Sim & Persistence:** Added `src/sim/codex.gd` (`Codex`: knowledge-only persistent catalog across creatures, visited places, identified items/relics, met NPCs, institutions, threads, contracts, and last 50 runs) and `src/persistence/codex_io.gd` (`CodexIO`: atomic `user://codex.json` writes strictly separate from `user://run.save.json`).
- **Determinism isolation:** `World` never reads `Codex`; `Main` records one-way via `codex.record_from_world(world)` during `_autosave()` and `codex.record_run_end(world)` in `_show_end()`.
- **UI:** Added Codex overlay (`k` / Title / Pause) with zero spoilers for unseen entries, and enriched end-of-run summaries in `_show_end()`.

## M6.9 Additions (Portable Worldbuilding Manifest)

- **Lore Manifest:** Added `content/lore/world_manifest.json` (`schema_version: 1`, kept outside `content/core/` so `ContentDB` loads only game data cleanly) and `docs/WORLD_MANIFEST.md`, validated by `tests/test_manifest.gd` for cross-references, provenance enums, lore/mechanics separation, and exclusion guards.

## M6.10 Additions (Reachability & Telemetry)

- **Sim & Reachability:** Added `FloorMap.set_explored(p)`, wired `blind_mole_brute` into `content/core/floors.json`, and added `tests/test_reachability.gd` validating zero unreachable floors, monsters, items, artifacts, sets, talents, NPCs, or factions.
- **Verification Tooling:** Updated `tests/auto_player.gd` with documented deterministic heuristic policy (handling NPCs, emergent sites, and generic keys without tuning to held-out salts) and expanded `tools/soak.gd` telemetry (`distinct_floors`, `branch_visits`, `avg_npcs`, `avg_threads_seen`, `avg_talents`, per-origin and per-calling breakdowns).
- **World & Save v12 (M7.8):** `SAVE_VERSION := 12`; `v11 -> v12` migration sets `difficulty` to `exile`; unknown profile ids are refused on load. `Difficulty.apply_to_floor` returns a modified copy of a floor definition (the original unchanged for neutral profiles). The `difficulty` content kind is excluded from `ContentDB.fingerprint()`.

## M8 Additions (The Incarnation Pass)

- **Strict Sim/Presentation Isolation:** `src/core/`, `src/content/`, `src/gen/`, `src/sim/`, and `src/persistence/` remain free of `Node`, input, rendering, or frame-time dependencies. Simulation outcomes and `World.SAVE_VERSION := 12` are byte-invariant regardless of render mode, VFX, audio, or narrative banner preferences.
- **Visual Codex & Asset Pipeline:** Presentation schemas and manifests live under `content/presentation/` (`asset_registry.json`, `asset_provenance.json`, `soundtrack_manifest.json`, `narrative_frames.json`); generated atlases and OGGs live under `assets/` (`tools/gen_sprites.py`, `tools/gen_audio.py`). `src/ui/asset_registry.gd` (`AssetRegistry`) maps stable content IDs across all 7 Spheres, 8 origins/callings, 86 monsters/15 bosses, 18 NPCs, 165 items/16 relics/26 artifacts, 51 statuses, 24 trees, 8 elites/chains, and emblems, degrading cleanly to glyphs when an asset is absent.
- **Dual Renderer & Motion Feedback:** `src/ui/map_view.gd` (`MapView`) renders both `32x32` pixel tiles and classic glyph mode (`GameSettings.render_mode`) alongside Deuteranopia/Protanopia/Tritanopia and high-contrast transforms (`Palette.color_for_mode`). `World` exposes a bounded, non-serialized `events` ring buffer (`World.EVENT_LIMIT := 64`), consumed read-only by `src/ui/vfx_layer.gd` (`VfxLayer`) with an isolated `_cosmetic_rng` and reduced-motion/instant toggles.
- **6-Bus Offline Audio & Liturgical Soundtrack:** `src/ui/audio_manager.gd` (`AudioManager`) configures 6 `AudioServer` buses (`Master`, `Music`, `Ambience`, `Combat`, `Interface`, `Narrative`), pools 24 SFX, loops 7 Sphere ambient tracks, crossfades 16 placeholder liturgical soundtrack contexts from `soundtrack_manifest.json`, and suspends/mutes cleanly on focus loss or `Dummy`/disabled audio.
- **Narrative Framing & Pure Telemetry:** `src/ui/narrative_frames.gd` (`NarrativeFrames`) supplies localization-keyed (`loc_key`) non-blocking Opening Descent, Sphere Transition, and Boss Sighting banners without promoting `Proposed` lore. `src/sim/telemetry.gd` records Sphere mechanical identity (`sphere_turns`, `sphere_damage_taken`, `sphere_actions`, `sphere_statuses`) and relic usage strictly as a pure observer.

## M9 & RC2 Additions (Ascension & Stabilization)

- **Cached Presentation & Radial Lighting:** `AssetRegistry` caches decoded region `AtlasTexture` instances (~6.7× faster 100-frame tile preparation from M8 to M9/RC2), and `MapView` renders radial lantern lighting alongside bespoke 15-boss seals and 24 woodcut emblems.
- **Audio Hygiene & Opt-In Footsteps (`AudioManager`):** `_can_output_audio()` checks `AudioServer.get_driver_name() != "Dummy"` to eliminate headless/Dummy-driver exit leaks; `set_paused()` preserves zeroed buses; `footstep_sounds` defaults to `false` (opt-in Settings toggle attenuated `-6.0 dB` and suppressed during rest/travel/auto-explore); `MAX_SFX_PER_BATCH := 3` prevents SFX spam while prioritizing `death`/`victory`.
- **Corruption-Resilient Settings (`GameSettings`):** `load_from_path()` / `save_to_path()` use type-safe `ConfigFile` readers (`_cfg_bool`, `_cfg_int`, `_cfg_float`, `_cfg_str`) with clamped bounds so malformed configs recover safely without disturbing `World`; mobile devices default to `camera_zoom = 1.5`.
- **Viewport-Locked Responsive UI (`Main`):** Connected `get_viewport().size_changed` to `_on_viewport_resized()`; `_safe_margins()` converts physical `DisplayServer.get_display_safe_area()` pixels into logical viewport coordinates via `DisplayServer.window_get_size()` with mismatch and clamp guards; portrait `Stats ▾` floats as a `z_index = 40` overlay drawer and landscape secondary HUD/actions scroll independently above a permanently pinned 3×3 D-pad with dynamic clamping up to `1.75×` text scale; `_overlay_open()` checks `is_instance_valid(overlay)`; non-destructive `Fit` and **Reset layout & view** spend `0` turns; focus loss calls `MapView.cancel_press()` and halts active travel/auto-explore; Settings preserves scroll offset and rebuilds on exit; `_start_game()` resets per-run UI state; `_refresh()` separates `_sync_audio_settings()` and caches `_last_sphere_icon_depth`.
- **Zero-Allocation Idle VFX (`VfxLayer.step()`):** Short-circuits via `if not has_active(): return false` to skip per-frame key-array allocation when idle while still returning `true` on the expiration frame for final cleanup redraw.
- **Adversarial & Stability Verification:** `tests/test_rc2_stability.gd` tests simulation bounds, cursed unequip blocks, status expiry, `World.EVENT_LIMIT` (`64`), `VfxLayer` idle cleanup, multi-run isolation, and v12 save round-trips; `tools/ui_rc2_adversarial.gd` verifies live D-pad/menu `get_global_rect()` bounds, modal closures, orientation swaps, focus interruption, `Fit`, and multi-run restarts across desktop, landscape, and compact portrait viewports.

## Post-RC2 Modernization, Soundtrack & UX Architecture (`main`)

- **Bundled Typography & Presentation Separation (`assets/fonts/`, `src/ui/ui_theme.gd`):** Variable SIL OFL 1.1 fonts (`Cinzel`, `Alegreya`, `JetBrains Mono`) load strictly inside `src/ui/` with explicit `UiTheme.clear_font_cache()` teardown on exit and fallback font arrays; `src/core/`, `src/content/`, `src/gen/`, `src/sim/`, and `src/persistence/` remain Godot-`Node`-free and `SAVE_VERSION := 12` stays unchanged.
- **Deterministic Navigation & Combat Helpers (`src/sim/assist.gd`):** Added Node-free `Assist.autofight_step()` (single-step melee/ranged/approach enforcing `<35%` HP, `STOP_STATUSES`, and hazard/trap safety stops) and `Assist.run_step()` (`Shift+Direction` corridor running with exit-count/junction/feature stop rules).
- **Universal Explainability & Docked HUD (`src/ui/explain.gd`, `src/ui/tooltip_layer.gd`, `src/ui/minimap_view.gd`, `src/ui/main.gd`):** Central `Explain` registry generates structured tooltips and focus hints across HUD buttons, vitals, stat/gear chips, explored map tiles, Settings, Creation choices, Inventory, and Build overlays; `TooltipLayer` handles viewport-clamped delayed tooltip rendering; `MinimapView` docks click-to-travel minimap rendering in the desktop sidebar while `UiTheme.attach_keycap()` appends non-intrusive keycap badges without altering `Button.text`.
- **Verification Expansion:** Added `tests/test_modernization.gd` and `tests/test_ux_overhaul.gd`, bringing `./tools/test.sh` to `231/231` tests (`5149` checks).
- **Morgue Export, Offline Daily Seed & CI/Pages (`src/sim/morgue.gd`, `src/persistence/morgue_io.gd`, `.github/workflows/`):** Node-free `Morgue` formats plain-text run dumps (`Morgue.format`), extracts `Final Moments` (`Morgue.last_moments`), and derives deterministic offline daily seeds (`Morgue.daily_seed`) without mutating `World` or `Rng`; `MorgueIO` writes atomically to `user://morgues/`. Automated headless testing runs via `.github/workflows/ci.yml`, HTML5 WebGL2 deploys via `.github/workflows/pages.yml`, and tagged 4-platform releases build and publish automatically via `.github/workflows/release.yml`.

## Cosmology, Save v13 & Milestone T1-M1 (`main`, 2026-12-20)

- **Living Cosmology & Combat Expansion (`e774f1a`):** Added `src/sim/cosmology.gd` (`Cosmology`), content kinds `entities` (46), `super_mobs` (12), `divine_factions` (8), and `legendary_artifacts` (18) — intentionally excluded from `ContentDB.fingerprint()` alongside `difficulty`. Expanded elemental status combos (8 reactions) and Boss Phase II shifts. Bumped `World.SAVE_VERSION := 13` with `v12 -> v13` migration for `cosmology_state`.
- **Milestone T1-M1 — Truthfulness, Lifelines & Onboarding PCG (`SAVE_VERSION := 13` unchanged):**
  - `src/sim/assist.gd`: `_snapshot(w, slot)` computes exact ranged deltas (`avg_ranged`, `ranged_accuracy`, `ranged_crit`, `ranged_range` incl. `steady_aim`); `_bare_template_item()` supports non-leaking, zero-ID/RNG-mutation base-template previews for unidentified gear; qualitative weapon `damage type` / `on hit` lines omit literal `+`/`-` chars to preserve `main.gd` badge parsing.
  - `src/ui/explain.gd`: vital and stat tooltips derive live values from `World.REGEN_TURNS`, species `heal_mult`, `Tiles.SANCTUARY_FLOOR`, `Assist.LOW_HP_PCT`, `Combat.BASE_HIT`, `HIT_PER_POINT`, `MIN_HIT`, `MAX_HIT`, soft evasion cap above 8, and actual `gain_xp()` cadence; `Explain.item()` surfaces `"Known base: ..."` for unidentified equippables.
  - `src/sim/morgue.gd` & `src/ui/main.gd`: pure-observer `Morgue.unused_lifelines()` lists identified heals, identified escape scrolls, inactive defensive Relics, and ready off-cooldown affordable survival talents (strictly zero-spoiler, empty on victory) in both death Morgues and `_show_end()`.
  - `src/gen/dungeon_gen.gd`: Depth-1 traps spawn `revealed: true` (D2–D7 traps and all secret doors stay hidden); `_room_loot_raffle()` weights item rooms by walking distance from `up_pos` (`2 + dist`).
  - See [docs/RESEARCH_ROADMAP.md](docs/RESEARCH_ROADMAP.md), [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md), and [CHANGELOG.md](CHANGELOG.md).

## Save v14, Conduct Ledger & Tier 2 Start (`main`, 2026-12-20)

- **Baseline repair:** the combined T1.4/T1.5/T2.1 commit shipped three parse errors (space-indented assignments in `World.new_run`, a missing `const` on `Telemetry.CONDUCT_CATEGORIES`, an unindented end-screen block) and an AI insert that left awake monsters only waiting. All were repaired in place before new work.
- **T1.4 tactical bot parity:** `tests/auto_player.gd` tactical profile now fires `fade_to_ash` when low on health and not veiled and `crippling_shot` against a chilled foe, via the `target_has_status` helper.
- **T1.5 conduct ledger — `World.SAVE_VERSION := 14`, `v13 -> v14` migration:** `conduct_no_damage` / `conduct_no_healing` / `conduct_melee_only` start true and are cleared by real events (any player damage in `apply_damage`; health restored by the action that just resolved in `_finish_player_action`, with the `_hp_before_action` snapshot refreshed after `_natural_regen` so passive mending never counts; any talent, projectile, scroll or ranged shot for melee-only). Saved under root key `conduct`; legacy saves load all three `false` (untracked). `SaveCheck.problems()` rejects a non-object `conduct`. The conduct section was fixed and unified on the end screen (`Main._show_end`).
- **T2.1 monster goal diversity:** `Pathing.weighted_distance_map()` (bounded Dijkstra with per-tile penalties `0..7`, deterministic `Grid.DIRS_8` relaxation, optional parent map) plus `World._monster_ai_goal()` scoring five goals (`GOAL_ATTACK/FLEE/FLANK/PROTECT/KITE`, strict `>` keeps the lowest index so `attack` wins ties) and `_ai_goal_step()` executing the chosen move: `_ai_flee_step` (score `4 * distance_from_player - escape_cost`), `_ai_hazard_avoiding_step` (protect detours around tiles that hurt this monster; `Ecology.HAZARDS` damage_type fed through `Combat.mitigate`, cinder-born immunity to `ASH_EMBER`), `_ai_kite_step` (holds the band with `projectile_trace` line of fire), `_ai_flank_step` (only the non-closest pack member circles). Every branch falls through to the original attack/chase logic when it yields no step. `FloorMap.pos_of()` added for index->tile scans.
- **Telemetry:** `_conduct_summary()` reads the observed run through `Telemetry._world` (set by every `on_*` event) instead of an undefined `world`; dead duplicate `to_dict()` return and stray `pass` removed; `Telemetry.to_dict()` gains the conduct keys shown by the end screen.
- **T2.2–T2.5 (repaired & verified, `SAVE_VERSION := 14` unchanged):**
  - `T2.2`: `World.affix_memory` (rebuilt in `from_dict()` from identified items) + pure-observer `Assist.is_inferior_duplicate()` (strict numeric downgrade preserving unidentified gear and qualitative advantages); Pack `[low]` badge & `"Inferior ..."` inspect title.
  - `T2.3`: `World._tick_delayed_traps()` advances armed `delayed_turns` traps and `link_id`-coupled `"emitter"` features (with optional `radius`), damaging only actual tile occupants; `Assist.avoid_set()` treats ticking traps/emitters as hazards; `Ecology` renders `"emitter"` features.
  - `T2.4`: `RoomArchetypes._stamp_room()` takes optional `floor_def` so `"ambush_choke"` adapts cleanly to `water`, `sanctuary`, `iron_grate`, or `standard` wall pillars without calling any event/node API.
  - `T2.5`: `Morgue.conduct_seals(w)` formats unbroken conducts as `Seal:` on victory (`Held:` on death) in both `Morgue.format()` and `Main._show_end()`.
- **T3.1 & AI optimization (`SAVE_VERSION := 14` unchanged):**
  - `src/sim/replay.gd` & `tools/replay_verify.gd`: pure deterministic command-log recorder (`Replay.start/exec/record/to_json/from_json/dispatch/verify/world_hash`) proving bit-identical SHA-256 reproduction without touching `World` RNG or saves.
  - `src/sim/pathing.gd` & `src/sim/world.gd`: `Pathing.local_weighted_distance_map()` bounds flee Dijkstra to `(2*R+1)^2`, bucket arrays reuse via `clear()`, `_ai_flee_step()` reuses `player_distance_map()`, and `_ai_flee_step()` / `_ai_hazard_avoiding_step()` use `O(1)` occupancy sets instead of per-edge `m.actor_at()`.
- **T3.4 declarative mod packs (`SAVE_VERSION := 14` unchanged):**
  - `src/content/content_db.gd`: `USER_MODS_DIR := "user://mods"`, `discover_packs()`, `load_default_safe()` (quarantines invalid packs into `rejected_mods` without corrupting core), `is_modded()`, `mod_fingerprint()`.
  - `tools/validate_mod.gd`: standalone headless validator CLI reporting core/pack fingerprints, warnings, and errors.
  - `src/sim/morgue.gd`: flags modded runs with `Mods: <names> (<mod_fp>)`.
- **T4.2 causal artifact biography (`SAVE_VERSION := 14` unchanged):**
  - `src/sim/item.gd` & `src/sim/world.gd`: bounded `Item.bio` (`MAX_BIO := 5`, optional `"bio"` key omitted when empty) records boss/guardian kills, curse unbinding, and first-time Sphere entries on notable gear (`rare`/`artifact`/`relic`).
  - `src/ui/explain.gd` & `src/ui/main.gd`: displays provenance only when identified.
- **T4.4 post-death epilogue (`SAVE_VERSION := 14` unchanged):**
  - `src/sim/world.gd` & `src/ui/main.gd`: `World.witness_epilogue(max_turns := 15)` clones the dead `World`, reveals the floor, and advances ticking traps/emitters, monster statuses, and patrol steps silently without mutating the original `World`, `Rng`, `Morgue`, or `Codex`.

## Save v15 — Covenants, Rivals, Echoes & Desperation (`main`, 2026-12-20)

- **Save schema (`World.SAVE_VERSION := 15`, `v14 -> v15` migration):** Added root keys `covenants_state`, `rivals_state`, and `desperation` (`burned`, `auditor_active`, `auditor_slain`); validated in `SaveCheck.problems()`.
- **T3.2 (`src/sim/covenants.gd`, `src/sim/actor.gd`, `src/sim/world.gd`):** Pure `Covenants` definitions (`quiet_witness`, `iron_debt`, `ash_penitent`, `oath_lock`), synced into `player.flags["covenants"]` for `Actor._mod_sum()` and `Actor.resist()`. Taboo breaks remove the covenant and add `+1` Subjugation.
- **T3.3 (`src/sim/rivals.gd`, `src/sim/ecology.gd`, `src/sim/world.gd`):** Dedicated saved RNG stream (`Rng.derive(run_seed, "rivals")`) advances 2 autonomous exiles every `25` turns across non-`sealed_stair` Atlas floors, leaving inspectable `"rival_trace"` markers.
- **T4.1 (`src/sim/echoes.gd`, `src/sim/world.gd`):** Pure Morgue parser + floor-budget-capped echo actor builder (`World.spawn_echo_from_morgue()`), opt-in and matching Sphere depth only.
- **T4.3 (`src/sim/world.gd`):** Once-per-run `World.player_burn_oath()` at `<= 35%` HP breaks active Contract (or applies `-2` max-HP scar), blinks to farthest safe tile with `veiled`, and spawns a persistent patrolling `auditor_hunter` across floors until defeated.
- **Final follow-ups (`SAVE_VERSION := 15` and `CODEX_VERSION := 1` unchanged):**
  - `T2.4` `RoomArchetypes`: 11th archetype `"portcullis_chamber"` adds two open `IRON_GRATE` `"portcullis"` gates linked via `link_id` to an interior repeatable `"override_lever"`; `World.player_interact()` toggles empty gates between `IRON_GRATE` and `WALL` without crushing actors.
  - `T2.5` `Codex`: zero-power `seals` dictionary (`untouched`, `unmended`, `steel_only`) awarded on Victory only, serialized backward-compatibly (`CODEX_VERSION := 1`), and rendered in the `"Seals"` tab of `Main._show_codex()`.
  - `T3.1` `Replay`: transient `World.replay_recorder` (`_rec_start`/`_rec_now`/`_flush_rec`/`_rec_lock`, never saved) captures live `player_*` commands; `Replay.replay_to_step()` reconstructs any turn with full visibility for `Main._show_replay()`.
