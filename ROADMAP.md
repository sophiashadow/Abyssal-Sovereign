# Roadmap

## Milestone 0: foundations (done 2026-11-26)

Project, layering, content schema and validator, seeded RNG, test runner, and docs.

## Milestone 1: playable vertical slice (done 2026-11-26, Linux)

Everything in the M1 brief is implemented. The automated evidence is the headless suite, the soak and the UI smoke. All of it was run on Linux in a container under Xvfb. No human playtest has happened yet.

### Known defects and limits

- **Occultist & Assassin balance (7 Spheres):** *(Resolved in M5.1–M5.5)* M4 saw Fallen Knight lead `49/60` vs. Assassin `17/60` and Occultist `6/60`; after M5.5 Depth Pass, the held-out soak reaches `110/135` (`81%`) with balanced callings (`Knight 29/45`, `Occultist 40/45`, `Assassin 41/45`).
- **Ranged play & identification:** *(Resolved in M5.2–M5.3)* Ranged slot, thrown projectiles, occult scrolls, secret doors, and consumable/gear identification are implemented.
- **Typography and accessibility:** *(Typography resolved in M8 / Post-RC2 UX Overhaul via bundled SIL OFL 1.1 `Cinzel`, `Alegreya`, and `JetBrains Mono` plus colorblind/high-contrast/tooltip support; dedicated screen-reader support remains open.)*
- **Unverified runtimes:** Windows runtime, Web browser `user://` persistence, physical Android device install/touch/kill-save test, and Android release signing are `NOT_RUN`.

## Milestone 2: the mythology as mechanics (done 2026-11-26)

