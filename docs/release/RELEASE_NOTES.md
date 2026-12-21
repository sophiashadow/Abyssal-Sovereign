# Abyssal Sovereign — Release Notes (`v1.0.0-rc.7`)

**Pre-Release Tag:** `v1.0.0-rc.7` (Living Cosmology, Boss Phase II, Complete Research Tiers 1–4, Patron Covenants, Rival Delvers, Fallen Exile Echoes, Oath-Burn Escape, Artifact Biographies, Post-Death Epilogue, Portcullis/Lever Room Machines, Persistent Codex Mastery Seals, Live Omniscience Replay Viewer, Safe `user://mods/` Loader, & Bulk Inventory QoL)  
**Previous Checkpoints:** `v1.0.0-rc.6` (`e774f1a` prev), `v1.0.0-rc.5` (`c3f9903`), `v1.0.0-rc.4` (`1f937e3`), `v1.0.0-rc.3` (`5035533`), `v1.0.0-rc.2` (`a62291f`), `v1.0.0-rc.1` (`483a0d8` Pre-Release)  
**Repository:** https://github.com/sophiashadow/Abyssal-Sovereign  
**Engine:** Godot `4.7.2.stable` (`GL Compatibility`)  
**Save Compatibility:** `SAVE_VERSION := 15` (automatic migration intact for `v1`–`v15`; RC1–RC6 saves remain compatible)

> **Linux Playtester Quick Start (No Build Required):** Download `abyssal-sovereign-v1.0.0-rc.7-linux-x86_64.tar.gz`, extract, and run `./abyssal-sovereign.x86_64` — or run `./install.sh` inside the extracted folder for one-step desktop menu + `~/.local/bin/abyssal-sovereign` setup (`./uninstall.sh` removes cleanly while preserving saves).

---

## New in `v1.0.0-rc.7` (Since `v1.0.0-rc.6`)

- **Living Cosmology & Combat Expansion (`SAVE_VERSION := 13`):** Added `Cosmology` (`entities`, `super_mobs`, `divine_factions`, `legendary_artifacts`), Boss Phase II shifts, 8 elemental status combos, and lighting/AO/sprite visual upgrades.
- **Tier 1 Readability, Lifelines, Onboarding & Conduct Ledger (`SAVE_VERSION := 14`):**
  - Truthful ranged & qualitative `Assist.compare_item()` with zero-leak unidentified known-base preview and live formula-driven `Explain` tooltips.
  - Zero-spoiler **Unused Lifelines** on death (`Morgue` + end screen).
  - Pre-revealed Depth-1 traps, distance-weighted loot raffles, and tactical bot melee/Assassin parity.
  - Voluntary conduct ledger (`no_damage`, `no_healing`, `melee_only`) persisted cleanly in `v14+`.
- **Tier 2 AI, Affix Memory, Delayed Mechanisms & Mastery Seals:**
  - Weighted multi-goal hazard-aware Dijkstra AI (`attack`/`flee`/`flank`/`protect`/`kite`), optimized (`test_soak` **−29.0%** wall-clock).
  - Run-level `World.affix_memory` (incl. equip-time `identify_item` reveals) and `[low]` / `"Inferior ..."` duplicate tagging.
  - Delayed pressure-plate traps & `link_id`-coupled `"emitter"` features hitting actual tile occupants only.
  - Terrain-adaptive `"ambush_choke"` and new 11th archetype `"portcullis_chamber"` with repeatable anti-crush `"override_lever"`.
  - Pure-observer `Morgue.conduct_seals()` and persistent zero-power `Codex.seals` (`Untouched`, `Unmended`, `Steel Only`) with a new Codex **Seals** tab.
- **Tier 3–4 Major Systems & Experimental Features (`SAVE_VERSION := 15`):**
  - **Live `Replay` Recorder & Omniscience Viewer (`T3.1`):** Transient `World.replay_recorder`, CLI `tools/replay_verify.gd`, and post-run ASCII **Watch Replay** overlay (`|<`/`-10`/`-1`/`Play`/`Pause`/`+1`/`+10`/`>|` + SHA-256 verification badge).
  - **Patron Covenants & Curse-Lock Bargains (`T3.2`):** `quiet_witness`, `iron_debt`, `ash_penitent`, and `oath_lock` via Pause/Build **Covenants & Bargains**.
  - **Autonomous Rival Delvers (`T3.3`):** Two offscreen exiles advancing every 25 turns on a dedicated saved RNG stream (`"rivals"`), leaving inspectable footprints.
  - **Safe `user://mods/` Loader (`T3.4`):** Opt-in Settings toggle, invalid-pack quarantine, Morgue mod fingerprint flag, and standalone `tools/validate_mod.gd`.
  - **Fallen Exile Echoes (`T4.1`), Artifact Biographies (`T4.2`), Oath-Burn Escape (`T4.3`), & Post-Death Epilogue (`T4.4`):** Opt-in depth-capped Morgue echoes, bounded provenance deeds (`Item.bio`), once-per-run `<= 35%` HP escape summoning the persistent `auditor_hunter`, and 15-turn immutable `"Aftermath"` summary on death.
