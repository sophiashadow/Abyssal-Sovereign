# Abyssal Sovereign — Credits, Licenses & Asset Provenance (`v1.0.0-rc.4`)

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
No third-party copyrighted artwork, sound effects, or music recordings were imported into this release candidate. Bundled UI typefaces use the **SIL Open Font License 1.1** (`assets/fonts/OFL_*.txt`).

| Asset Class | Current Provenance Tag | Authoring Method | Release Status |
|---|---|---|---|
| **Bundled Typography (`Cinzel`, `Alegreya`, `JetBrains Mono`)** | `SIL OFL 1.1` (`approved`) | Open-source typefaces by Natanael Gama (Cinzel), Huerta Tipografica (Alegreya), and JetBrains (JetBrains Mono) | Bundled offline in `assets/fonts/` with full license texts |
| **Sprite Atlases & Icons (`13` atlases, `24` woodcut emblems, `7` launcher icons)** | `provisional_m9_asset` | Deterministic procedural generation via `tools/gen_sprites.py` (Python + Pillow + NumPy) | Upgraded in RC1 / active in current build; commissioned replacement targets documented in `docs/ASSET_BACKLOG.md` |
| **Combat, Interface & Narrative SFX (`24` `.ogg` files)** | `provisional_m9_asset` | Procedural synthesis & 44.1 kHz RMS mastering via `tools/gen_audio.py` + `ffmpeg` | Active audio (`content/presentation/soundtrack_manifest.json`); ordinary footstep cues are disabled by default (`Settings -> Footstep sounds: on/off`) |
| **Sphere Ambience Loops (`7` `.ogg` loops)** | `provisional_m9_asset` | Procedural 8s seamless noise/harmonic bed synthesis + circular mastering via `tools/gen_audio.py` | Active audio (`content/presentation/soundtrack_manifest.json`) |
| **Music Stems (`16` `.ogg` context stems)** | `approved_flow_lyria` (`approved`, `google-flow-lyria-owner-generated`) | Owner-generated via Google Flow Music (Lyria 4, SynthID watermarked); trimmed, 3.0s crossfade-looped, and RMS-mastered to `-19.0 dBFS` via `tools/import_soundtrack.py` | Integrated across all 16 contexts (`content/presentation/soundtrack_manifest.json`); optional live VENEFICA LUX studio swap tracked in `soundtrack_manifest.json` |

All audio, image, and metadata contracts are machine-verified by `tests/test_m8_assets.gd`, `tests/test_m8_audio.gd`, and `docs/ASSET_REGISTRY.md`.
