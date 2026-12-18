# Abyssal Sovereign (`v1.0.0-rc.3`, `main` after `rc.3`) — Release Candidate Checklist

**Current state (2026-12-18):** `v1.0.0-rc.3` is the latest published GitHub Pre-Release, with Linux, Windows, Web and Android debug packages plus `SHA256SUMS.txt`. `main` has 14 commits after the `v1.0.0-rc.3` tag (Dungeon Map, sim-audit parity fixes, difficulty pass, UX clarity / web-audio pass), and GitHub Pages serves `main`. The open gates in section 2 still apply to current `main`.

## 1. Automated Engineering & Stabilization Gates (Verified on `main`)

- [x] **M9.0 Production Audit:** `docs/M9_SPEC.md` and `docs/M9_DEFECT_REGISTER.md` authored against M8 baseline (`15a98d0`).
- [x] **P0-1 Packaging Leak Resolved:** `export_presets.cfg` excludes `balance/*,build/*,docs/*,release/*,test-results/*,tests/*,tools/*,content/lore/*,*.md` across Linux, Windows Desktop, Web, and Android; verified zero internal leaks in APK and packages.
- [x] **P1-1 Atlas/People Text Wrap Fixed:** Wrapped descriptions use `SIZE_EXPAND_FILL` (`src/ui/main.gd`).
- [x] **P1-2 Mobile-First Portrait & Touch HUD:** Fixed zero-scroll portrait layout (`Stats ▾` collapsible drawer, ~70% map viewport, 3×3 D-pad + 4-column action grid, left-handed flip) and touch-landscape layout verified.
- [x] **P1-3 Sticky-Header Modals & Back Routing:** Internal scrolling with sticky `[×]`, plus Android Back / `Esc` routing across overlays, Aim/Look/Auto modes, Title sub-screens, and End screen.
- [x] **P1-4 AssetRegistry Cache Performance:** 100-frame tile preparation improved from `1587.41 ms` (M8) to `236.88 ms` (M9.10) — ~6.7× speedup.
- [x] **P1-5 Title Rendering & Version Footer:** Frame-0 capture timing fixed; Title footer displays `v1.0.0-rc.2` (was `v1.0.0-rc.1` in M9).
- [x] **P1-6 Boss Sighting Banners:** Reads `mdef.description` and renders `"boss_seal"` woodcut emblem.
- [x] **M9.1 Artistic Upgrades:** Upgraded 32×32 tilesets, silhouettes, 15 bespoke boss seals, 18 NPCs, 16 relics, 26 artifacts, 24 unique woodcut emblems, 7 launcher/adaptive icons, 4 comparison sheets, `docs/ASSET_BACKLOG.md`, and soft radial lantern lighting.
- [x] **M9.3 Tactical Game Feel:** Dynamic `Get`/`Use`/`Stairs`/`Build`/`Rest`/`Mask` highlights, Aim/Look/Auto touch mode bars, seamless NPC counsel & multi-buy merchant modal, Forsake-contract confirmation, `[?]/[✦]/[☠]/[▲]/[▼]` inventory badges, and directional melee lunges (`VfxLayer`).
- [x] **M9.5 Audio Mastering:** All 47 assets generated at `44.1 kHz` with RMS mastering (`1.1 MB` total), dual-deck Sphere ambience crossfader, `45 ms` SFX cooldown, `set_paused()` unmute-at-zero fix, Dummy-driver playback guard (0 exit leaks), and all 24 SFX cues wired.
- [x] **M9.6 Gameplay Integrity & Fresh Validation:** `384` dev runs (`m9dev_prof_*` + `m9dev_matrix`) and `256` held-out validation runs (`salt=m9_rc1_validation`: `219/256` won `85.5%`, `35` dead, `2` capped; `86/86` monsters, `28/28` floors, `24/24` threads, `1,534` Relic Work, `246` Transmute).
- [x] **M9.8/M9.9 Packaging & Docs:** `project.godot` version & icon, `tools/package_rc.sh`, `tools/verify.sh`, `README.md`, `docs/INSTALL.md`, `docs/PLAYTEST.md`, `docs/release/{PRODUCT_KIT,RELEASE_NOTES,PRIVACY,CREDITS_AND_LICENSES}.md`, `SHA256SUMS.txt` verified.
- [x] **Multi-Viewport UI Smoke & Linux Binary Launch:** `tools/ui_smoke.gd` passed `39 steps, 0 failures` (0 `ERROR:`, 0 exit leaks) at `1280x720`, `2340x1080`, and `720x1280`; Linux portable binary smoke passed cleanly.
- [x] **Zero Private Path Leaks:** Verified no personal home-directory paths exist in tracked public/release documentation.
- [x] **Pushed & Published (`v1.0.0-rc.1` Pre-Release):** Pushed M9 `483a0d8` + docs `9fb6223` and published GitHub Pre-Release `v1.0.0-rc.1`.
- [x] **RC2 Stabilization & Adversarial UI Pass (`v1.0.0-rc.2` locally staged):** Opt-in `footstep_sounds` (default `false`), `MAX_SFX_PER_BATCH := 3`, settings corruption recovery, viewport-locked D-pad up to `1.75×` text scale (`480x800`–`2340x1080`), `Fit` recenter, focus/idle VFX cleanup, `221/221` tests (`4998 checks`), and 4 RC2 packages + `SHA256SUMS.txt` verified (`docs/RC2_REPORT.md`).
- [x] **Post-RC2 Modernization Pass (`3e0028a`):** `UiTheme`, `TitleBackdrop`, directional slash/crit VFX, desktop shadows + hover reticle, tabbed Codex & Settings, atomic settings save, and `226/226` tests (`5032` checks).
- [x] **Full 16-Track Google Flow Music (Lyria 4) Soundtrack (`685ecb5`):** Mastered and integrated 16/16 owner-generated `.ogg` context stems (`approved_flow_lyria`), Ogg loop flag enforcement, and Sanctuary music context routing.
- [x] **Modern UX, DCSS/WASD Controls, Universal Tooltips & Occult Typography:** Bundled SIL OFL 1.1 `Cinzel`, `Alegreya`, and `JetBrains Mono` fonts; added `Assist.autofight_step()` (`Tab`), `Assist.run_step()` (`Shift+Dir`), `DCSS / Vi` vs `Modern WASD` presets, live button keycaps, `Q`/`D`/`Shift+O`/`?`/`Ctrl+L`/`a`–`p` hotkeys, docked `MinimapView`, Visible Threats roster, and universal `TooltipLayer` + `Explain`; verified **`231/231` tests (`5149` checks)**, `ui_smoke.gd` (`39/39` on 3 viewports), `ui_rc2_adversarial.gd` (`40/40` on 3 viewports), and UX screenshots (`docs/screenshots/ux/`).
- [x] **Zero-Build Playtester Distribution & Pre-Release `v1.0.0-rc.2`:** Added 1-step `install.sh` / `uninstall.sh` inside the Linux tarball (`tools/package_rc.sh`), added `tools/setup_godot.sh` (pinned Godot `4.7.2.stable` fetcher for source contributors), rebuilt all 4 `v1.0.0-rc.2` packages (`linux-x86_64.tar.gz` `76 MB`, `windows-x86_64.zip` `86 MB`, `web.zip` `59 MB`, `android-debug.apk` `105 MB`) + `SHA256SUMS.txt` passing zero-leak hygiene, verified extracted Linux tarball launch (`--audio-driver Dummy --quit-after 30` exit `0`), and published GitHub Pre-Release `v1.0.0-rc.2`.