- **Bulk Inventory & UX QoL:**
  - **Multi-Drop** mode (`[✓]`/`[ ]`, `Drop Selected`, one-click `Drop [low]`, `All`/`None`), **Take All Underfoot (N)**, search `"×"` clear, `[low]` badge legend, and live `_show_help()` hit-chance formula (`15%–95%` + soft evasion cap above `8`).
- **Verification (`v1.0.0-rc.7`):** `./tools/verify.sh` **`298/298` passed (`6,971` checks, `0` engine errors)**; `ui_smoke.gd` **`39/39` × 3 viewports**; `ui_rc2_adversarial.gd` **`40/40` × 2 viewports**.

---

## Previous: `v1.0.0-rc.6` (Since `v1.0.0-rc.5`)

- **Dropped Items Are Yours to Leave (`5f4845f`):** Items you drop are marked (serialized as the optional `"drp"` key; older saves load unchanged) so automation respects your intent — auto-explore no longer scoops them up underfoot or paths toward them as loot, and tapping your own tile walks past them. An explicit `Get` still picks them up, and the mark clears once carried.
- **Faction Consequences, Spelled Out (`0986cda`):** The NPC dialog's Back/Refuse choices now state before you click: `+1` Standing with this person, `-1` with any named rival you have met, which way the house leans (and that attested Ways and later colleagues follow it), and the `+2`/`-2` thresholds where help improves or is refused. Log messages repeat the outcome, the People sheet carries a legend with per-person *trusted*/*shut out* tags, and NPC hover tooltips explain a high or bottomed-out Standing.
- **Progression Pacing Pass (`c21016b`):** Talent points now arrive on even levels only (`2, 4, 6, …`), tier 2 requires level `3` and tier 3 requires level `6` (was: no gate / level `3`), and the XP curve multiplier goes `15 → 16` (triangular) — so most talents no longer land before floor 3. Swept on the `talentdev` dev salt (256 runs per config vs. a clean-worktree baseline): `48.8% → 35.2% / 29.3% / 26.2% / 25.4% / 15.6%` for XP `15 / 16 / 17 / 18 / 25` with the talent levers held constant; `16` is the mildest measured slowdown that keeps both approved levers. Evidence in `balance/CHANGES.md` §8.
- **Verification (`v1.0.0-rc.6`):** `tests/run_tests.gd` **`258/258` passed (`5410` checks)**.

---

## New in `v1.0.0-rc.5` (Since `v1.0.0-rc.4`)

- **UI Palette, Zoom & Sidebar Polish (`a9ccb9d`):** Demoted `LUX` magenta (`#e0008f`) from structural chrome to a rare occult accent; title screen now reads warm ivory over a more visible astrolabe with a hairline gold border; opening banner and modal headers use `GOLD`; HUD bars use muted verdigris/plum/blood tones. Default desktop camera zoom raised `1.0 → 1.25` (mobile portrait stays `1.5`) and the six sheet buttons (`Atlas`, `Threads`, `People`, `Codex`, `Help`, `Menu`) grouped under a quiet Sheets strip so tactical actions stay primary.
- **Licensed SFX Swap (`5ea43fe`):** Replaced all `24` procedural SFX with trimmed, RMS-mastered `44.1 kHz` mono OGG masters from Kenney CC0 (`11` cues) and Sonniss GDC 2026 royalty-free recordings (`13` cues), imported by `tools/import_sfx.py` from `tools/sfx_mapping.json`, with per-cue provenance tagged `approved`.
- **itch.io Launch Kit (`4cc0498`):** Added `docs/release/ITCH_IO_LAUNCH_KIT.md` (free/PWYW page copy, upload checklist, trailer storyboard, community post templates) and `tools/make_trailer_gif.sh`.
- **Verification (`v1.0.0-rc.5`):** `tests/run_tests.gd` **`256/256` passed (`5380` checks)**.

---

## New in `v1.0.0-rc.4` (Since `v1.0.0-rc.3`)

