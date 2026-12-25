# Abyssal Sovereign (`v1.0.0-rc.7`)

**An original turn-based traditional roguelike set in a sealed, seven-layered labyrinth beneath Terra Tenebrae.**

Abyssal Sovereign combines classical deterministic dungeon crawling, occult-medieval Gnostic theology, multi-faction contracts, and dual graphical/ASCII presentation — built with Godot `4.7.2` to run **100% offline** with zero accounts, ads, subscriptions, or telemetry.

> **Published Playtest Release (`v1.0.0-rc.7` Pre-Release; assets refreshed 2026-12-25):** No compiling or Godot install required! Download the prebuilt package below (including **Living Cosmology & Boss Phase II**, **Research Tiers 1–4** — Covenants, Rival Delvers, Fallen Exile Echoes, Oath-Burn Escape, Artifact Biographies, Post-Death Epilogue, Portcullis/Lever rooms, Codex Mastery Seals, Live Omniscience Replay Viewer, safe `user://mods/`, **Multi-Drop / Take-All QoL**, **16-track Google Flow Music / Lyria 4** soundtrack, and **DCSS/WASD Controls & Occult Typography**; verified with **`298/298` tests / `6,971` checks**). Windows runtime, Web IndexedDB persistence, physical Android RC2 re-testing, structured external human playtest rounds (`docs/PLAYTEST.md`), and external commissioned artwork (`provisional_m9_asset`) remain open prior to final `v1.0.0`.

---

## Quick Start — Play Now (Zero Build Required)

### Browser (GitHub Pages — Instant WebGL2 Playtest)
Play directly in Chrome/Firefox (offline PWA / IndexedDB saves once loaded):  
**https://sophiashadow.github.io/Abyssal-Sovereign/** *(automatically built & deployed from `main` via `.github/workflows/pages.yml`)*

### Linux (`x86_64` Portable Tarball)
Download the prebuilt Linux `x86_64` tarball (`GL Compatibility`, zero Godot install needed) and run it in one command:

```sh
curl -fL https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.7/abyssal-sovereign-v1.0.0-rc.7-linux-x86_64.tar.gz | tar -xz
cd abyssal-sovereign-v1.0.0-rc.7-linux-x86_64
./abyssal-sovereign.x86_64
```

Optional 1-step desktop menu + CLI install (`~/.local/bin/abyssal-sovereign`): run `./install.sh` inside the extracted folder (and `./uninstall.sh` to remove while keeping saves).

---

## Download Prebuilt Releases (`v1.0.0-rc.7`)

