# Abyssal Sovereign — Release Notes (`v1.0.0-rc.2`)

**Milestone:** RC2 — Stabilization, Bug Fixes, Usability & Optimization (`v1.0.0-rc.2`)  
**Previous Checkpoint:** `483a0d8` (`v1.0.0-rc.1` Pre-Release)  
**Repository:** https://github.com/sophiashadow/Abyssal-Sovereign  
**Engine:** Godot `4.7.2.stable` (`GL Compatibility`)  
**Save Compatibility:** `SAVE_VERSION := 12` (automatic migration intact for `v1`–`v12`; RC1 saves remain compatible)

---

## What's Fixed & Improved in `v1.0.0-rc.2`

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

1. **Human Playtesting (`docs/PLAYTEST.md`):** Needed to validate updated mobile touch ergonomics, opt-in/off footstep feel, Initiate–Sovereign difficulty pacing, Depth 2 Vault Enumerator pressure, and Occultist/Ophite Binder early starts.
2. **Physical Device Runtimes (`NOT_RUN`):** Linux desktop binary and simulated `480x800` / `540x1200` / `720x1280` / `1024x600` / `1280x720` / `1600x720` / `2340x1080` viewports passed; physical Android hardware rotation/cutouts/background-suspend, Windows runtime, and Web IndexedDB persistence remain `NOT_RUN`.
3. **Final `v1.0.0` External Gates:** External owner Android release keystore signing, replacing `16` `placeholder_liturgical_temp` music stems, commissioned art backlog (`docs/ASSET_BACKLOG.md`), and `docs/OWNER_CANON_LEDGER.md` review.
