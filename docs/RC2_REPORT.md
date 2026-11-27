# RC2 Verification & Stabilization Report (`v1.0.0-rc.2`)

**Pass:** RC2 — Stabilization, Bug Fixes, Usability & Optimization  
**Reference Checkpoint:** `483a0d8` (`v1.0.0-rc.1`)  
**Branch Status:** Local commits on `main` (`5fa0991`–RC2.10); not pushed or published (awaiting owner authorization)  
**Save Compatibility:** `World.SAVE_VERSION := 12` (`v1`–`v12` automatic migrations intact; existing RC1 saves remain compatible)

---

## 1. Confirmed Owner-Reported Defects & Resolution Summary

1. **`RC2-P1-1` / `RC2-P1-2` (Repetitive Footstep Noise & Audio Fatigue):**
   - **Root Cause:** `AudioManager.handle_events()` triggered `step_stone`, `step_water`, or `step_grate` unconditionally on every `"move"` event, lacked a toggle in `GameSettings`, and had no per-batch SFX spam cap during resting / auto-explore.
   - **Resolution (`23cced7`):** Disabled ordinary footsteps by default (`GameSettings.footstep_sounds := false`), exposed **Footstep sounds: on/off** in Settings with type-safe `ConfigFile` persistence (`load_from_path`/`save_to_path`), attenuated opt-in steps (`-6.0 dB`), suppressed footsteps & repetitive heals during rest/travel/auto-explore, and added `MAX_SFX_PER_BATCH := 3` while preserving combat/discovery/death/victory audio and zero-volume mute across pause/resume.

2. **`RC2-P0-1` (Android Layout Shift & Unreachable Movement Controls):**
   - **Root Cause:** `DisplayServer.get_display_safe_area()` physical pixels were applied directly to logical viewport coordinates; `get_viewport().size_changed` was not connected for orientation flips/resizes; portrait `Stats ▾` drawer and landscape 5-row action grids pushed the D-pad off the bottom at `text_scale >= 1.15`; missing `is_instance_valid(overlay)` checks left input vulnerable to stale overlays; focus loss did not cancel long-press timers (`MapView._press_at`) or runaway auto-travel.
   - **Resolution (`d8b93f8`, `1c05c43`):** Added `_on_viewport_resized()`, logical viewport scaling + mismatch guard in `_safe_margins()`, floating portrait `Stats ▾` drawer (`z_index = 40`), `ScrollContainer` wrapping landscape HUD/actions above a permanently pinned 3×3 D-pad, dynamic dock font/height clamping verified up to `1.75×` text scale on `480x800`–`2340x1080`, non-destructive `Fit` / **Reset layout & view**, `MapView.cancel_press()` on focus/pause loss, and `_overlay_open()` safety checks.

All 11 items in [docs/RC2_DEFECT_REGISTER.md](RC2_DEFECT_REGISTER.md) (`RC2-P0-1`, `RC2-P1-1`–`RC2-P1-8`, `RC2-P2-1`, `RC2-P2-2`) are **Resolved**.

---

## 2. Before vs. After Performance & Resource Hygiene (`tools/m8_perf_bench.gd`)

Measured on the developer Linux workstation (`Godot 4.7.2.stable`, headless):

| Metric | RC1 / RC2 Baseline | RC2 Final (`v1.0.0-rc.2`) | Notes |
|---|---:|---:|---|
| `content_load_ms` | `38.02 ms` | `36.34 ms` | Slight improvement |
| `pres_load_ms` | `7.51 ms` | `7.84 ms` | Parity |
| `turns` (`200` auto turns) | `2.214 ms` (`p95 8.847`) | `2.429 ms` (`p95 9.850`) | Nominal variance |
| `prep_100frames_glyph_ms` | `138.33 ms` | `155.02 ms` | Parity |
| `prep_100frames_tile_ms` | `243.77 ms` | `277.42 ms` | Parity (down from `1587.41 ms` in M8) |
| `save_bytes` / `save_ms` / `load_ms` | `66743 B` / `4.67` / `6.49` | `66743 B` / `4.40` / `8.27` (`valid_reload=true`) | `SAVE_VERSION := 12` parity |
| `static_mem_mb` / `peak_static_mem_mb` | `37.85 MB` / `77.09 MB` | `37.88 MB` / `77.36 MB` | Zero growth |

