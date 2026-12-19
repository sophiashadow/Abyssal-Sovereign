# Abyssal Sovereign — Credits, Licenses & Asset Provenance (`v1.0.0-rc.5`)

## Game Design, Simulation & Engineering
- **Project:** *Abyssal Sovereign* (Original Traditional Roguelike set beneath Terra Tenebrae)
- **Repository Content & Source:** All simulation logic (`src/core/`, `src/content/`, `src/gen/`, `src/sim/`, `src/persistence/`), UI (`src/ui/`), narrative copy (`content/presentation/`, `content/core/`), and build/verification generators (`tools/`) are original to this project unless noted below.

## Engine & Third-Party Software Notices

### Godot Engine (`4.7.2.stable`)
Abyssal Sovereign is built with **Godot Engine** (GL Compatibility renderer), distributed under the **MIT License**:

> Copyright (c) 2014-present Godot Engine contributors.  
> Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.  
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:  
> The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.  
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Additional third-party components bundled within Godot runtime export templates retain their respective permissive licenses as documented upstream by Godot Engine (`COPYRIGHT.txt`).

## Visual, Typography & Audio Asset Provenance
No third-party copyrighted artwork or music recordings were imported into this release candidate. Bundled UI typefaces use the **SIL Open Font License 1.1** (`assets/fonts/OFL_*.txt`). The `24` sound effects listed below come from **CC0 / royalty-free** libraries cleared for commercial use; their source archives are not redistributed — only the mastered `44.1 kHz` mono OGG outputs are bundled.

| Asset Class | Current Provenance Tag | Authoring Method | Release Status |
|---|---|---|---|
| **Bundled Typography (`Cinzel`, `Alegreya`, `JetBrains Mono`)** | `SIL OFL 1.1` (`approved`) | Open-source typefaces by Natanael Gama (Cinzel), Huerta Tipografica (Alegreya), and JetBrains (JetBrains Mono) | Bundled offline in `assets/fonts/` with full license texts |
| **Sprite Atlases & Icons (`13` atlases, `24` woodcut emblems, `7` launcher icons)** | `provisional_m9_asset` | Deterministic procedural generation via `tools/gen_sprites.py` (Python + Pillow + NumPy) | Upgraded in RC1 / active in current build; commissioned replacement targets documented in `docs/ASSET_BACKLOG.md` |
| **Combat, Interface & Narrative SFX (`24` `.ogg` files)** | `approved` (`cc0-kenney`, `sonniss-royaltyfree-gdc2026`) | Licensed CC0 / royalty-free recordings trimmed, RMS-mastered and encoded to `44.1 kHz` mono OGG via `tools/import_sfx.py` (`tools/sfx_mapping.json` records every source) | Active audio (`content/presentation/soundtrack_manifest.json`); ordinary footstep cues are disabled by default (`Settings -> Footstep sounds: on/off`) |
| **Sphere Ambience Loops (`7` `.ogg` loops)** | `provisional_m9_asset` | Procedural 8s seamless noise/harmonic bed synthesis + circular mastering via `tools/gen_audio.py` | Active audio (`content/presentation/soundtrack_manifest.json`) |
| **Music Stems (`16` `.ogg` context stems)** | `approved_flow_lyria` (`approved`, `google-flow-lyria-owner-generated`) | Owner-generated via Google Flow Music (Lyria 4, SynthID watermarked); trimmed, 3.0s crossfade-looped, and RMS-mastered to `-19.0 dBFS` via `tools/import_soundtrack.py` | Integrated across all 16 contexts (`content/presentation/soundtrack_manifest.json`); optional live VENEFICA LUX studio swap tracked in `soundtrack_manifest.json` |

### Licensed SFX Sources (`24` cues)

Per-cue supplier, license tag and original source filename are recorded in `content/presentation/asset_provenance.json` (`asset_id: sfx_*`), driven by `tools/sfx_mapping.json`.

- **Kenney** ([kenney.nl](https://kenney.nl/assets)) — packs `RPG Audio`, `Impact Sounds`, `UI Audio`, `Interface Sounds`; **CC0 1.0 (public domain)**, commercial use permitted, attribution optional. Supplies `11` cues: `melee_crit`, `boss_attack`, `ranged_fire`, `door_open`, `ui_click`, `ui_confirm`, `identify`, `mask_switch`, `death`, `step_stone`, `step_grate`.
- **Sonniss GameAudioGDC Bundle 2026** ([sonniss.com](https://sonniss.com/gameaudiogdc)) — parts `1–5`; **royalty-free, personal and commercial use without attribution**. Supplies `13` cues from: David Dumais Audio (Melee Weapons Sound Effects Pack 2), 344 Audio (Elemental Palette Designed Vol. 1), Epic Stock Media (Fantasy Game 2, HD Lock And Mechanism Sound Design Kit, Elemental Mutation Whooshes and Impacts), CB Sounddesign (Organic UI and Building Games SFX), Cinematic Sound Design (User Interface, Paper Foley), Alexander Kopeikin (100 kHz Designed Ice), and Sonic Bat (Music Boxes).

No Freesound or other attribution-required material is bundled.

All audio, image, and metadata contracts are machine-verified by `tests/test_m8_assets.gd`, `tests/test_m8_audio.gd`, and `docs/ASSET_REGISTRY.md`.
