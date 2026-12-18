# Abyssal Sovereign — Product & Press Kit

## Tagline
**Descend the Seven Spheres. Bind the Seals. Pay the Cost of Illumination.**

## Elevator Pitch
**Abyssal Sovereign** is an original turn-based traditional roguelike crafted in Godot 4.7.2. Beneath the fallen city of Terra Tenebrae, players choose from 8 Origins and 8 Callings (`64` pairings), master `104` talents and `16` interactive Relics, sign perilous occult Contracts, and descend `28` procedural floors across Seven Planetary Spheres — playable live in either pixel-art **Tiles** mode or classic **Glyph** mode with bundled SIL OFL 1.1 occult typography, DCSS & WASD control presets, universal hover explanations, and a 16-track liturgical soundtrack, completely offline with permadeath.

## Overview
- **Genre:** Turn-based Traditional Roguelike / Dark Occult Fantasy
- **Version:** `v1.0.0-rc.2`+ (`main` playtest update: Modernization Pass, 16-track Flow/Lyria Soundtrack, & UX/Controls/Typography Overhaul)
- **Repository & Downloads:** https://github.com/sophiashadow/Abyssal-Sovereign ([Releases](https://github.com/sophiashadow/Abyssal-Sovereign/releases) · [Issues](https://github.com/sophiashadow/Abyssal-Sovereign/issues))
- **Platforms:** Linux (`x86_64`), Windows (`x86_64`), Android (`ARMv7`/`ARM64`), Web (`HTML5`/`PWA`)
- **Distribution Model:** Standalone offline packages; zero DRM, zero accounts, zero analytics, zero ads, zero IAP.

## Feature Highlights
- **True Deterministic Simulation:** Turn-based grid tactics, seeded generation, `SAVE_VERSION := 12` with `v1`–`v12` save compatibility, and strict separation of rules from UI (`231` automated tests / `5149` checks + adversarial UI bounds checks).
- **Deep Archetype Variety:** `8` Origins, `8` Callings, `104` talents across `24` trees, plus dynamic Veil/Mask stances under False Light pressure.
- **Seven Distinct Spheres:** Moon, Mercury, Venus, Sun, Mars, Jupiter, and Saturn — each with distinct visual tilesets, ambient soundscapes, Google Flow Music (Lyria 4) themes, elemental hazards, side branches, and Sphere bosses (`15` bosses/guardians across `86` monsters).
- **Tactical Equipment & Relics:** `165` base items, `46` affixes, `12` sets, `26` named artifacts, inline `[▲]/[▼]/[?]/[☠]` comparison indicators, and `16` Relics supporting repeatable Work and irreversible Transmutation.
- **Meaningful Consequences:** `18` NPCs, `8` competing institutions, `24` narrative threads, binding Contracts with explicit penalties, and four distinct Victory paths.
- **Modern Roguelike UX & Controls:** Switchable **DCSS / Vi** and **Modern WASD** presets, cautious `Tab` Auto-Fight, `Shift+Dir` corridor running, `Q` Quick-Use, `D` Quick-Drop, live keycaps displayed on buttons, docked sidebar minimap & Visible Threats roster, `?` Keybind & Legend Help, and universal hover/focus explanations across every UI element and explored map tile — alongside viewport-locked mobile Portrait & Landscape touch docks (`1.75×` text scale verified across `480x800`–`2340x1080`, Left-Handed flip, Android Back routing, `1.5×` default zoom + `Fit`).
- **Typography & Accessibility First:** Bundled SIL OFL 1.1 **Cinzel**, **Alegreya**, and **JetBrains Mono** fonts, real-time Tiles <-> Glyph toggle, colorblind palettes (`Deutan/Protan`, `Tritan`), `High Contrast`, text & tile scaling, camera zoom, `Reduced Motion`, `Instant Actions`, optional narrative framing banners, quiet-by-default footsteps, and full sound-off playability across 6 volume buses.

## Packaged Sizes (`v1.0.0-rc.2` Archive Reference) & System Guidance

- **Measured `v1.0.0-rc.2` Archive Sizes:**
  - Linux (`x86_64` portable `.tar.gz`): ~29 MB
  - Windows (`x86_64` portable `.zip`): ~38 MB
  - Web (`.zip`): ~11 MB
  - Android (`debug .apk`): ~57 MB
  - *(Note: On `main`, bundling 16 Flow/Lyria Ogg music stems (`48 MB`) + SIL OFL fonts increases Linux exported binary size to ~`121 MB` uncompressed; post-UX multi-platform `build/release/` archives have not yet been repackaged.)*
- **Minimum Runtime Requirements (Architecture Estimate — external Windows/Android/Web runtimes `NOT_RUN`):**
  - OpenGL ES 3.0 / GL Compatibility GPU or WebGL2 browser
  - ~200 MB free disk storage after extraction; ~512 MB available RAM

## Visual Showcase (`docs/screenshots/ux/` & `docs/screenshots/m9/`)

Refreshed on `main` via `tools/ui_smoke.gd` at Desktop (`1280x720`) and Mobile Portrait (`720x1280`):
- `docs/screenshots/ux/desktop/01_title.png` — Main Title, Cinzel/Alegreya typography, and procedural astrolabe backdrop
- `docs/screenshots/ux/desktop/04_game.png` — Desktop HUD with docked minimap, Visible Threats roster, and keycap buttons
- `docs/screenshots/ux/desktop/06_inventory.png` — Pack overlay with inline sprites, key hotkeys, and tradeoffs
- `docs/screenshots/ux/desktop/11_settings.png` — Tabbed Settings with DCSS/WASD control preset & tooltip delay options
- `docs/screenshots/ux/desktop/23_atlas.png` — Seven Spheres Atlas with woodcut institutional emblems
- `docs/screenshots/ux/mobile_portrait/13_game_touch.png` — Mobile Portrait Touch D-pad and collapsible HUD
- `docs/screenshots/m9/comparison/` — Before/After M8 -> M9 sprite & boss comparison sheets (`sheet_1_terrain_env.png` through `sheet_4_lighting_icons.png`)

## Content Advisory
Contains stylized dark-occult and liturgical themes, textual depictions of violence/penance, permanent character death (save deletion on run end), and configurable screen flash / shake (both adjustable down to `0.0` / off in Settings). Contains zero microtransactions, zero loot boxes, and zero online chat.