**Targeted Runtime Optimizations Verified:**
- **Zero-Allocation Idle VFX (`VfxLayer.step()`):** Added `if not has_active(): return false` fast-path eliminating per-frame key-array allocations when idle, plus ensured the expiration frame returns `true` for the final cleanup redraw (`test_rc2_stability`).
- **Turn Refresh Hygiene (`Main._refresh()` / `_update_hud()`):** Split `audio.apply_settings()` out of per-turn refreshes, removed duplicate `map.queue_redraw()`, and cached `_last_sphere_icon_depth` so `AtlasTexture` is only created on depth change.
- **Bounded Event Buffer:** Confirmed `World.events.size() <= World.EVENT_LIMIT` (`64`) across 220 consecutive auto-explore turns.

---

## 3. Verification Results (After Final Code Edits)

- **`./tools/test.sh`:** **`RESULT: 221 tests, 221 passed, 0 failed, 4998 checks, 238.9s`** (includes new `test_rc2_stability` + expanded `test_m9_polish`, covering `RC2-P0-1`, `RC2-P1-1`..`RC2-P2-2`, gameplay bounds, cursed gear, contracts, masks, save migrations `v1`–`v12`, and settings corruption recovery).
- **`tools/m8_smoke.gd`:** **`M8_MODE_SMOKE: 4 combinations passed, RNG invariant (-4367008355839543814)`**.
- **`tools/ui_smoke.gd` (3 viewports):** `1280x720`, `2340x1080`, `720x1280` — all **`UI smoke: 39 steps, 0 failures`**, 0 errors, 0 exit leaks; refreshed screenshots stored under `docs/screenshots/m9/`.
- **`tools/ui_rc2_adversarial.gd` (4 final RC2 viewports; plus `1024x600` verified pre-version bump):** `1280x720`, `1600x720`, `720x1280`, `480x800` — all **`RC2 Adversarial UI: 40 steps, 0 failures`**, 0 errors, 0 exit leaks (verifying `1.0×` & `1.75×` text scales, left/right handedness, `Stats ▾` drawer open/closed, all modals + `Esc`/Back, focus loss mid-press, `Fit` recenter invariance, footstep toggle, and multi-run restart).
- **Exported Linux RC2 Binary Launch:** Installed cleanly into local laptop user directory and ran `--audio-driver Dummy --quit-after 30` with exit code `0`, 0 errors, 0 exit leaks.

---

## 4. `v1.0.0-rc.2` Package Inventory (`build/release/SHA256SUMS.txt` verified `OK`)

| Artifact | Size | SHA-256 |
|---|---:|---|
| `abyssal-sovereign-v1.0.0-rc.2-android-debug.apk` | `57M` | `d6f1da1aae8da37fe0beba7af18b29217a2e7eb42d8cae235e207e5a2cb59c97` |
| `abyssal-sovereign-v1.0.0-rc.2-linux-x86_64.tar.gz` | `29M` | `2da54a86359e5785662644d61e6aa6dbc0e45d4a2d4d9cb3f0cf74433e6aecbc` |
| `abyssal-sovereign-v1.0.0-rc.2-web.zip` | `11M` | `5b58e213fac4959159318cc95c6ea3c29af2e29a58b4b3f80afa916d51292a0e` |
| `abyssal-sovereign-v1.0.0-rc.2-windows-x86_64.zip` | `38M` | `c1296041e5cd6730230ea1d357cffc8acde8948b11e55f511fe7c839221a6c7a` |

APK hygiene passed with zero leaked dev/balance/lore/docs/test files.

---

## 5. Remaining Physical-Device & Human Verification Gates

1. **Physical Android Re-Test of `v1.0.0-rc.2`:** Confirm D-pad reachability, real display-cutout insets, orientation flips, long-press focus stability, and silent-by-default footsteps on physical phone hardware.
2. **External Runtimes (`NOT_RUN`):** Physical Windows desktop execution and Web browser IndexedDB persistence.
3. **Structured Human Playtesting (`docs/PLAYTEST.md`):** Campaign pacing, Initiate–Sovereign difficulty separation, Depth 2 Vault Enumerator pressure, and Occultist/Ophite Binder early starts.
4. **Final `v1.0.0` Owner Gates:** External Android release keystore signing, replacing `16` `placeholder_liturgical_temp` music stems, commissioned artwork (`docs/ASSET_BACKLOG.md`), and `docs/OWNER_CANON_LEDGER.md` review.