---

## 2. Human, Hardware & Owner Sign-Off Gates (Open — Required Before Final `v1.0.0` Release)

- [ ] **Human Playtest Execution (`docs/PLAYTEST.md`):** Collect external human feedback across accessibility modes, touch portrait/landscape, desktop keyboard/mouse, difficulty profiles (Initiate–Sovereign), Depth 2 Vault Enumerator pressure, and Occultist/Ophite Binder early frailty.
- [ ] **Windows Runtime Verification (`NOT_RUN`):** Execute `abyssal-sovereign.exe` on physical Windows `x86_64`, verifying GL Compatibility rendering, audio buses, and `%APPDATA%` save persistence/recovery.
- [ ] **Web Browser & PWA Verification (`NOT_RUN`):** Serve `abyssal-sovereign-v1.0.0-rc.3-web.zip` (or the live GitHub Pages build of current `main`) over HTTP/HTTPS, verify Chromium/Firefox WebGL2 playback, touch emulation, and IndexedDB save persistence across reloads.
- [ ] **Android Device Verification (`NOT_RUN`):** Install `abyssal-sovereign-v1.0.0-rc.3-android-debug.apk` (or a current-`main` build) on physical Android hardware; verify adaptive launcher icons, display cutout/safe areas, back button routing, audio focus, and OS pause/resume autosave.
- [ ] **Release Android Keystore Signing (External):** Create release keystore outside the repo (`docs/INSTALL.md`) and verify signed release APK with `apksigner verify --verbose`.
- [x] **Liturgical Music Stems (Google Flow / Lyria 4):** Replaced all 16 `placeholder_liturgical_temp` music stems in `content/presentation/soundtrack_manifest.json` with owner-generated `approved_flow_lyria` recordings (`tools/import_soundtrack.py`). *(Optional future live/studio VENEFICA LUX stem swap remains at owner discretion.)*
- [ ] **Commissioned Key Art Replacement:** Replace `provisional_m9_asset` sprites prioritized in `docs/ASSET_BACKLOG.md` (title crest, bosses, portraits, emblems) if commissioned for `1.0`.
- [x] **Owner Canon Sign-Off:** Completed 2026-12-18 across all 10 categories in `docs/OWNER_CANON_LEDGER.md` (Section 1 deliberate ambiguities and Section 3 exclusions preserved).
- [ ] **Legal, Distribution & Release Sign-Off:** Approve distribution channels, pricing/license terms, and git push/tag/release authorization.