1. **Masks as stances** (`mask_stances` on Occultist: Bare Face, Nyx, Eris, Lilith; `SAVE_VERSION` 2).
2. **Eight Chains enemy abilities** (`chain_isolation` on cultist of the false sun, `chain_fog` / `perception_fog` on Preliator Sentinel).
3. **Relics, worked or transmuted** (*Confessor's Glass*, *Ophite Key*, *Broken Halo*).
4. **Named losses** (Catalogued, Fluent, Gilded) on the death screen.

Owner decisions resolved 2026-11-26 (see [docs/LORE.md](docs/LORE.md)): Apotheosis ("By Decree") can be a win; the Unwritten Door, origins, and callings are canon.

## Milestone 3: platforms (presets & local builds done 2026-11-26)

1. **Linux export preset and build:** Done (`build/linux/abyssal-sovereign.x86_64`, verified launching cleanly).
2. **Android debug APK:** Done (`build/android/abyssal-sovereign-debug.apk`, aligned & debug-signed; physical device test `NOT_RUN`).
3. **Release signing:** Needs a keystore the owner creates and keeps outside the repo.
4. **Windows and Web exports:** Done (`build/windows/abyssal-sovereign.exe`, `build/web/index.html`; Windows runtime and Web browser `user://` persistence `NOT_RUN`).

## Milestone 4: depth (done 2026-11-26)

1. **Seven Spheres** (Moon through Saturn, depths 1–7) with **Sphere Gates** (`Stormed`, `Serpent's Key`, `Given Back`, `By Name`) and deeper Dominion enemies (`Inquisition Cantor`, `Tithe Inquisitor`).
2. **Two Ways** (`The Serpent's Way`, `The Way of Return`) as alternative victory families.
3. **Apotheosis guard** and the hollow **"By Decree"** victory.

## Milestone 5.1: character development (done 2026-11-26)

1. **Talent trees & progression:** 3 talent trees per calling (`27` talents total in `content/core/talents.json`) with active and passive abilities, prerequisites, and tier/level gates.
2. **Attribute allocation:** Players gain attribute points on odd levels and talent points every level from 2; `Might` increases max HP (`+2/pt`), `Agility` increases crit chance (`+2%/pt`), and `Will` scales Occultist abilities and healing.
3. **Class resources & cooldowns:** `Stamina` (Fallen Knight), `Resonance` (Occultist), and `Poise` (Assassin), with tactical active cooldowns and Build (`c`) / Act (`a` / `1`–`6`) UI panels.
4. **Species differentiation:** Humans gain `adaptable` (extra attribute points at levels 2/5 and talent points at levels 3/6); Revenants ignore `bleeding` and gain `Braced` on `deathless` triggers; Cambions pay `-1` HP when working Relics and deal `+2` damage with active talents while at `>= 2` `infernal_blood`.

## Milestone 5.2: combat depth (done 2026-11-26)

1. **Ranged & occult arsenal:** Added `ranged` weapon slot, thrown `projectile` items/flasks (including AoE splash), and `scroll` spells (`phase_step`, piercing `abyssal_lance`, `cinder_ward`), with line-of-fire blocking (`Grid.line`) and interactive Aim Mode (`f` / `Fire` + trajectory highlight).
2. **Damage types & resistances:** `physical`, `fire`, `cold`, `radiant`, and `void` damage with innate species/mask/gear/status resistances and vulnerabilities.
3. **Tactical movement & status synergies:** Added `Vanguard Charge`, `Veil Step`, and `Crippling Shot` (total `30` talents) plus emergent status combos (`Thermal Shock`, `Scalding Steam`, `Cauterize`, `Hemorrhage`, and `False Light` Void fracture).
4. **Enemy specials, elites & bosses:** Added `ossuary_arbalest`, `cinder_acolyte`, `ossuary_wight`, monster specials (`solar_bolt`, `cinder_bolt`, `grave_chill`, `void_bolt`, `iron_shackle`, `judgment_nova`, `warren_pounce`, `leech_bite`), deterministic elites (`Ashen`, `Rime-bound`, `Apostate`, `Ironbound`), Sphere 3/5 mid-bosses (`Choir Cantor Prime`, `Iron Auditor`), and `SAVE_VERSION := 5`.

## Milestone 5.3: equipment and discovery (done 2026-11-26)

1. **Procedural affixes & rarity:** Implemented `Affixes` (`common`, `uncommon`, `rare`, `artifact`) across 10 prefixes and 6 suffixes granting stats, resists, elemental conversions, and status procs.
2. **Identification & BUC:** Run-shuffled disguises for unknown consumables/scrolls (`id_aliases`), hidden affixes until equipped or witnessed (`scroll_of_identify`, `Confessor's Glass`, `Ward-Keeper's Lamp`), and `blessed` / `cursed` gear with slot-locking curses (`scroll_of_unbind`, `Break the Chain`, `Transmute Pain`, relic transmutation).
3. **Equipment sets, unique artifacts & EXODUS relics:** 3 sets (`Inquisitor's Audit`, `The Eye Unblinking`, `Cinder & Oath`), 4 non-duplicating artifacts (`Unwritten Edge`, `Cowl of the First Witness`, `Serpent's Recurver`, `Chainbreaker Seal`), 3 EXODUS relics (`Severed Crown`, `Ward-Keeper's Lamp`, `Almoner's Purse`), and `SAVE_VERSION := 6`.

## Milestone 5.4: dungeon ecology (done 2026-11-26)

1. **Traps & secret doors:** Added `spike`/`cinder`/`rime`/`shackle` traps, `secret_door` caches, passive keen-sight detection, `Search` (`s` / disarm +5 XP), and revealed secret passages opening into guaranteed magical loot.
2. **Environmental hazards:** Added walkable `ASH_EMBER`, `RIME_ICE`, `MIASMA`, and `SOLAR_GLARE` tiles interacting cleanly with M5.2 damage resistances and status combos, with safe tap-to-travel stops.
3. **Interactive dungeon sites & Sphere profiles:** Added *Altars of Unbinding*, *Shrines of the Unblinking Eye*, *Geometric Ritual Circles*, *Locked Audit Vaults* (`vault_key` + reusable `ophite_key`), *Wandering Debt-Brokers* (blood/barter), *Trial Bell Monoliths*, Sphere-specific `SPHERE_PROFILES`, and `SAVE_VERSION := 7`.

## Milestone 5.5: metaphysical depth (done 2026-11-26)

1. **Eight Chains enemy grammar & Subjugation clock:** Completed all eight chain tags (`isolation`, `fog`, `debility`, `threat`, `indulgence`, `omnipotence`, `degradation`, `trivial`), `demanded` resource-regen block, and the `subjugation` clock culminating in `entangled`.
2. **Masks, Relics, False Light, Apotheosis & Two Ways interactions:** Wired live clock modifiers across Masks (`nyx`/`lilith`/`eris`), Relics (`Broken Halo`/`Severed Crown`), `false_light`/`reckoning`, `apotheosis` (`sovereign_mark`), and sustained Way orientations (`return_oriented`, `serpents_seam`).
3. **Divine contracts & Lectern of Rites:** Added `contracts.json` (*The Fast*, *Vow of Poverty*, *The Taken Name*, *The Crown Taken*), `contract_lectern` sites, `ritual_circle` oath attestation, permanent `reward_mods`, `forsworn` oath breaches, and `SAVE_VERSION := 8`.

M5 (The Depth Pass: M5.1–M5.5) is complete.

## Milestone 6.1: The Atlas of Terra Tenebrae (done 2026-11-26)

1. **28-floor Atlas across Seven Spheres:** Expanded `floors.json` from 7 linear floors to 7 main-spine floors plus 21 regional sub-floors (branches, sanctuaries, vaults, strongholds, settlements), with deterministic per-run selection of 2 branches per Sphere (`21` active floors per run) and bidirectional `alt_down` cross-Sphere routes.
2. **Regional Terrain & Portals:** Added `BRANCH_IN`, `BRANCH_OUT`, `WATER_SHALLOW`, `SANCTUARY_FLOOR`, and `IRON_GRATE` with distinct movement, elemental, noise, regen, and Subjugation rules, plus Atlas overlay (`Tab` / Pause) and `SAVE_VERSION := 9` (`v8 -> v9` migration).

## Milestone 6.2: The Inhabitants (done 2026-11-26)

1. **76-archetype Bestiary & 15 Bosses/Guardians:** Expanded `monsters.json` across 10 distinct families plus 12 new named regional bosses across spine and branch floors.
2. **Tactical AI, Elite Mutations & Squads:** Added `telegraph_slam`, `kite_ranged`, `ambusher`, `support_ward`, `support_rally`, `drain_resource`, `lay_hazard`, `pull_chain`, `protect_ally`, and `exploit_status`, plus 4 new elite mutations (`radiant`, `swift`, `vampiric`, `warded`) and squad room spawns.

## Milestone 6.3: Origins and Callings (done 2026-11-26)

1. **8 Origins, 8 Callings, 104 Talents:** Expanded character creation with 5 Proposed origins (`ashborn`, `veilkin`, `ironbound_ward`, `unrecorded`, `penitent`) and 5 Proposed callings (`preliator_warden`, `tithe_marksman`, `rite_weaver`, `false_light_alchemist`, `ophite_binder`), 10 new mechanical traits, `ward_sigil`/`snare` tactical features, and compact Android-readable origin/calling pills.

## Milestone 6.4: The Armory and Treasury (done 2026-11-26)

1. **165 Base Items, 46 Affixes, 12 Sets, 26 Artifacts, 16 Relics:** Expanded `items.json`, `Affixes`, `ItemSets` (with `subjugation_cap_bonus`), 15 new scroll spells in `World._cast_scroll()`, and distributed loot pools across all 28 `floors.json` tables.

## Milestone 6.5: People, Institutions and Allegiances (done 2026-11-26)

1. **18 Recurring NPCs & 8 Divided Institutions (`SAVE_VERSION := 10`):** Added `"factions"` and `"npcs"` content packs, deterministic floor placement, `npc_standing` (`-2..+3`) and `faction_flags` persistence (`v9 -> v10` migration), 8 deterministic NPC service types, and People & Institutions overlay (`p`).

## Milestone 6.6: Threads Beneath the Record (done 2026-11-26)

1. **24 World Threads & Delayed Consequences (`SAVE_VERSION := 11`):** Added `threads.json`, `Threads` seeded per-run subset selection, alternative resolution (`goal`/`sacrifice`/`refuse`/`abandon`), delayed aftermath scheduling, non-spoiler Thread Journal (`j`), and `v10 -> v11` save migration.

## Milestone 6.7: Dungeon Variety and Emergent Encounters (done 2026-11-26)

1. **10 Room Archetypes & 4 Emergent Sites:** Added `RoomArchetypes`, safe interior tactical geometry preserving `100%` connectivity, and interactive `rune_puzzle`, `abandoned_rite`, `sanctuary_hearth`, and `echo_cache` sites.

## Milestone 6.8: Discovery, Codex and Run History (done 2026-11-26)

1. **Knowledge-Only Codex (`user://codex.json`):** Added `Codex`, `CodexIO` (atomic, zero-spoiler, zero-power), Codex overlay (`k` / Title / Pause), and enriched end-of-run Victory/Death summaries.

## Milestone 6.9: Portable Worldbuilding Manifest (done 2026-11-26)

1. **Setting Manifest & Validator:** Added `content/lore/world_manifest.json` (`schema_version: 1`), `docs/WORLD_MANIFEST.md`, and `tests/test_manifest.gd`.

## Milestone 6.10: Integration, Reachability & Exports (done 2026-11-26)

1. **Reachability, Validation Soak & Exports:** Added `tests/test_reachability.gd` (zero dead content), `FloorMap.set_explored()`, documented `AutoPlayer` + expanded `tools/soak.gd` telemetry (`144/192 = 75%` held-out validation across all 64 pairs), verified `./tools/export.sh all` (`linux`, `windows`, `web`, `android` debug APK), Linux binary launch, and APK signature.

M6 (The Breadth Pass: M6.1–M6.10) is complete.

## Milestone 7: the Refinement Pass (done 2026-11-27, merged to `main` via PR #1)

Tempering, not enlarging: no major content added. Instrumented soak and eight bot policies (M7.1); two origin stat changes with a same-seed A/B and reasoned no-change verdicts elsewhere (M7.2 to M7.6); safe auto-explore, travel, compare, sort/filter/search, log filters, rebindable shortcuts and confirmations (M7.7); four descent profiles, optional onboarding hints, save v12 (M7.8); `docs/PLAYTEST.md` (M7.9); final gate with a fresh validation salt and exports (M7.10). Full evidence, defects and limits are in `docs/M7_REPORT.md`. All balance data is bot play; no human playtest has run.

## Milestone 8: The Incarnation Pass (done 2026-11-27 on `main`)

Cohesive visual, audio, motion, UI, and narrative incarnation without disturbing M7 deterministic simulation or `SAVE_VERSION := 12`: fixed M7 bot navigation/Relic-Work gaps and added pure-observer Sphere identity telemetry (M8.0); formal art direction in `docs/ART_DIRECTION.md` (M8.1); dual `"tiles"`/`"glyph"` renderer with colorblind/high-contrast support and `AssetRegistry` (M8.2); distinct 32×32 tilesets across all Seven Spheres (M8.3); 100% sprite/icon/emblem coverage with provenance metadata across all entities, bosses, NPCs, items, relics, artifacts, statuses, trees, institutions, and endings (M8.4); responsive desktop/mobile landscape/portrait HUD & menus (M8.5); bounded `World.events` and `VfxLayer` with reduced-motion options (M8.6); 6-bus offline `AudioManager` with 24 SFX + 7 Sphere ambience loops (M8.7); 16-context `soundtrack_manifest.json` placeholder liturgical stems + crossfader (M8.8); `NarrativeFrames` banners & `Narrative framing` accessibility toggle (M8.9); performance benchmarks, 3-viewport screenshots, `210`-test suite pass, fresh 32-run dev soak, 4-platform exports, and honest verification report in `docs/M8_REPORT.md` (M8.10).

## Milestone 9 & RC2: The Ascension Pass (`v1.0.0-rc.1` published; `v1.0.0-rc.2` packaged locally on `main`)

Release-candidate stabilization, mobile-first ergonomics, artistic & audio mastering, and clean multi-platform packaging while preserving deterministic simulation and `SAVE_VERSION := 12`: M9.0–M9.10 shipped `v1.0.0-rc.1` (`483a0d8`, published as GitHub Pre-Release). Following initial owner playtesting, RC2 (`v1.0.0-rc.2`) resolved movement footstep fatigue (`footstep_sounds` off by default + opt-in Settings toggle + `MAX_SFX_PER_BATCH` spam cap) and Android layout/focus movement blockers (logical safe-area scaling, `_on_viewport_resized`, floating portrait `Stats ▾` drawer, pinned landscape D-pad, `1.75×` scale clamping across `480x800`–`2340x1080`, `Fit` non-destructive recenter, two-row wrapping Inventory + accurate tradeoff badges, Settings scroll/rebuild fixes, `VfxLayer` idle fast-path, `test_rc2_stability`, `ui_rc2_adversarial.gd`, and `221`-test verification in `docs/RC2_REPORT.md`).

## Post-RC2 Dev Log: Modernization, Soundtrack & UX/Controls Overhaul (done 2026-12-17 on `main`)

Building on RC2 (`v1.0.0-rc.2`) while leaving `SAVE_VERSION := 12`, simulation rules, and RNG determinism completely untouched:

1. **Quality & Modernization Pass (`3e0028a`):** Extracted `UiTheme`, procedural rotating astrolabe `TitleBackdrop`, directional melee slash/crit `VfxLayer` cues, wall-to-floor shadows and hover reticle in `MapView`, tabbed Codex/Settings views, atomic settings writes, and `tests/test_modernization.gd` (`226/226` tests).
2. **Full 16-Track Google Flow Music (Lyria 4) Soundtrack (`685ecb5`):** Replaced all 16 `placeholder_liturgical_temp` music stems with owner-generated Flow/Lyria compositions mastered to `-19.0 dBFS` RMS via `tools/import_soundtrack.py` (`approved_flow_lyria`), wired `AudioStreamOggVorbis.loop` enforcement and Sanctuary region music routing (`docs/SOUNDTRACK_FLOW_PROMPTS.md`, `content/presentation/soundtrack_manifest.json`).
3. **Modern Roguelike UI, DCSS/WASD Controls, Universal Explainability & Occult Typography:** Bundled SIL OFL 1.1 `Cinzel`, `Alegreya`, and `JetBrains Mono` (`assets/fonts/`), added deterministic `Assist.autofight_step()` (`Tab`) and `Assist.run_step()` (`Shift+Dir`), switchable `DCSS / Vi` and `Modern WASD` presets, live keycaps on buttons, `Q` Quick-Use, `D` Quick-Drop, `Shift+O` Atlas, `?` Help, `Ctrl+L` log filter, `a`–`p` overlay hotkeys, docked `MinimapView` + interactive **Visible Threats** roster, and universal `TooltipLayer` + `Explain` hover/focus documentation across every UI widget and explored tile (`231/231` tests, `5149` checks; refreshed Linux binary + UX screenshots in `docs/screenshots/ux/`).

## Post-RC3 Releases & Living Cosmology (`v1.0.0-rc.4`–`rc.6`, `e774f1a`)

- **`v1.0.0-rc.4`–`rc.6` (2026-12-19):** Independent `control_scale`, persistent Android debug keystore CI, CC0/royalty-free SFX masters, itch.io launch kit, progression pacing (`c21016b`), faction pole cost disclosures, and dropped-item auto-pickup safety.
- **Living Cosmology & Boss Phase II (`e774f1a`, 2026-12-20):** Added `src/sim/cosmology.gd`, `entities`/`super_mobs`/`divine_factions`/`legendary_artifacts`, 8 elemental combos, lighting/AO upgrades, and `World.SAVE_VERSION := 13`.

## Research-Driven Tiers 1–4 ([docs/RESEARCH_ROADMAP.md](docs/RESEARCH_ROADMAP.md))

- **Tier 1 (Immediate Improvements):**
  - **T1-M1 (done 2026-12-20, `SAVE_VERSION := 13`):** **T1.1** Truthful pre-commit deltas (ranged, qualitative, unidentified base template) & live `Explain` tooltip parity + doc sync; **T1.2** Zero-spoiler Unused Lifelines in Morgue & death screen; **T1.3** Pre-revealed Depth-1 traps & distance-weighted loot raffle.
  - **T1.4 (done 2026-12-20):** Early-floor safe-entrance audit & tactical bot melee/Assassin talent parity (`tests/auto_player.gd`).
  - **T1.5 (done 2026-12-20, `SAVE_VERSION := 14`):** Voluntary conduct flags `conduct_no_damage` / `conduct_no_healing` / `conduct_melee_only` in `World`, persisted since v14 (legacy saves load untracked) and shown on the end screen. *Mastery seals (Codex/Morgue prestige) are still open under T2.5.*
- **Tier 2 (System Enhancements):** **T2.1** Weighted multi-goal & hazard-aware Dijkstra AI (`Pathing.weighted_distance_map`, flee/protect/kite/flank goals) **(done 2026-12-20)**; **T2.2** Run-level `World.affix_memory` & non-spoiling `Assist.is_inferior_duplicate()` `[low]`/`Inferior` tagging **(done 2026-12-20, `SAVE_VERSION := 14`)**; **T2.3** Delayed pressure-plate traps & `link_id`-coupled `"emitter"` features firing on actual tile occupants **(done 2026-12-20)**; **T2.4** Terrain-adaptive `ambush_choke` room archetypes in `RoomArchetypes` **(done 2026-12-20)**; **T2.5** Pure-observer `Morgue.conduct_seals()` mastery seals (`Untouched` / `Unmended` / `Steel Only`) **(done 2026-12-20)**. *(All Tier 2 items verified by `test_tier2_systems.gd` and full `./tools/verify.sh`: 280/280 tests, 6,738 checks.)*
- **Tier 3 (Major Systems):** **T3.1** Deterministic command-log recorder & headless CLI replay verifier (`src/sim/replay.gd`, `tools/replay_verify.gd`) **(done 2026-12-20)**; **T3.2** Conduct-driven patron covenants & opt-in curse-lock bargains (`src/sim/covenants.gd`, `SAVE_VERSION := 15`) **(done 2026-12-20)**; **T3.3** Coarse-tick autonomous rival delvers leaving footprints (`src/sim/rivals.gd`) **(done 2026-12-20)**; **T3.4** Declarative `user://mods/` pack loader & headless validator CLI (`ContentDB.discover_packs`, `load_default_safe`, `tools/validate_mod.gd`) **(done 2026-12-20)**.
- **Tier 4 (Experimental Prototypes):** **T4.1** Depth-capped Fallen Exile echo encounters (`src/sim/echoes.gd`) **(done 2026-12-20)**; **T4.2** Causal mythic artifact biography rewriting (`Item.bio`, optional save key) **(done 2026-12-20)**; **T4.3** Diegetic oath-burning desperation escape & Auditor-Hunter (`World.player_burn_oath()`) **(done 2026-12-20)**; **T4.4** Post-death 15-turn "Witness the Labyrinth" autonomous epilogue (`World.witness_epilogue()`) **(done 2026-12-20)**. *(All Tiers 1–4 milestones + UI wiring for Covenants, Curse-Lock Bargains, Oath-Burn Escape, `load_mods`, `echoes_enabled`, Multi-Drop, and Take-All verified by `./tools/verify.sh`: 295/295 tests, 6,873 checks; optional post-death Replay UI viewer remains follow-up polish.)*

## Next: External Playtest & Final `v1.0.0` Release Gate (open)

Gate: physical Android re-testing, Windows / Web runtime verification (`NOT_RUN`), structured human playtesting (`docs/PLAYTEST.md`), refreshed multi-platform RC package archives (`build/release/`) + external Android release keystore signing (`docs/INSTALL.md`), optional VENEFICA LUX studio stem swap, commissioned artwork decisions (`docs/ASSET_BACKLOG.md`), Canon ledger review (`docs/OWNER_CANON_LEDGER.md`), and promotion to final `v1.0.0`.