Grab direct files from [**GitHub Releases (`v1.0.0-rc.7`)**](https://github.com/sophiashadow/Abyssal-Sovereign/releases/tag/v1.0.0-rc.7) + [`SHA256SUMS.txt`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.7/SHA256SUMS.txt):

| Platform | Direct Download | Verification Status | Quick Start |
|---|---|---|---|
| **Linux (`x86_64`)** | [`abyssal-sovereign-v1.0.0-rc.7-linux-x86_64.tar.gz`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.7/abyssal-sovereign-v1.0.0-rc.7-linux-x86_64.tar.gz) | `298/298` tests (`6,971` checks), `ui_smoke` (`39/39` × 3), `ui_rc2_adversarial` (`40/40` × 2), & desktop binary smoke passed (`GL Compatibility`) | Extract tarball and run `./abyssal-sovereign.x86_64` (or `./install.sh`) |
| **Windows (`x86_64`)** | [`abyssal-sovereign-v1.0.0-rc.7-windows-x86_64.zip`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.7/abyssal-sovereign-v1.0.0-rc.7-windows-x86_64.zip) | Exported — Windows runtime **`NOT_RUN`** | Extract zip and launch `abyssal-sovereign.exe` |
| **Android (`ARMv7`/`ARM64`)** | [`abyssal-sovereign-v1.0.0-rc.7-android-debug.apk`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.7/abyssal-sovereign-v1.0.0-rc.7-android-debug.apk) | Leak-free APK exported & debug-signed; simulated `480x800`–`2340x1080` passed; physical phone re-test pending | Sideload APK via `adb install` or Android package installer |
| **Web (`HTML5` / `PWA`)** | [`abyssal-sovereign-v1.0.0-rc.7-web.zip`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.7/abyssal-sovereign-v1.0.0-rc.7-web.zip) | Exported — browser & IndexedDB runtime **`NOT_RUN`** | Extract and serve over HTTP (`python3 -m http.server 8080`), then open `http://localhost:8080/index.html` |

See [`docs/INSTALL.md`](docs/INSTALL.md) for OS save-directory locations, backup/recovery, upgrades (`v1`–`v15`), and uninstallation.

---

## What's New (`v1.0.0-rc.7`)

- **RC7 Stability & Release Refresh (2026-12-25):** Closed simulation exploits and tightened AI/pathing/ranged accuracy; added validated `.bak` save recovery and an incremental replay viewer; rebuilt and replaced all four RC7 platform packages plus `SHA256SUMS.txt`. GitHub Actions run [#6](https://github.com/sophiashadow/Abyssal-Sovereign/actions/runs/51816614180) passed the full automated test gate, all four exports, Linux headless binary smoke test, artifact upload, and GitHub Release publication. This is an RC7 asset refresh, not a new version tag. Physical Windows/Android/browser acceptance and external human playtesting remain open.
- **Complete Research-Driven Tiers 1–4 (`SAVE_VERSION := 15`):**
  - **Tactical AI & Ecology:** Multi-goal hazard-aware Dijkstra AI (`attack`/`flee`/`flank`/`protect`/`kite`, **−29.0%** soak time), delayed pressure-plate traps & `link_id`-coupled emitters, terrain-adaptive `ambush_choke`, and 11th room archetype `portcullis_chamber` with repeatable anti-crush `override_lever`.
  - **Discovery, Conducts & Mastery Seals:** Ranged/qualitative gear deltas, zero-leak unidentified base previews, `World.affix_memory` + `[low]`/`Inferior` duplicate tags, zero-spoiler **Unused Lifelines**, voluntary conducts (`no_damage`, `no_healing`, `melee_only`), and persistent zero-power **Codex Mastery Seals** (**Seals** tab).
  - **Cosmology, Covenants, Rivals & Experimental Systems:** Living Cosmology & Boss Phase II, Patron Covenants & Curse-Lock Bargains (`_show_covenants()`), autonomous coarse-tick Rival Delvers, opt-in Fallen Exile Echoes, causal Artifact Biographies (`Item.bio`), once-per-run `<= 35%` HP **Burn Oath** escape + `Auditor-Hunter`, and 15-turn immutable post-death **Aftermath** epilogue.
  - **Replay & Modding:** Live transient `Replay` recorder + post-run omniscience ASCII **Watch Replay** viewer (`SHA-256` verified), CLI `tools/replay_verify.gd`, safe opt-in `user://mods/` pack loader, and `tools/validate_mod.gd`.
  - **Bulk Inventory QoL:** **Multi-Drop** mode (`Drop Selected`, `Drop [low]`, `All`/`None`), **Take All Underfoot (N)**, search `"×"` clear, `[low]` badge legend, and live `_show_help()` hit-chance formula.
- **Verified Automatically:** **`298/298` automated tests (`6,971` checks)** (`./tools/verify.sh`), `tools/ui_smoke.gd` (`39 steps, 0 failures` across 3 viewports), and `tools/ui_rc2_adversarial.gd` (`40 steps, 0 failures` across desktop and portrait viewports).

- **DCSS & WASD Controls + Live Keycap Buttons:**
  - **Cautious Auto-Fight (`Tab`):** Executes 1 tactical step (melee adjacent threat, fire/throw equipped ranged/projectile, or safely approach) and automatically refuses below `35%` HP, while `entangled`/`bleeding`/impaired, or onto hazards/revealed traps.
  - **Corridor Run (`Shift+Direction`) & Faster Loops:** Classic `Shift+Dir` corridor running (stops at junctions, doors, stairs, loot, hazards, and foes), **`Shift+M` Full Dungeon Map** (legend, hover inspect, click-to-travel, & 1-click Points of Interest), `Q` Quick-Use top healing consumable, `Shift+G` Quick-Drop, `Shift+O` Atlas (`O` stays Auto-Explore), `Shift+X` Search, `Shift+C` / `1–6` Abilities, `Ctrl+L` log filter cycling, `?` Keybind & Legend Help, and `a`–`p` overlay selection hotkeys.
  - **WASD Reserved for Movement & Live Keycaps:** Neither preset binds any action to **`W` / `A` / `S` / `D`** — **WASD** (4-way), Arrows, Numpad, and Vi-keys (`h j k l y u b n`) all move out of the box, while switching to **WASD 8-Way** in **Settings -> Controls** adds `Q/E/Z/C` diagonals; action and modal buttons display their bound keycaps directly on the button face.
- **Universal "Explain Everything" Hover & Focus System (`TooltipLayer` + `Explain`):**
  - Hovering over *any* element in-game — tactical actions, `HP`/`Resource`/`XP`/`Subjugation` bars, stat & resistance chips, equipped weapon/ranged/Mask/Contract/status pills, Visible Threats roster rows, any explored dungeon tile (enemies, NPCs, items, traps, environmental hazards with elemental combo hints, stairs, portals, sanctuary/wall details), Settings options, Creation choices, Inventory items/badges, or Talents — displays a clean occult-ledger tooltip with keybind pill, effect breakdown, and tactical context.
  - Modals update a pinned explanation bar when navigating by keyboard focus (`Tab` / arrow keys).
- **Docked Minimap, Occult Typography & Desktop Tactical Hierarchy:**
  - **Bundled SIL OFL 1.1 Fonts (`assets/fonts/`):** *Cinzel* display titles, *Alegreya* + *Alegreya Italic* body/lore, and *JetBrains Mono* tabular numbers, keycaps, and Classic Glyph mode.
  - **Sidebar Rebalance:** Docked `MinimapView` in the desktop right sidebar with **`Map ⤢`** (`Shift+M`) / right-click expansion to a full interactive **Dungeon Map** (with terrain/hazard/loot/POI colors, glyph markers, hover inspection, and 1-click POI travel), an interactive **Visible Threats** roster (hover highlights map tile; click inspects/aims), grouped tactical actions + 3×2 Sheet Strip, and clickable log filter pills (`All | Combat | Dangers | Story`), while keeping RC2's viewport-locked mobile portrait/landscape touch dock intact.
- **Full 16-Track Liturgical Soundtrack (`685ecb5`):** Replaced all `16` temporary music loops with owner-generated **Google Flow Music (Lyria 4)** stems mastered to `-19.0 dBFS` RMS with 3.0s crossfades and Sanctuary region routing (`content/presentation/soundtrack_manifest.json`).
- **Licensed SFX Swap (`5ea43fe`):** All `24` procedural SFX cues replaced with trimmed, RMS-mastered `44.1 kHz` mono masters from Kenney CC0 (`11` cues) and Sonniss GDC 2026 royalty-free recordings (`13` cues) via `tools/import_sfx.py`; per-cue provenance tagged `approved` in `asset_provenance.json` and credited in `CREDITS_AND_LICENSES.md`.
- **UI Palette, Zoom & Sidebar Polish (`a9ccb9d`):** `LUX` magenta demoted from structural chrome to a rare occult accent (gold/ivory/blood structure), warmer title astrolabe, default desktop zoom `1.25×` (mobile `1.5×`), and a grouped Sheets strip so tactical actions stay primary.
- **Quiet-by-Default Audio & Mobile Touch Foundations (`v1.0.0-rc.2`):** Opt-in movement footsteps (off by default), `MAX_SFX_PER_BATCH := 3`, floating portrait `Stats ▾` drawer, permanently pinned 3×3 touch D-pad verified up to `1.75×` text scale across `480x800`–`2340x1080`, `Fit` recenter, and `SAVE_VERSION := 12` backwards-compatible saves.
- **Verified Automatically:** **`258/258` automated tests (`5410` checks)** (`./tools/test.sh`), `tools/ui_smoke.gd` (`39 steps, 0 failures` across 3 viewports), and `tools/ui_rc2_adversarial.gd` (`40 steps, 0 failures` across desktop, compact portrait, and landscape viewports).

---

## Screenshots (`main` UX Overhaul)

| Title & Occult Typography (`Cinzel` / `Alegreya`) | Desktop HUD, Docked Minimap & Live Keycaps |
|---|---|
| ![Title Screen](docs/screenshots/ux/desktop/01_title.png) | ![In-Game Desktop HUD](docs/screenshots/ux/desktop/04_game.png) |

| Pack Inspection & Equipment Tradeoffs | Mobile Portrait Touch Interface |
|---|---|
| ![Pack Overlay](docs/screenshots/ux/desktop/06_inventory.png) | ![Mobile Portrait Touch HUD](docs/screenshots/ux/mobile_portrait/13_game_touch.png) |

---

## Core Features

- **Deterministic Seeded Procedural Generation, Daily Seed & Morgue Files:** Every run seed generates `21` active dungeon floors per run (`7` main-spine floors + `14` randomly selected branch floors out of `28` total definitions) using `11` composable room archetypes, procedural traps/hazards/interactive sites, rolled item affixes (`46` affixes), per-run shuffled unknown consumable/scroll disguises, and a seeded `8`-thread narrative pool — sharing a seed reproduces the exact same labyrinth. Includes a 1-click **Daily Seed** (`daily:YYYY-MM-DD`), in-run **Copy Seed**, and automatic end-of-run plain-text **Morgue File** export (`user://morgues/` + **Final Moments** cause-of-death log & **Copy Morgue** button).
- **Deep Character Creation:** `8` Origins × `8` Callings (`64` combinations) and `104` talents across `24` talent trees, including Veil-Touched affinities and Mask stances.
- **Seven Planetary Spheres (`28` Floors):** Descend from *Sphere 1 — Moon* through *Saturn*, spanning `86` monsters (`76` archetypes + `15` Sphere guardians and bosses) and side branches.
- **Occult Ars Moriendi & Gear:** `165` base items, `46` affixes, `12` equipment sets, `26` named artifacts, `16` interactive Relics (repeatable Relic Work vs irreversible Transmutation), and inline `[▲]/[▼]/[?]/[☠]` inventory comparison tags.
- **Living Labyrinth & Contracts:** `18` persistent NPCs, `8` competing institutions, `24` narrative threads, binding Contracts with vows and breaking penalties, and four distinct Victory endings alongside permanent death.
- **Four Difficulty Profiles:** **Initiate**, **Exile** (canonical baseline), **Adversary**, and **Sovereign** — adjusting foe density, squad tightness, elite count, and item cadence without artificial stat multipliers.
- **Dual Presentation, Typography & Accessibility:**
  - Switch live between **Tiles** mode (`13` pixel-art atlases, `24` woodcut emblems, radial lantern lighting) and **Glyph** mode (`JetBrains Mono` / `CP437`-inspired traditional ASCII/symbol rendering), paired with bundled SIL OFL 1.1 **Cinzel** and **Alegreya** UI typography.
  - Supports **WASD** (4-way or 8-way with `Q/E/Z/C`, zero actions bound to `W/A/S/D`), Arrows, Numpad, and **DCSS / Vi-keys** (`h/j/k/l/y/u/b/n`, `Tab` Auto-Fight, `Shift+Dir` Run) with live keycaps on buttons, always-accessible **Wait / Advance Turn** (`Space` / `.` / `Numpad 5` / `Wait` button, plus an automatic contextual `Wait 1 Turn` bar whenever shackled/`Pinned`), universal hover/focus explanations (`?` for Help, `a`–`p` overlay hotkeys), mouse click-to-travel (`MapView` & docked `MinimapView`), dedicated zero-scroll mobile **Portrait** and **Landscape** touch docks (optional **Left-Handed** flip), collapsible `Stats ▾` drawer, Android Back routing, text/tile scaling, camera zoom, **Reduced Motion**, **Instant Actions**, **High Contrast**, and **Deutan/Protan** + **Tritan** color filters.
- **Offline Liturgical Soundscape:** `47` mastered `44.1 kHz` `.ogg` audio assets across 6 independent volume buses (`Master`, `Music`, `Ambience`, `Combat`, `Interface`, `Narrative`), including all `16` owner-generated **Google Flow Music (Lyria 4)** context stems (`approved_flow_lyria`); ordinary footsteps are disabled by default with an opt-in **Footstep sounds** toggle in Settings, and the full game is playable at 100% silent mute.
- **Camera & View Recovery:** Mobile starts at `1.5×` camera zoom for portrait clarity, with quick **Z- / Fit / Z+** controls and **Pause / Settings -> Reset layout & view** (`0` turns spent).
- **Save Reliability:** Deterministic turn simulation with Save Version `15` and backwards-compatible `v1`–`v15` migrations ([`docs/INSTALL.md`](docs/INSTALL.md)).

---

## Playtesting & Bug Reports

Structured external human playtesting has **not yet been conducted** (following initial owner smoke testing on `v1.0.0-rc.1` that drove the RC2 audio and mobile layout fixes) — external feedback on early balance (especially Depth 2 *The Vault Enumerator*, Occultist/Ophite Binder starts, and Initiate–Sovereign pacing), touch ergonomics, and accessibility modes is actively welcome:

- Read the controls primer, tactical guide, accessibility matrix, and questionnaire in [**`docs/PLAYTEST.md`**](docs/PLAYTEST.md).
- Report bugs or share playtest feedback on [**GitHub Issues**](https://github.com/sophiashadow/Abyssal-Sovereign/issues) (include version, platform/resolution, seed, Origin/Calling, difficulty profile, floor/turn, and reproduction steps).

---

## Building, Testing & Packaging from Source (Optional — Contributors)

Players do **not** need Godot installed — use the prebuilt releases above. For contributors working from source (Godot `4.7.2.stable`, `GL Compatibility`), a helper script fetches the exact pinned Linux binary into `.tools/godot` automatically:

```sh
# Fetch pinned Godot 4.7.2.stable locally into .tools/godot (add --templates for exports, --run to launch)
./tools/setup_godot.sh --run

# Run the full automated unit, determinism, save-migration, content, audio, asset, UX, & stability suite (298+ tests)
./tools/test.sh

# Run full regression + UI smoke + adversarial UI bounds checks + platform exports
./tools/verify.sh --exports

# Export and package portable RC archives + SHA256SUMS into build/release/
./tools/package_rc.sh v1.0.0-rc.7
```

GitHub Actions automation (`.github/workflows/`):
- `ci.yml` runs `./tools/verify.sh` automatically on every push/PR to `main`: the headless test suite, the UI smoke at three viewports, and the adversarial UI suite (under xvfb).
- `pages.yml` builds and deploys the HTML5 WebGL2 build to GitHub Pages on `main` pushes.
- `release.yml` runs tests, packages all 4 platforms + `SHA256SUMS.txt`, and smoke-tests the Linux tarball. A `v*` tag push publishes a release; `workflow_dispatch` accepts `version_tag` and `publish_release` inputs, allowing an artifact-only dry run (`false`) or an explicit create/update of the selected GitHub Release (`true`).

Optional tooling in `tools/`:
- `python3 tools/gen_sprites.py` — regenerate sprite atlases, woodcut emblems, and launcher icons.
- `python3 tools/gen_audio.py` — regenerate RMS-mastered offline `.ogg` SFX and ambience loops.
- `python3 tools/import_soundtrack.py` — trim, loop-crossfade, RMS-master, and register Google Flow Music stems.
- `./tools/m7_run.sh` / `tools/m8_perf_bench.gd` / `tools/ui_smoke.gd` / `tools/ui_rc2_adversarial.gd` — deterministic balance soaks, benchmarks, and multi-viewport UI / adversarial bounds verification.

---

## Privacy, Credits & Licenses

- **Privacy:** 100% offline single-player software — zero telemetry, zero analytics, zero ads, and zero accounts. All saves stay local under your OS `user://` directory. See [`docs/release/PRIVACY.md`](docs/release/PRIVACY.md).
- **Engine & Asset Notices:** Powered by Godot Engine `4.7.2` (MIT License) with bundled SIL OFL 1.1 typography (`Cinzel`, `Alegreya`, `JetBrains Mono` in `assets/fonts/`). Bundled sprites and Sphere ambience remain project-original procedural assets (`provisional_m9_asset`); the `24` SFX cues (`approved`) were re-mastered from Kenney CC0 and Sonniss GDC 2026 royalty-free recordings, and all `16` liturgical soundtrack stems (`approved_flow_lyria`) are owner-generated via Google Flow Music (Lyria 4). No unlicensed third-party media is bundled. See [`docs/release/CREDITS_AND_LICENSES.md`](docs/release/CREDITS_AND_LICENSES.md).

---

## Documentation Index

- [`docs/INSTALL.md`](docs/INSTALL.md) — Installation, uninstallation, OS `user://` save paths, backup/recovery, and upgrade compatibility
- [`docs/PLAYTEST.md`](docs/PLAYTEST.md) — External human playtest & accessibility guide
- [`docs/release/`](docs/release/) — `RELEASE_NOTES.md`, `PRODUCT_KIT.md`, `PRIVACY.md`, `CREDITS_AND_LICENSES.md`, `ITCH_IO_LAUNCH_KIT.md` (free/PWYW launch checklist, copy/paste page copy, trailer and community-post templates)
- [`ARCHITECTURE.md`](ARCHITECTURE.md) & [`DESIGN.md`](DESIGN.md) — Layer boundaries (`core`, `content`, `gen`, `sim`, `persistence`, `ui`), mechanics, and balance findings
- [`ROADMAP.md`](ROADMAP.md), [`docs/M9_REPORT.md`](docs/M9_REPORT.md), [`docs/RC2_DEFECT_REGISTER.md`](docs/RC2_DEFECT_REGISTER.md), [`docs/RC2_REPORT.md`](docs/RC2_REPORT.md), & [`docs/RELEASE_CHECKLIST.md`](docs/RELEASE_CHECKLIST.md) — Milestone history, defect register, verification results, and open `v1.0.0` release gates