- **Independent Control Scaling for Phone & Touch (`GameSettings.control_scale`, `Main`):**
  - Added **Control size** stepper in **Settings → Display** (`[0.85, 1.0, 1.15, 1.3, 1.5, 1.75]`, defaulting to `1.0×` desktop and **`1.3×` on mobile**).
  - Removed tight hard clamps on D-pad cells, action buttons, quick bar, `Stats` button, and Settings `−`/`+` steppers so thumb controls scale comfortably while remaining viewport-bounded across `480×800`, `720×1280`, `1280×720`, and `2340×1080`.
  - Switches the portrait action grid to 3 columns when `control_scale >= 1.5` so button labels remain legible.
- **Web Audio Bus Layout Fix (`PR #3`):** Defined the default audio bus layout to restore Godot 4.7.2 web audio, plus first-gesture deck restart for suspended browser AudioContexts.
- **UX Clarity — Misses & Blocking (`Combat`, `Hints`, `Main`):** Miss log lines now display the rolled hit chance (`(72% to hit)`), with once-only onboarding hints for misses and Braced blocking (`?` Controls overlay updated).
- **Difficulty Pass & Sim-Audit Parity Fixes:** Boss phase 2 + adaptive ward (depth ≥ 3), LOS-weighted ranged AI, flanking fast/ambush foes, smarter support prioritization, role-complementary squads from D3, and codex/persistence audit fixes.
- **Canon Sign-Off & CI Hygiene (`PR #3`):** Recorded owner canon sign-off and enabled UI smoke suites in CI.
- **Verification (`v1.0.0-rc.4`):** `tests/run_tests.gd` **`254/254` passed (`5331` checks)**; `tools/ui_smoke.gd` (`39/39` at `720×1280` & `1280×720`); `tools/ui_rc2_adversarial.gd` (`40/40` at `480×800`, `720×1280`, `1280×720`, `2340×1080`).

---

## Highlights Included Since `v1.0.0-rc.1`

### 1. Modern Roguelike UI, DCSS/WASD Controls, Universal Explainability & Occult Typography
- **Occult-Medieval Bundled Typography (`assets/fonts/`, `UiTheme`):** Bundled SIL OFL 1.1 variable fonts — **Cinzel** (display titles, headers, narrative banners), **Alegreya** + **Alegreya Italic** (UI copy, lore, tooltips), and **JetBrains Mono** (tabular stats, keycaps, Classic Glyph mode) — with full Unicode fallbacks.
- **DCSS & WASD Controls + Live Keycap Buttons (`Assist`, `GameSettings`):**
  - **WASD Reserved Strictly for Movement:** Neither preset binds any action to **`W` / `A` / `S` / `D`** — **WASD** (4-way), Arrows, Numpad, and Vi-keys (`h j k l y u b n`) all move out of the box, while **WASD 8-Way** (`Q/E/Z/C` diagonals) is selectable in **Settings -> Controls**.
  - Added cautious **`Tab` Auto-Fight** (`Assist.autofight_step`, Node-free/deterministic): 1 step to melee adjacent foes, shoot/throw equipped ranged weapons, or safely approach, automatically refusing below `35%` HP, under `STOP_STATUSES` (`entangled`, `bleeding`, etc.), or across hazards/revealed traps.
  - Added **`Shift+Direction` Corridor Running** (`Assist.run_step`), **`Q` Quick-Use** healing consumable, **`Shift+G` Quick-Drop**, **`Shift+O` Atlas** (`O` stays Auto-Explore), **`Shift+X` Search**, **`Shift+C` / `1–6` Abilities**, **`?` Controls & Legend Help**, **`Ctrl+L` Log Filter**, **`a`–`p` overlay list hotkeys**, and `Look` `Tab`-target cycling / `Enter`-travel.
  - Action and modal buttons display active keycaps directly on the button face via non-intrusive `KeycapBadge` labels.
- **Universal "Explain Everything" Hover & Focus System (`Explain`, `TooltipLayer`):**
  - Custom viewport-clamped occult-ledger tooltip layer (`tooltip_delay_ms` configurable) explains every action, `HP`/`Resource`/`XP`/`Subjugation` bar, stat & resistance chip, gear/Mask/Contract/status pill, **Visible Threats** row, every explored dungeon tile (enemies, NPCs, items, traps, hazards+elemental combos, stairs, portals, sanctuary/wall details), Settings toggle, Character Creation choice, Inventory item/badge, and Talent.
  - Modals surface pinned explanations as you navigate via keyboard focus.
