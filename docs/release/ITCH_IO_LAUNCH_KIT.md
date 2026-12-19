# Abyssal Sovereign — itch.io Launch Kit (`v1.0.0-rc.4`)

Copy/paste ready material for a **free / pay-what-you-want** itch.io page. The goal is validation, not revenue: put the browser build first, collect real-player signal, and spend nothing on Steam Direct, capsules, or store fees until that signal exists.

---

## 0. Blockers to clear before publishing

1. **Package/version drift.** Docs and `project.godot` say `v1.0.0-rc.4`, but `build/release/` currently contains **rc.3** archives. Either regenerate matching artifacts:
   ```sh
   tools/package_rc.sh v1.0.0-rc.4
   ```
   (runs `tools/export.sh all`, stages four portable packages + `SHA256SUMS.txt`), or label the uploads honestly as rc.3 and link the published rc.3 release until rc.4 packaging succeeds. Do not ship files named rc.4 that were built from rc.3.
2. **Browser runtime check is still `NOT_RUN`.** `docs/PLAYTEST.md` records the Web/AudioContext/IndexedDB check as pending. Before inviting strangers, open the live Pages build in Chrome + Firefox, click once to unlock audio, reload to confirm the save survives IndexedDB, and note browser + OS in a comment on `docs/PLAYTEST.md`.
3. **Screenshots are stale.** The PNGs under `docs/screenshots/ux/` predate the LUX-demotion / zoom / SFX pass. Recapture on a machine with a display (see §5) or use fresh captures from the live build.

Quality gate before upload: `tools/test.sh` (last run: `256/256` tests, `5380` checks), plus `tools/verify.sh` on a display-equipped machine.

---

## 1. Page setup

| Field | Value |
|---|---|
| **Title** | Abyssal Sovereign |
| **Tagline** | Descend the Seven Spheres. Bind the Seals. Pay the Cost of Illumination. |
| **Pricing** | **Free**, with optional support: set "Name your own price" with suggested `$0`, or leave it Free and enable donations/tips. Never gate the build behind payment. |
| **Visibility** | Public |
| **Kind** | Game · Turn-based · Roguelike · Dark fantasy |
| **Platform tags** | Web, Linux, Windows, Android |
| **Tags** | roguelike, turn-based, grid-based, permadeath, dark-fantasy, occult, pixel-art, ascii, godot, offline, singleplayer |
| **Content advisory** | Stylized dark-occult and liturgical themes; textual violence/penance; permanent death deletes the run. Screen shake and flash are adjustable down to off in Settings. No ads, IAP, accounts, chat, or telemetry. |
| **Links box** | Browser build, GitHub repo, Issues/bug reports, playtest guide, credits/licences |

### Short description (~190 chars, fits itch.io's blurb)

> Descend the Seven Spheres in this offline turn-based roguelike. 64 origin/calling pairings, 104 talents, occult contracts, relics, permadeath, Tiles or ASCII, DCSS/WASD controls. Play free in your browser.

---

## 2. Long description (copy/paste)

```markdown
**Play it in your browser first:** https://sophiashadow.github.io/Abyssal-Sovereign/
(Chrome/Firefox, WebGL2. Click once to start audio. Saves persist locally in IndexedDB.)

Abyssal Sovereign is an original turn-based traditional roguelike beneath the fallen
city of Terra Tenebrae. Choose from 8 Origins and 8 Callings (64 pairings), master
104 talents and 16 interactive Relics, sign contracts with explicit penalties, and
descend 28 seeded floors across the Seven Planetary Spheres. Permadeath is real:
a finished run deletes its save, and the game runs fully offline with no accounts,
ads, telemetry, or microtransactions.

**What is here now (v1.0.0-rc.4 pre-release)**

- 28 seeded floors: 7 Sphere floors + 14 branches drawn from 28, with 15 bosses
  across 86 monsters, traps, hazards, and interactive sites.
- 165 items, 46 affixes, 12 sets, 26 named artifacts, and inline [▲]/[▼]/[?]/[☠]
  comparison tags — identification and curses matter.
- Shift between pixel-art **Tiles** and classic **Glyph** presentation; bundled
  SIL OFL 1.1 fonts (Cinzel, Alegreya, JetBrains Mono) work offline.
- DCSS/Vi and modern WASD control presets with live keycaps on buttons, cautious
  `Tab` Auto-Fight, `Shift+Direction` corridor running, a docked minimap and
  Visible Threats roster, full-floor map (`Shift+M`), and hover explanations for
  essentially everything on screen.
- Portrait and landscape touch docks with a fixed 3×3 D-pad, left-handed flip,
  and text scaling up to 1.75×.
- 16-track liturgical soundtrack (owner-generated with Google Flow Music/Lyria 4),
  seven Sphere ambience loops, and 24 licensed SFX (Kenney CC0 + Sonniss GDC 2026
  royalty-free). Footsteps are opt-in and off by default.
- 18 NPCs, 8 institutions, 24 narrative threads, and four victory paths.

**Controls (desktop defaults):** Arrows / WASD / Vi keys / Numpad move and
bump-attack · `Space` waits · `Tab` auto-fights one cautious step · `Shift+Dir`
runs · `E` uses/interacts · `G` picks up · `I` opens Pack · `>`/`<` uses stairs ·
`?` opens the keybind legend. Hover anything for its explanation.

**Honest status:** this is a pre-release. Sprite atlases are procedural and tagged
`provisional_m9_asset`; Windows runtime, physical Android, and browser IndexedDB
checks are still being verified by humans. Automated coverage: 256 tests / 5380
checks. Feedback is genuinely useful right now — especially where you hesitate in
your first 30 turns.

**Downloads:** portable Linux tarball (with `install.sh`), Windows zip, Android
debug APK (sideload; store signing pending), and a Web zip to host locally over
HTTP. Browser play is the recommended path.

Source, credits, and issue tracker: https://github.com/sophiashadow/Abyssal-Sovereign
```

