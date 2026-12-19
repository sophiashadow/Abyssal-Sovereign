# Abyssal Sovereign — External Human Playtest & Accessibility Guide (`main` over `v1.0.0-rc.6`)

**Status:** Owner exploratory smoke on `v1.0.0-rc.1` drove `v1.0.0-rc.2` audio/mobile fixes, followed by the **Quality & Modernization Pass**, full **16-track Google Flow Music (Lyria 4)** soundtrack integration (`685ecb5`), the **Modern UI, DCSS/WASD Controls, Universal Hover Explainability & Occult Typography Overhaul**, the `v1.0.0-rc.3` release, the `v1.0.0-rc.4` version bump, and later `main` commits (full-floor Dungeon Map, sim-audit parity fixes, difficulty pass, UX clarity / web-audio pass, UI palette/zoom/sidebar polish, licensed CC0/Sonniss SFX swap); **structured external human playtesting has not yet been run.**  
All automated balance figures (`balance/` and `docs/M9_REPORT.md`) come from deterministic bot policies (`baseline`, `explorer`, `narrative`, `specialist`), and UI geometry checks come from simulated viewports (`tools/ui_smoke.gd`, `tools/ui_rc2_adversarial.gd`). Human playtesting on physical desktop and Android hardware is invited before tuning difficulty profiles, finalizing Depth 2 Vault Enumerator pressure, replacing provisional sprites (`provisional_m9_asset`), or promoting to `v1.0.0`.

---

## 1. Downloads, Platform Support & Installation (`v1.0.0-rc.6`)

