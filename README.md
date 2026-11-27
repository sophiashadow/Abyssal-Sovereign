# Abyssal Sovereign (`v1.0.0-rc.2`)

**An original turn-based traditional roguelike set in a sealed, seven-layered labyrinth beneath Terra Tenebrae.**

Abyssal Sovereign combines classical deterministic dungeon crawling, occult-medieval Gnostic theology, multi-faction contracts, and dual graphical/ASCII presentation — built with Godot `4.7.2` to run **100% offline** with zero accounts, ads, subscriptions, or telemetry.

> **Release Candidate Status:** `v1.0.0-rc.2` (stabilization & mobile usability pass over `v1.0.0-rc.1`) is built locally on `main` (`build/release/`) awaiting owner verification and publication (`docs/RC2_REPORT.md`). Windows runtime, Web IndexedDB persistence, physical Android RC2 re-testing, structured human playtest rounds (`docs/PLAYTEST.md`), external commissioned artwork (`provisional_m9_asset`), and original VENEFICA LUX music stems (`placeholder_liturgical_temp`) remain open prior to final `v1.0.0`.

---

## Download Builds (`v1.0.0-rc.2` / GitHub Releases)

Check [**GitHub Releases**](https://github.com/sophiashadow/Abyssal-Sovereign/releases) (or locally staged `build/release/` packages + `SHA256SUMS.txt`):

| Platform | Package | Verification Status | Quick Start |
|---|---|---|---|
| **Linux (`x86_64`)** | `abyssal-sovereign-v1.0.0-rc.2-linux-x86_64.tar.gz` | Automated launch, UI smoke, & adversarial UI checks passed (`GL Compatibility`) | Extract tarball, `chmod +x abyssal-sovereign.x86_64`, run `./abyssal-sovereign.x86_64` |
| **Windows (`x86_64`)** | `abyssal-sovereign-v1.0.0-rc.2-windows-x86_64.zip` | Exported — Windows runtime **`NOT_RUN`** | Extract zip and launch `abyssal-sovereign.exe` |
| **Android (`ARMv7`/`ARM64`)** | `abyssal-sovereign-v1.0.0-rc.2-android-debug.apk` | Leak-free APK exported & debug-signed; simulated `480x800`–`2340x1080` passed; physical phone RC2 re-test pending | Sideload APK via `adb install` or Android package installer |
| **Web (`HTML5` / `PWA`)** | `abyssal-sovereign-v1.0.0-rc.2-web.zip` | Exported — browser & IndexedDB runtime **`NOT_RUN`** | Extract and serve over HTTP (`python3 -m http.server 8080`), then open `http://localhost:8080/index.html` |

See [`docs/INSTALL.md`](docs/INSTALL.md) for OS save-directory locations, backup/recovery, upgrades (`v1`–`v12`), and uninstallation.

---

## What's New in `v1.0.0-rc.2`

- **Quiet-by-Default Audio & Opt-In Footsteps:** Ordinary movement footsteps are disabled by default (`Settings -> Footstep sounds: on/off`, attenuated `-6.0 dB` when opted in, and silenced during rest/travel/auto-explore), paired with a per-batch SFX spam cap (`MAX_SFX_PER_BATCH := 3`) while preserving combat, Relic, discovery, UI, ambience, and narrative cues.
- **Permanent Viewport-Locked Mobile Controls:** Floating portrait `Stats ▾` drawer, landscape `ScrollContainer` above a permanently pinned 3×3 D-pad, logical safe-area scaling and `_on_viewport_resized()` rotation rebuilds, and dynamic dock clamping up to `1.75×` text scale across `480x800`–`2340x1080`.
- **Camera, Inventory & Reliability Polish:** Mobile `1.5×` default zoom, non-destructive `Fit` and **Reset layout & view** (`0` turns spent), 2-row wrapping Inventory with fixed `[▲]/[▼]` tradeoff detection, Settings scroll/rebuild preservation, focus-loss input cleanup, corruption-resilient settings loading, and a zero-allocation idle fast-path in `VfxLayer`.
- **Adversarial Verification:** Verified with `221/221` automated tests (`4998` checks) and `tools/ui_rc2_adversarial.gd` (`40 steps, 0 failures` across 5 desktop, landscape, and compact portrait viewports).

---

## Screenshots (`v1.0.0-rc.2`)

| Title & Woodcut Crest | Dungeon & Radial Lantern Light |
|---|---|
| ![Title Screen](docs/screenshots/m9/desktop/01_title.png) | ![In-Game Tiles Mode](docs/screenshots/m9/desktop/04_game.png) |

| Seven Spheres Atlas | Mobile Portrait Touch Interface |
|---|---|
| ![Seven Spheres Atlas](docs/screenshots/m9/desktop/23_atlas.png) | ![Mobile Portrait Touch HUD](docs/screenshots/m9/mobile_portrait/13_game_touch.png) |

---

## Core Features

- **Deep Character Creation:** `8` Origins × `8` Callings (`64` combinations) and `104` talents across `24` talent trees, including Veil-Touched affinities and Mask stances.
- **Seven Planetary Spheres (`28` Floors):** Descend from *Sphere 1 — Moon* through *Saturn*, spanning `86` monsters (`76` archetypes + `15` Sphere guardians and bosses) and side branches.
- **Occult Ars Moriendi & Gear:** `165` base items, `46` affixes, `12` equipment sets, `26` named artifacts, `16` interactive Relics (repeatable Relic Work vs irreversible Transmutation), and inline `[▲]/[▼]/[?]/[☠]` inventory comparison tags.
- **Living Labyrinth & Contracts:** `18` persistent NPCs, `8` competing institutions, `24` narrative threads, binding Contracts with vows and breaking penalties, and four distinct Victory endings alongside permanent death.
- **Four Difficulty Profiles:** **Initiate**, **Exile** (canonical baseline), **Adversary**, and **Sovereign** — adjusting foe density, squad tightness, elite count, and item cadence without artificial stat multipliers.
- **Dual Presentation & Accessibility:**
  - Switch live between **Tiles** mode (`13` pixel-art atlases, `24` woodcut emblems, radial lantern lighting) and **Glyph** mode (`CP437`-inspired traditional ASCII/symbol rendering).
  - Supports desktop keyboard/mouse (Arrows, Vi-keys, Numpad, rebindable shortcuts), dedicated zero-scroll mobile **Portrait** and **Landscape** touch docks (optional **Left-Handed** flip), collapsible `Stats ▾` drawer, Android Back routing, text/tile scaling, camera zoom, **Reduced Motion**, **Instant Actions**, **High Contrast**, and **Deutan/Protan** + **Tritan** color filters.
- **Offline Liturgical Soundscape:** `47` mastered `44.1 kHz` `.ogg` audio assets across 6 independent volume buses (`Master`, `Music`, `Ambience`, `Combat`, `Interface`, `Narrative`); ordinary footsteps are disabled by default with an opt-in **Footstep sounds** toggle in Settings, and the full game is playable at 100% silent mute.
- **Camera & View Recovery:** Mobile starts at `1.5×` camera zoom for portrait clarity, with quick **Z- / Fit / Z+** controls and **Pause / Settings -> Reset layout & view** (`0` turns spent).
- **Save Reliability:** Deterministic turn simulation with Save Version `12` and backwards-compatible `v1`–`v12` migrations ([`docs/INSTALL.md`](docs/INSTALL.md)).

---

## Playtesting & Bug Reports

Structured external human playtesting has **not yet been conducted** (following initial owner smoke testing on `v1.0.0-rc.1` that drove the RC2 audio and mobile layout fixes) — external feedback on early balance (especially Depth 2 *The Vault Enumerator*, Occultist/Ophite Binder starts, and Initiate–Sovereign pacing), touch ergonomics, and accessibility modes is actively welcome:

- Read the controls primer, tactical guide, accessibility matrix, and questionnaire in [**`docs/PLAYTEST.md`**](docs/PLAYTEST.md).
- Report bugs or share playtest feedback on [**GitHub Issues**](https://github.com/sophiashadow/Abyssal-Sovereign/issues) (include version, platform/resolution, seed, Origin/Calling, difficulty profile, floor/turn, and reproduction steps).

---

## Building, Testing & Packaging from Source (Godot `4.7.2`)

Requires **Godot `4.7.2.stable`** (`GL Compatibility` renderer). All development and test workflows operate completely offline:

```sh
# Run the full automated unit, determinism, save-migration, content, audio, asset, & stability test suite (221 tests)
./tools/test.sh

# Run full regression + UI smoke + adversarial UI bounds checks + platform exports
./tools/verify.sh --exports

# Export and package portable RC2 archives + SHA256SUMS into build/release/
./tools/package_rc.sh v1.0.0-rc.2
```

Optional tooling in `tools/`:
- `python3 tools/gen_sprites.py` — regenerate sprite atlases, woodcut emblems, and launcher icons.
- `python3 tools/gen_audio.py` — regenerate RMS-mastered offline `.ogg` SFX, ambience loops, and temporary music stems.
- `./tools/m7_run.sh` / `tools/m8_perf_bench.gd` / `tools/ui_smoke.gd` / `tools/ui_rc2_adversarial.gd` — deterministic balance soaks, benchmarks, and multi-viewport UI / adversarial bounds verification.

---

## Privacy, Credits & Licenses

- **Privacy:** 100% offline single-player software — zero telemetry, zero analytics, zero ads, and zero accounts. All saves stay local under your OS `user://` directory. See [`docs/release/PRIVACY.md`](docs/release/PRIVACY.md).
- **Engine & Asset Notices:** Powered by Godot Engine `4.7.2` (MIT License). All currently bundled sprites/SFX/ambience (`provisional_m9_asset`) and temporary music stems (`placeholder_liturgical_temp`) are project-original procedural assets with zero unauthorized third-party media. See [`docs/release/CREDITS_AND_LICENSES.md`](docs/release/CREDITS_AND_LICENSES.md).

---

## Documentation Index

- [`docs/INSTALL.md`](docs/INSTALL.md) — Installation, uninstallation, OS `user://` save paths, backup/recovery, and upgrade compatibility
- [`docs/PLAYTEST.md`](docs/PLAYTEST.md) — External human playtest & accessibility guide
- [`docs/release/`](docs/release/) — `RELEASE_NOTES.md`, `PRODUCT_KIT.md`, `PRIVACY.md`, `CREDITS_AND_LICENSES.md`
- [`ARCHITECTURE.md`](ARCHITECTURE.md) & [`DESIGN.md`](DESIGN.md) — Layer boundaries (`core`, `content`, `gen`, `sim`, `persistence`, `ui`), mechanics, and balance findings
- [`ROADMAP.md`](ROADMAP.md), [`docs/M9_REPORT.md`](docs/M9_REPORT.md), [`docs/RC2_DEFECT_REGISTER.md`](docs/RC2_DEFECT_REGISTER.md), [`docs/RC2_REPORT.md`](docs/RC2_REPORT.md), & [`docs/RELEASE_CHECKLIST.md`](docs/RELEASE_CHECKLIST.md) — Milestone history, defect register, verification results, and open `v1.0.0` release gates