- **Always-Visible Wait / Advance Turn & Pinned Combat Recovery:**
  - Kept the **`Wait`** (`Space` / `.` / `5`) button permanently visible on desktop for all callings (including Mask-stance Occultists), highlighted **`Wait`** amber whenever `Pinned`, and surfaced an explicit contextual **`Wait 1 Turn (Space) — Pinned (N)` / `Fire` / `Act`** mode bar when shackled at range.
  - Updated `World.player_move()` pinned feedback with remaining shackle duration and explicit `Space` / `.` turn-advance instructions, cancelled queued tile travel when `Pinned`, and replaced hardcoded `'e'` / `'f'` prompts in interactive feature logs, Aim hints, and tile tooltips with live bound keycaps.
- **Desktop Sidebar & Map/HUD Hierarchy (`MinimapView`, `Main`):**
  - Docked `MinimapView` inside the desktop right sidebar (click any visited tile to travel), eliminating canvas corner collisions with top narrative banners.
  - Added an interactive **Visible Threats** roster (hover highlights the creature's tile on the map; click inspects/aims), symmetrical tactical action grid + 3×2 Sheet Strip, and clickable log filter pills (`All | Combat | Dangers | Story`), while keeping RC2's viewport-locked mobile portrait/touch layout intact.

### 2. Full 16-Track Google Flow Music (Lyria 4) Liturgical Soundtrack (`685ecb5`)
- Replaced all `16` temporary placeholder music loops (`placeholder_liturgical_temp`) with owner-generated **Google Flow Music (Lyria 4)** compositions (`approved_flow_lyria`), trimmed, loop-crossfaded (`3.0s` equal-power tail-to-head), and RMS-mastered (`-19.0 dBFS` / `-3.0 dBFS` peak ceiling) into `44.1 kHz` Ogg Vorbis stems via `tools/import_soundtrack.py`.
- Added explicit `loop` enforcement on loaded Ogg Vorbis music streams and **Sanctuary** region music routing in `Main._sync_audio_context()`.

### 3. Quality & Modernization Pass (`3e0028a`)
- Extracted centralized `UiTheme`, procedural rotating astrolabe `TitleBackdrop` (respecting `reduced_motion`), directional melee slash & critical VFX (`VfxLayer`), desktop wall-to-floor shadows & hover reticle (`MapView`), tabbed Codex (`Overview | Foes | Places | Armory | Runs`) and Settings (`All | Display | Access | Motion | Audio | Play`), and atomic `.tmp`-then-rename settings writes.

### Verification Status (`v1.0.0-rc.3`)
- **`./tools/test.sh`:** **`231/231` tests passed (`5149` checks)** including `test_ux_overhaul` (`5/5`, `77` checks) and `test_modernization` (`5/5`, `34` checks).
- **UI & Adversarial Bounds:** `tools/ui_smoke.gd` (`39 steps, 0 failures` across `1280x720`, `2340x1080`, `720x1280`) and `tools/ui_rc2_adversarial.gd` (`40 steps, 0 failures` across `1280x720`, `720x1280`, `480x800`).
- **Prebuilt Packages & Linux Smoke:** All 4 `v1.0.0-rc.3` packages built via `./tools/package_rc.sh v1.0.0-rc.3`, checked against zero-leak & `SHA256SUMS.txt` verification, and the extracted Linux tarball binary (`abyssal-sovereign.x86_64`) passed `--audio-driver Dummy --quit-after 30` with exit `0`.

### 4. Interactive Dungeon Map, Morgue Files, Daily Seed & GitHub Automation (`main`)
- **Full-Floor Dungeon Map (`MinimapView`, `Main`):** Press **`Shift+M`**, click **`Map ⤢`**, right-click the sidebar minimap, or open from Pause/Atlas to inspect an expanded map of all explored rooms, water, sanctuary stone, hazards, loot, unused shrines, NPCs, visible threats, symbol legend, hover inspection, and 1-click Points of Interest travel.
- **Morgue Files & Final Moments (`Morgue`, `MorgueIO`):** Every Death/Victory screen now displays your last `6` **Final Moments** log entries cleanly, auto-saves an atomic plain-text Morgue dump (`user://morgues/morgue_<victory|loss>_<seed>_<ts>.txt`), and provides 1-click **Copy Morgue** and **Copy Seed** buttons (plus **Copy Seed** in Pause and **Daily Seed** in Character Creation for shared offline runs).
- **Automated CI, Release & Live Web Build:** Added `.github/workflows/ci.yml` (`./tools/test.sh` on every push/PR), `.github/workflows/pages.yml` (WebGL2 HTML5 deploy to https://sophiashadow.github.io/Abyssal-Sovereign/), and `.github/workflows/release.yml` (auto-packaging 4 platforms + publishing on `v*` tags).

---

## RC2 Audio, Mobile & Stability Fixes (Included)

### 1. Movement-Control Permanence & Android Orientation Reliability (`RC2-P0-1`, `RC2-P1-5`, `RC2-P1-7`)
- **Viewport-Locked Movement & Touch Dock:** Portrait `Stats ▾` now opens as a floating overlay panel below the top vital bar instead of displacing the map or bottom D-pad; Landscape touch places secondary HUD/actions inside a `ScrollContainer` above a permanently pinned 3×3 D-pad.
- **Logical Safe-Area Scaling & Rotation Rebuild:** Connected `get_viewport().size_changed` to rebuild cleanly on rotation/window resize; scaled `DisplayServer.get_display_safe_area()` from physical pixels into logical viewport units using `DisplayServer.window_get_size()` with mismatch guards and clamped insets.
- **Maximum Text-Scale (`1.75×`) & Compact Screen Adaptation:** Dynamically scales dock button fonts/heights and adapts column counts (`3` vs `4`) so every D-pad button, `Bag`, and `Menu` fits inside narrow portrait (`480x800`, `720x1280`) and landscape (`1024x600`, `1600x720`) viewports without scrolling offscreen.
- **Input & Focus Resilience:** Added `MapView.cancel_press()`, halted active travel/auto-explore on app pause/focus loss, added `is_instance_valid(overlay)` guards across movement handlers, and preserved Settings scroll position while properly rebuilding layouts when closing Settings via `[×]`, `Done`, `Esc`, or Android Back.

### 2. Quiet-by-Default Audio & Opt-In Footsteps (`RC2-P1-1`, `RC2-P1-2`, `RC2-P2-1`)
- **Disabled Ordinary Footsteps by Default:** `GameSettings.footstep_sounds` defaults to `false`, eliminating repetitive step noise on every tile while preserving combat, discovery, Spell/Relic, UI, ambience, and narrative audio.
- **Independent Persistent Toggle:** Added **Footstep sounds: on/off** in Settings (persists in `user://settings.cfg`, attenuated `-6.0 dB` when opted in, and always silenced during rest, travel, and auto-explore).
- **Audio Spam & Persistence Protection:** Added `MAX_SFX_PER_BATCH := 3` batch cap (always allowing `death`/`victory`), pause/resume zero-mute preservation, and type-safe `ConfigFile` loading (`load_from_path` / `save_to_path`) recovering cleanly from corrupted settings files.

### 3. Camera, Inventory & Interface Polish (`RC2-P1-6`, `RC2-P1-8`, `RC2-P2-2`)
- **Mobile Initial Zoom & Non-Destructive Recenter:** Mobile defaults to `camera_zoom = 1.5` for better initial room legibility; added **Fit** in the top bar and **Reset layout & view** in Pause/Settings to recenter zoom/modals cleanly without spending a turn.
- **Inventory Overflow & Comparison Fix:** Split `Sort`/`Show` and `Search` into two clean rows for narrow screens, enabled smart word-wrapping on item buttons, fixed `[▲]` vs `[▼]` mixed tradeoff detection, ellipsized long single-line compact HUD names, and cleared per-run UI state cleanly across successive runs.

### 4. Performance & Resource Hygiene (`RC2-P1-3`, `RC2-P1-4`)
- Eliminated per-turn `AudioManager.apply_settings()` calls, redundant `map.queue_redraw()`, and redundant Sphere `AtlasTexture` allocations inside `Main._refresh()` / `_update_hud()`.
- Eliminated idle per-frame array allocations in `VfxLayer.step()` when `not has_active()`, while guaranteeing the final cleanup redraw on VFX expiration.

---

## Remaining Human & Hardware Verification Gates

1. **Human Playtesting (`docs/PLAYTEST.md`):** Needed to validate updated desktop DCSS/WASD controls, keycap legibility, hover explainability, mobile touch ergonomics, Flow/Lyria soundtrack atmosphere, Initiate–Sovereign difficulty pacing, Depth 2 Vault Enumerator pressure, and Occultist/Ophite Binder early starts.
2. **Physical Device Runtimes (`NOT_RUN`):** Linux desktop binary (extracted tarball smoke) and simulated `480x800` / `540x1200` / `720x1280` / `1024x600` / `1280x720` / `1600x720` / `2340x1080` viewports passed; physical Android hardware rotation/cutouts/background-suspend, Windows runtime, and Web IndexedDB persistence remain `NOT_RUN`.
3. **Final `v1.0.0` External Gates:** External owner Android release keystore signing, optional future VENEFICA LUX live/studio stem swap, commissioned art backlog (`docs/ASSET_BACKLOG.md`), and `docs/OWNER_CANON_LEDGER.md` review.