Download prebuilt archives directly from [**GitHub Releases (`v1.0.0-rc.6`)**](https://github.com/sophiashadow/Abyssal-Sovereign/releases/tag/v1.0.0-rc.6) + [`SHA256SUMS.txt`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.6/SHA256SUMS.txt), or play the live WebGL2 build on **GitHub Pages**: **https://sophiashadow.github.io/Abyssal-Sovereign/** (**no Godot install or compiling needed**):

**Linux 1-command run:**
```sh
curl -fL https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.6/abyssal-sovereign-v1.0.0-rc.6-linux-x86_64.tar.gz | tar -xz
cd abyssal-sovereign-v1.0.0-rc.6-linux-x86_64 && ./abyssal-sovereign.x86_64
```
*(Or run `./install.sh` inside that folder for a desktop menu icon + `~/.local/bin/abyssal-sovereign` launcher.)*

| Platform | Prebuilt Download | Verification Status | Launch & Install |
|---|---|---|---|
| **Linux (x86_64)** | [`abyssal-sovereign-v1.0.0-rc.6-linux-x86_64.tar.gz`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.6/abyssal-sovereign-v1.0.0-rc.6-linux-x86_64.tar.gz) | `258/258` tests ( `5410` checks), `ui_smoke` (`39/39`), `ui_rc2_adversarial` (`40/40`), & tarball binary smoke passed (`GL Compatibility`) | Extract tarball and run `./abyssal-sovereign.x86_64` (or `./install.sh`) |
| **Windows (x86_64)** | [`abyssal-sovereign-v1.0.0-rc.6-windows-x86_64.zip`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.6/abyssal-sovereign-v1.0.0-rc.6-windows-x86_64.zip) | Exported — runtime **`NOT_RUN`** on Windows | Extract zip to any folder and launch `abyssal-sovereign.exe` |
| **Android (ARMv7 / ARM64)** | [`abyssal-sovereign-v1.0.0-rc.6-android-debug.apk`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.6/abyssal-sovereign-v1.0.0-rc.6-android-debug.apk) | APK exported & leak-free; simulated `480x800`–`2340x1080` passed; physical device RC2 re-test pending | Enable "Install unknown apps" / sideload debug APK via `adb install abyssal-sovereign-v1.0.0-rc.6-android-debug.apk` |
| **Web (HTML5 / PWA)** | [`abyssal-sovereign-v1.0.0-rc.6-web.zip`](https://github.com/sophiashadow/Abyssal-Sovereign/releases/download/v1.0.0-rc.6/abyssal-sovereign-v1.0.0-rc.6-web.zip) | Exported — browser & IndexedDB runtime **`NOT_RUN`** | Extract zip and serve over local HTTP (e.g. `python3 -m http.server 8080`), then open `http://localhost:8080/index.html` (avoid `file://`) |

Full install, uninstall, OS save locations, and upgrade notes live in `docs/INSTALL.md`. *(Contributors wanting to run/modify source can fetch Godot `4.7.2.stable` automatically with `./tools/setup_godot.sh --run`.)*

---

## 2. Core Controls

### Desktop (Keyboard + Mouse — Live Keycaps & Universal Hover Help)
- **Control Presets & Keycaps:** **WASD** (4-way), Arrows, Numpad, and Vi-keys (`h/j/k/l/y/u/b/n`) all move out of the box with **zero actions bound to `W/A/S/D`**. Choose **DCSS / Vi + WASD** (default) or **WASD 8-Way** (`WASD` + `Q E Z C` diagonals) under **Settings -> Controls -> Key preset**, and rebind other actions in **Settings -> Shortcuts**. Movement, wait, stairs, talent hotkeys `1–6`, overlay list hotkeys `a–p`, and `Esc` are fixed. Action buttons display their active keycaps directly on the button face.
- **Universal Hover & Focus Explainability:** Hover over *anything* in-game — tactical buttons, `HP`/`Resource`/`XP`/`Subjugation` bars, stat & resistance chips, equipped weapons/Mask/Contract/status pills, **Visible Threats** rows, any explored map tile, Creation choices, Settings, Items, or Talents — to read an occult-ledger tooltip with keybind pill and tactical effects. Navigating inside modals via keyboard updates a pinned bottom explanation bar.
- **Docked Minimap & Visible Threats Roster:** Desktop docks the tactical minimap in the right sidebar (click any visited tile to travel) alongside a live **Visible Threats** list (hover a foe to highlight its tile on the map; click to inspect/aim).

| Action | Default (**DCSS / Vi + WASD**) | **WASD 8-Way** Override | Notes |
|---|---|---|---|
| Move / Bump-Attack | Arrows, Numpad `1–4,6–9`, `WASD` (4-way), or Vi (`hjklyubn`) | `WASD` + `Q/E/Z/C` (plus Arrows/Numpad) | `W/A/S/D` never bound to non-movement actions |
| Corridor Run (8 directions) | `Shift + Direction` | `Shift + Direction` | Runs cleanly down halls; stops at branches, doors, stairs, loot, traps/hazards, or threats |
| Wait / Advance Turn | `Space`, `.`, or Numpad `5` | `Space`, `.`, or Numpad `5` | Passes one turn (essential when shackled / `Pinned`) |
| Auto-Fight (`Fight`) | `Tab` | `Tab` | Cautious 1-step tactical attack/shot/approach; stops below `35%` HP, while impaired, or before hazards/traps |
| Auto-Explore (`Auto`) | `O` | `O` | Explores unexplored tiles cleanly; stops on foe, loot, stairs, or threat |
| Pick Up Item (`Get`) | `G` (or `,`) | `G` (or `,`) | Picks up floor item; button highlights when standing on loot |
| Inventory (`Bag`) | `I` | `I` | Equip, use, drop, compare (`[▲]`/`[▼]`), identify (`[?]`), relic work |
| Quick-Use Healing (`Heal`) | `Q` | `H` | Uses your highest-priority healing consumable in one keypress |
| Quick-Drop (`Drop`) | `Shift+G` | `Y` | Opens quick item drop list (`a`–`p` hotkeys) |
| Rest (`Rest`) | `R` (or `Shift+5`) | `R` (or `Shift+5`) | Rests safely until healed or interrupted by danger |
| Look / Examine (`Look`) | `X` | `X` | Move cursor or hover/click any tile; `Tab` cycles visible targets, `Enter` travels |
| Character & Talents (`Build`) | `C` | `U` | Spend trait/talent points (`[▲]` when points available) |
| Active Abilities (`Act`) | `Shift+C` (or `1–6`) | `B` (or `1–6`) | Cast learned active abilities |
| Fire Ranged / Throw (`Fire`) | `F` | `F` | Enter Aim Mode (`Tab`/click target, `Enter`/`Fire` confirm, `Esc` cancel) |
| Search Nearby (`Srch`) | `Shift+X` | `J` | Searches adjacent tiles for hidden traps/caches |
| Use / Interact (`Use`) | `E` | `N` | Open vaults/gates, read caches, speak with NPCs, trade, witness shrines |
| Descend / Ascend (`Stairs`) | `>` / `<` or `Stairs` button | `>` / `<` or `Stairs` button | Traverse stairs/branch portals when standing on them |
| Masks (Mask-stance callings) | `M` | `M` | Switch active Mask stance; highlights when False Light risk is high |
| Dungeon Floor Map (`Map ⤢`) | `Shift+M` | `Shift+M` | Full-floor explored map with legend, hover inspect, & 1-click POIs (right-click minimap also opens) |
| Atlas / People / Threads / Codex | `Shift+O` / `P` / `T` / `Z` | `Shift+O` / `P` / `T` (`K` Codex) | Track Seven Spheres, NPCs/institutions, narrative threads, codex |
| Controls & Legend Help (`Help`) | `?` | `?` | Quick keybind & glyph/status legend modal |
| Log Filter / Pause / Back | `Ctrl+L` / `Esc` | `Ctrl+L` / `Esc` | `Ctrl+L` or log pills filter (`All/Combat/Dangers/Story`); `Esc` closes/cancels/pauses |
| Overlay List Hotkeys | `a`–`p` | `a`–`p` | Lettered instant selection inside open overlays (Inventory, Pack, Acts, People, etc.) |

### Mobile / Touch Interface
- **Portrait Layout:** Fixed zero-scroll layout with compact top vital bar + floating `Stats ▾` drawer, player-centered map viewport (`Fit` recenter button in quick bar), bounded log strip, and fixed bottom touch dock (3×3 D-pad + action grid). Enable **Left-Handed** in Settings to mirror sides.
- **Landscape Touch Layout:** Secondary HUD, `Stats ▾` drawer, and action grid scroll independently above a permanently pinned 3×3 D-pad.
- **Contextual Mode Bars & Recovery:** Aim Mode (`Next / Confirm / Cancel`), Look Mode (`Done Looking`), Auto/Travel (`Stop`), and **Pause / Settings -> Reset layout & view** (`Fit` in top bar).
- **Android Back Button:** Closes active overlays, cancels Look/Aim mode, stops Auto-Explore/Travel, or opens the Pause menu cleanly.
- **Map Gestures:** Tap any visible floor tile to travel, tap an adjacent foe to bump-attack, or tap a chest/stairs/NPC directly.

---

## 3. New-Player Tactical Guide & Procedural Generation

1. **Deterministic Seeded Procedural Generation:** Yes — Abyssal Sovereign is 100% seed-driven procedural generation. Each run seed generates `21` active floors per descent (`7` main Sphere floors + `14` randomly selected branch floors out of `28`), `10` room archetypes, traps/hazards/interactive sites, procedural item affixes (`46` affixes), per-run shuffled unknown consumable/scroll disguises, and `8` active narrative threads from `24`. Playing the same seed replays the exact dungeon layout.
2. **Wait / Advance Turn (`Space`, `.`, `Numpad 5`, `Wait` button, or click yourself):** When a foe **shackles (`Pinned`)** you from range or you want an enemy to step into melee range, press **`Space`** / **`.`** (or click the **Wait** button / **Wait 1 Turn — Pinned** bar) to advance a turn cleanly while firing, using active talents, or letting the shackle expire.
3. **Read Combat Pacing:** Enemies act on deterministic turns. If two foes flank a hallway, retreat to a one-tile chokepoint (`h/j/k/l`, `WASD`, or D-pad) before fighting.
4. **Respect Lantern & False Light (`LUZ`):** Your Lantern illuminates the dark and wards off threats, but False Light builds metaphysical risk across deeper Spheres (and enables stronger Mask stances). Watch status badges and inspect unfamiliar enemies with `Look` (`x`).
5. **Inspect Unknown Loot (`[?]`):** Items marked `[?]` in `Bag` have unverified effects until identified (Scroll of Identify, `i`), and `[▲]` / `[▼]` indicators compare equipment stats directly against what you wear. Watch for `[☠]` cursed tags.
6. **Use Relics Early, Transmute Intentionally:** Relics provide active Work charges (`Bag` -> Work) every floor/rest cycle — do not hoard charges when facing Sphere Guardians (especially **The Vault Enumerator** on Depth 2). Transmutation consumes a relic permanently for a durable boon and prompts confirmation when *Confirm destructive choices* is enabled.
7. **Witness Contracts & Threads (`P`, `T`):** Speaking with NPCs (`Use` / `E` in DCSS, `N` in WASD) lets you accept quests, buy supplies, or pledge aid repeatedly inside one dialogue modal. Contracts carry explicit obligations and consequences — read both Terms and Breaking Penalty before signing.
8. **Check `Build`, `Rest`, & `Wait` Highlights:** `Rest` tints green when safe & wounded; `Build`, `Stairs`, and `Wait` (when `Pinned`) highlight amber when ready for action.

---

## 4. Known Limitations

- **Provisional Art (`provisional_m9_asset`):** Procedural pixel-art atlases were upgraded in M9.1 with silhouettes, radial lantern lighting, 15 bosses, and 24 woodcut emblems, but signature art assets have not yet been replaced by external commissioned illustrations (tracked in `docs/ASSET_BACKLOG.md`).
- **Soundtrack & Audio (`approved_flow_lyria` / `approved` / `provisional_m9_asset`):** All `16` liturgical soundtrack context stems have been integrated with owner-generated Google Flow Music (Lyria 4) tracks mastered to `-19.0 dBFS` RMS (with an optional future VENEFICA LUX studio swap tracked in `soundtrack_manifest.json`); the `24` combat/interface SFX are licensed re-masters (`approved`; Kenney CC0 + Sonniss GDC 2026 royalty-free), while Sphere ambience remains procedural `provisional_m9_asset`. Ordinary footsteps are off by default (**Settings -> Footstep sounds**).
- **Typography (`SIL OFL 1.1`):** Bundled `Cinzel`, `Alegreya`, and `JetBrains Mono` fonts cover all UI and Classic Glyph cells offline (`assets/fonts/`); dedicated screen-reader integration remains open.
- **Pending Platform Runtimes:** `258/258` automated tests ( `5410` checks), Linux desktop smoke/binary launch, and simulated multi-viewport UI tests (`480x800`–`2340x1080`) passed on `main`; physical Windows runtime, Web IndexedDB persistence, and physical Android hardware re-testing remain `NOT_RUN`.
- **Debug Android Signing:** `abyssal-sovereign-v1.0.0-rc.6-android-debug.apk` uses a development debug keystore; store distribution requires external owner keystore signing (`docs/INSTALL.md`).
- **Lore & Balance Finalization Pending Review:** `docs/OWNER_CANON_LEDGER.md` lists open Canon/naming decisions, and M9.6 flags Depth 2 Vault Enumerator spikes plus early Occultist / Ophite Binder frailty for human difficulty feedback.

---

## 5. Bug-Reporting Instructions

When filing a playtest bug report or feedback note on [**GitHub Issues**](https://github.com/sophiashadow/Abyssal-Sovereign/issues), please include:

1. **Version & Package:** e.g. `v1.0.0-rc.6 (Linux portable)` or `(Web / GitHub Pages)`
2. **Morgue File / Run Summary:** Click **Copy Morgue** on the Death/Victory screen (or attach the auto-saved file from `user://morgues/`) — it automatically captures Seed, Origin/Calling, Profile, Depth, Turn, Gear, Talents, and your **Final Moments** log!
3. **Where It Happened:** Sphere & Floor depth (e.g. `Depth 2 — Mercury`), Turn count, Mode (`Tiles` or `Glyph`, Portrait/Landscape resolution)
4. **Steps to Reproduce:** What action/button/key was pressed right before the issue
5. **Attachments (no personal info required):** Screenshot + relevant save file (`run.save.json` / `settings.cfg` from the OS user folder listed in `docs/INSTALL.md`) and console log if on desktop.

---

## 6. Playtest & Accessibility Coverage Matrix

Automated checks verified the full simulation, UX, and safety suite (`231/231` tests, `5149` checks in `./tools/test.sh`), layout geometry in `tools/ui_smoke.gd` (`39 steps, 0 failures` at `1280x720`, `2340x1080`, `720x1280`), and adversarial UI bounds in `tools/ui_rc2_adversarial.gd` (`40 steps, 0 failures` at `1280x720`, `720x1280`, and `480x800`, verifying actual D-pad and menu bounds up to `1.75×` text scale), plus unit checks for audio mute, lunges, cautious Auto-Fight, run stop rules, hover explainability, and color/contrast transforms. Human testers should cover every row below and mark **Pass / Issue**:

| Category | Test Focus |
|---|---|
| **Origins & Callings** | At least 3 distinct pairings including frail casters (**Veil-Touched / Occultist**, **Ophite Binder**) and martial builds (**Human / Preliator Warden**, **Ironbound Ward / Fallen Knight**) |
| **Difficulty Profiles** | First-run learnability on **Initiate** vs standard **Exile** vs pressure on **Adversary / Sovereign** |
| **Input Modalities** | Desktop keyboard (Arrows / Vi / Numpad + rebind check), mouse click-to-move/inspect, mobile touchscreen D-pad, left-handed D-pad swap |
| **Orientations** | Desktop `16:9` window, mobile **Portrait** (`9:16` / `9:20`), mobile **Landscape**, safe-area/notch readability |
| **Visual Modes** | **Tiles** mode vs **Glyph** mode (`Settings -> Render mode`), text scaling (`1.0×`–`1.75×`), camera zoom |
| **Accessibility** | **High Contrast** on/off, **Deutan/Protan**, **Tritan**, **Reduced Motion**, **Instant Actions**, **Narrative Banners** off |
| **Audio States** | Default footstep-off quietness vs opt-in **Footstep sounds** toggle, audio enabled (music + Sphere ambience crossfade + SFX balance) vs **100% Silent / Master 0%** play vs app background/focus loss. On **web**, browsers start the AudioContext suspended: the title screen notes sound starts after the first click/keypress, and the game restarts its music/ambience decks on that first gesture (click, keypress or touch) (2026-12-18, from a GitHub Pages report of total silence). Total silence on the live Pages build (2026-12-18) was traced to Godot issue #119026: single-threaded Godot 4.7.2 web exports disconnect Master from the output when `AudioServer.add_bus()` runs at runtime; fixed locally by declaring the buses in `default_bus_layout.tres` (real-browser audible retest `NOT_RUN`). Automated check: `python3 tools/web_audio_smoke.py` (now also requires a non-zero output level after a desktop click and a mobile tap) (headless Chrome, fresh profile — reused profiles serve stale service-worker cache and can fake failures/successes). Still verify audibly on your real browser/device and note browser + OS in the report. |

---

## 7. Concise Human Playtest Questionnaire

Please score `1` (Poor / Unclear) to `5` (Strong / Natural) and add 1–3 sentences of specifics:

1. **Learnability:** How quickly did you understand movement, Wait/Rest, identification, Lantern risk, and Contracts on your first run?
2. **Enjoyment:** Did combat, exploration, and Sphere progression feel rewarding enough to start another run after dying?
3. **Tactical Clarity:** Could you distinguish threats, elites, bosses, hazards, and NPCs at a glance in both Tiles and Glyph modes?
4. **Interface Comfort:** Were text sizes, modal scrolling, inventory comparison tags (`[▲]/[▼]/[?]/[☠]`), and touch/desktop controls comfortable without fatigue?
5. **Campaign Pacing:** How did pacing feel across early Spheres (especially Floor 1–2) through mid-campaign? Did any floor feel rushed or overly long?
6. **Narrative Comprehension:** Were Sphere transitions, NPC factions/institutions, Contract terms, and threads intelligible and atmospheric?
7. **Perceived Difficulty:** Did your chosen Profile (**Initiate / Exile / Adversary / Sovereign**) feel fair when you died, or did sudden spikes (e.g. D2 Vault Enumerator) feel unearned?
8. **Controls, Keycaps & Hover Explainability:** Did **DCSS / Vi** or **Modern WASD** controls, keycaps on buttons, `Tab` cautious Auto-Fight, `Shift+Dir` running, the docked minimap / Visible Threats list, and hover tooltips feel intuitive? Did any element still lack a clear hover explanation?
9. **Replayability:** How distinct did different Origins, Callings, Relics, and Mask stances feel across runs?
10. **Memorable Encounters & Friction:** Name one encounter or moment that stood out positively, and the single worst UI or mechanical friction point you hit.
11. **Progression & Backing:** Did talent points arrive at a satisfying rate (points on even levels, tier 2 at level 3, tier 3 at level 6, slower XP), and were the costs of backing or refusing an institution's pole spelled out clearly before you chose?