---

## 3. Uploads

| itch.io upload label | File (from `build/release/`) | Notes |
|---|---|---|
| `Web (browser) — play in new tab` | no upload needed | Use an **External link** field pointing at the GitHub Pages URL. This is the primary entry point. |
| `Web (offline zip)` | `abyssal-sovereign-v1.0.0-rc.4-web.zip` | Must be served over HTTP, not opened via `file://`. Optional for testers. |
| `Linux x86_64 (portable)` | `abyssal-sovereign-v1.0.0-rc.4-linux-x86_64.tar.gz` | Extract, run `./abyssal-sovereign.x86_64`, or `./install.sh` for a desktop launcher. |
| `Windows x86_64` | `abyssal-sovereign-v1.0.0-rc.4-windows-x86_64.zip` | Extract and run `abyssal-sovereign.exe`. Runtime verification still pending — say so. |
| `Android (debug APK)` | `abyssal-sovereign-v1.0.0-rc.4-android-debug.apk` | Sideload only; debug-signed, not for Play Store. |

Measured rc.3 sizes: Linux 77 MB, Windows 86 MB, Web 59 MB, Android 105 MB. If rc.4 artifacts are unavailable, upload rc.3 files with rc.3 labels and link the published [rc.3 release](https://github.com/sophiashadow/Abyssal-Sovereign/releases/tag/v1.0.0-rc.3) — honesty beats a version-number mismatch.

 itch.io upload settings: mark Web/HTML5 as "browser game" only if you actually host the zip there; otherwise use external link + plain downloads. Attach `SHA256SUMS.txt` in the description, not as a game upload.

---

## 4. Trailer / GIF capture (30–45 s)

No display is available in this environment, so record on your own machine. One clean silent GIF plus an optional MP4 does more than a gallery of screenshots.

**OBS setup:** Canvas 1280×720, 30 fps, Browser source pointed at the live Pages URL (or Game Capture on the Linux binary), no microphone. Click once in-game to unlock audio before recording. Record a raw 60–90 s clip, then cut the best 30–45 s.

| Segment | Time | What to show |
|---|---|---|
| Title + astrolabe | 0–3 s | Warm ivory title over the visible astrolabe; no heavy outer box. |
| First 30 turns | 3–12 s | Movement, `Space` wait, a hover tooltip, minimap + Visible Threats. |
| Cautious combat | 12–22 s | `Tab` Auto-Fight, a melee hit, HP bar change, enemy turn. |
| Systems | 22–32 s | Open Pack (`I`) with `[▲]/[▼]` tags, then Atlas or a Contract modal. |
| Signature moment | 32–40 s | Mask switch / Relic Work / boss encounter, Brief banner. |
| Run end | 40–45 s | Death or Victory screen and **Copy Morgue** (seed shown). |

Convert with the bundled helper:

```sh
tools/make_trailer_gif.sh raw.mp4 trailer.gif 12 40      # start 12s, 40s long
ffmpeg -y -ss 12 -t 40 -i raw.mp4 -c:v libx264 -crf 23 -preset medium \
  -an -movflags +faststart trailer.mp4                  # optional MP4 with audio
```

The helper targets ~8 MB for a 40 s clip (12 fps, 800 px wide, 96 colors); if your footage is busier, shorten the clip or lower `max_colors` in the script's ffmpeg filter. Put the MP4 on itch.io as the video and the GIF in the page description / Reddit post.

---

## 5. Fresh screenshots

On a display-equipped machine (or with `xvfb-run` installed):

```sh
./.tools/godot --path . --resolution 1280x720 --audio-driver Dummy \
  --script res://tools/ui_smoke.gd -- --shots=docs/screenshots/ux/desktop
./.tools/godot --path . --resolution 720x1280 --audio-driver Dummy \
  --script res://tools/ui_smoke.gd -- --shots=docs/screenshots/ux/mobile_portrait
```

Upload the refreshed `01_title.png`, `04_game.png`, `06_inventory.png`, `11_settings.png`, `23_atlas.png`, and portrait `13_game_touch.png`. Prefer the live browser build for the GIF; use these PNGs for the gallery.

---

## 6. Community posts (copy/paste, honest, browser-first)

### r/roguelikedev — Sharing Saturday

> **Abyssal Sovereign — Sharing Saturday (rc.4)**
>
> Turn-based occult roguelike, 7 Spheres, Tiles or ASCII, DCSS/WASD controls, hover explanations on everything. Play in the browser: https://sophiashadow.github.io/Abyssal-Sovereign/
>
> [30–40 s GIF]
>
> This week I demoted the neon-magenta chrome in favor of gold/ivory, reframed the opening room with a default 1.25× zoom, grouped the sheets away from the tactical actions, and replaced 24 synthesized beeps with licensed CC0/royalty-free hits. All 256 automated tests still pass.
>
> Two questions if you try it: (1) where did you hesitate in the first 30 turns? (2) did the hover explanations help, or get noisy?

### r/roguelikes — milestone post (only once the build is verified playable)

> **Abyssal Sovereign v1.0.0-rc.4 — playable browser build, looking for blunt first-run feedback**
>
> Traditional turn-based roguelike, permadeath, 64 origin/calling pairings, 28 seeded floors, contracts with real penalties, Tiles + Glyph modes. No download needed: https://sophiashadow.github.io/Abyssal-Sovereign/ (Chrome/Firefox; click once for audio).
>
> I am specifically looking for the point where a new player gets confused. Please include your seed from the death screen and one sentence about the worst friction point. Full controls and a 10-question form: [PLAYTEST.md link]. This is a pre-release: art is procedural and browser saves are still being verified.

### Discord (roguelikes / Godot playtest channels)

> Finished a zero-cost UI + audio pass on my turn-based roguelike and would love 10 minutes of your time. Browser link: https://sophiashadow.github.io/Abyssal-Sovereign/ — if you die, hit **Copy Morgue** and paste the seed + the moment you were unsure what to do. Happy to return the favor on your builds.

### itch.io devlog (first post)

> **rc.4: browser-first playtest**
>
> Play in the browser: https://sophiashadow.github.io/Abyssal-Sovereign/
>
> Structural UI no longer leans on magenta; the astrolabe actually reads behind the title; starter rooms fill more of the viewport; tactical actions are separated from sheet overlays; and all 24 SFX are now licensed recordings (Kenney CC0 + Sonniss GDC 2026 royalty-free), logged per cue in the credits. Still pre-release: procedural art and pending real-device checks are documented in the playtest guide. Tell me where you got stuck — that is the most useful thing you can send me.

**Posting rules:** one GIF + browser link + 1–2 specific questions. No feature wall, no "please wishlist" (not on Steam), no paid-arts wishlist framing. Reply to every commenter.

---

## 7. Feedback → signal

Every report should include: version/platform, seed + morgue (**Copy Morgue** on Death/Victory), Sphere/Depth, turn count, mode (Tiles/Glyph), the last key pressed, and a screenshot. Full template: `docs/PLAYTEST.md` §5, route to [GitHub Issues](https://github.com/sophiashadow/Abyssal-Sovereign/issues).

Also ask every tester the first three questions from `docs/PLAYTEST.md` §7: learnability, "did you want another run after dying?", and "could you tell threats from NPCs at a glance?". Track answers in a plain `docs/PLAYTEST_LOG.md` (date, platform, seed, depth reached, 1–5 scores, one quote). No new tooling needed.

**Green-light signals to watch on itch.io** (suggested thresholds, not guarantees):

- Strangers reach past Sphere 2 / die on later floors, not just Turn 3.
- At least 5 substantive qualitative responses from non-friends.
- 2–3 people ask for a Steam version or leave a tip/PWYW payment.
- Repeated mention of the same friction point that you can actually fix.

**Do not pay yet:** no Steam Direct fee, no bespoke capsule commission, no Google Play keystore/fee until the signals above appear. The itch.io page is the demand test.

---

## 8. Link index

- Browser build: https://sophiashadow.github.io/Abyssal-Sovereign/
- Source / Releases / Issues: https://github.com/sophiashadow/Abyssal-Sovereign
- Product & press kit: `docs/release/PRODUCT_KIT.md`
- Playtest guide + questionnaire: `docs/PLAYTEST.md`
- Credits & licenses (SFX disclosure): `docs/release/CREDITS_AND_LICENSES.md`
- Install & save locations: `docs/INSTALL.md`
- Release checklist: `docs/RELEASE_CHECKLIST.md`
