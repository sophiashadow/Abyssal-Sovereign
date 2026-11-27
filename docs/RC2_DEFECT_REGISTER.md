# RC2 Defect Register (`v1.0.0-rc.1` -> `v1.0.0-rc.2`)

**Baseline Reference Checkpoint:** `483a0d8` (`v1.0.0-rc.1`)  
**Hotfix Intermediate Commit:** `d8b93f8` (initial removal of unconditional footsteps & first portrait/landscape dock stabilization)

---

## Baseline Performance (`tools/m8_perf_bench.gd` at start of RC2 pass)

| Metric | Value |
|---|---:|
| `content_load_ms` | `38.02 ms` |
| `pres_load_ms` | `7.51 ms` |
| `turns` (`200` auto turns) | `mean 2.214 ms`, `p95 8.847 ms` |
| `prep_100frames_glyph_ms` | `138.33 ms` |
| `prep_100frames_tile_ms` | `243.77 ms` |
| `save_bytes` / `save_ms` / `load_ms` | `66743 B` / `4.67 ms` / `6.49 ms` (`valid_reload=true`) |
| `static_mem_mb` / `peak_static_mem_mb` | `37.85 MB` / `77.09 MB` |

---

## Active & Audited Defect Register

| ID | Sev | Area | Finding & Evidence | Target | Status |
|---|---|---|---|---|---|
| **RC2-P0-1** | **P0** | Android Layout / Input Blocker | Confirmed human playtest defect on `v1.0.0-rc.1` (`483a0d8`): Android UI misaligned / shifted down until movement controls became unreachable and movement locked up. Caused by: (a) missing `size_changed` rebuild on orientation/window resize, (b) unscaled physical `DisplayServer.get_display_safe_area()` pixels applied to logical viewport units, (c) portrait `Stats ▾` drawer & landscape `5`-row action grid pushing D-pad offscreen at `text_scale >= 1.15`, and (d) lacking `is_instance_valid(overlay)` guards on movement handlers. | RC2.2 / RC2.3 | Resolved (`_on_viewport_resized`, logical safe-area scaling, floating portrait drawer, pinned landscape D-pad, `_overlay_open()`, dock font/height clamping up to `1.75×`, `Fit` recenter; verified in RC2.9 adversarial suite) |
| **RC2-P1-1** | **P1** | Audio Design | Confirmed human playtest defect on `v1.0.0-rc.1` (`483a0d8`): movement triggered repetitive `step_stone` / `step_water` / `step_grate` SFX on every single step (`AudioManager.handle_events()`). | RC2.1 | Resolved (`footstep_sounds` disabled by default; independent toggle in Settings; attenuated `-6.0 dB` when opted in) |
| **RC2-P1-2** | **P1** | Audio Fatigue | No independent `footstep_sounds` preference exists in `GameSettings`; rapid multi-turn events (resting, auto-explore, rapid combat/status bursts) lack batch spam caps (`MAX_SFX_PER_BATCH`) and resting suppression. | RC2.1 | Resolved (`MAX_SFX_PER_BATCH := 3`, rest/auto/travel spam suppression, cooldown preserved) |
| **RC2-P1-3** | **P1** | UI / Turn Overhead | `Main._refresh()` calls `audio.apply_settings(settings)` and `map.queue_redraw()` redundantly every turn; `_update_hud()` re-allocates a new Sphere `AtlasTexture` every turn even when `world.depth` has not changed. | RC2.2 / RC2.8 | Resolved (`_sync_audio_settings()` split out, duplicate redraw removed, `_last_sphere_icon_depth` cache) |
| **RC2-P1-4** | **P1** | VFX / Idle CPU | `VfxLayer.step(delta)` iterates and allocates temporary key arrays every frame even when idle (`not has_active()`), and returns `false` on the final frame when an effect expires — skipping the final cleanup redraw in `MapView._process()`. | RC2.5 / RC2.8 | Resolved (idle early-return in `VfxLayer.step()` + `MapView._process()` + final expiration redraw) |
| **RC2-P1-5** | **P1** | Settings UX | Toggling an option inside `_show_settings()` rebuilds the overlay and resets `ScrollContainer` back to the top; closing Settings via `[×]` or Android Back during a run skips `_build_game_screen()` after layout/scale changes. | RC2.4 | Resolved (`_settings_scroll_y` preserved across toggles; `_dismiss_overlay` runs `finish` callback on `[×]`/Esc/Back) |
| **RC2-P1-6** | **P1** | Inventory UX & Comparison | `_show_inventory()` places `Sort`, `Show`, and `Search` in one row that overflows narrow viewports / `1.75×` text scale; item buttons lack wrapping; `_fill_carried()` comparison badge scan uses `elif` instead of `if`, misclassifying mixed `+`/`-` tradeoff items. | RC2.4 | Resolved (2-row Sort/Filter + Search, `AUTOWRAP_WORD_SMART` item buttons, accurate tradeoff detection) |
| **RC2-P1-7** | **P1** | Focus & App Lifecycle | `MapView._press_at` long-press timer is not cancelled on `NOTIFICATION_APPLICATION_PAUSED` / `FOCUS_OUT` or overlay open, risking phantom inspect triggers on resume; active auto-explore/travel is not paused on focus loss. | RC2.3 / RC2.7 | Resolved (`MapView.cancel_press()` + `travel.clear()` + `_stop_auto()` on focus/pause loss) |
| **RC2-P1-8** | **P1** | Mobile Map Readability | Mobile starts at `camera_zoom = 1.0`, leaving initial rooms small on portrait phones; UI lacks a non-destructive `Fit` / **Reset layout & view** recovery action when zoomed or stuck in a sub-mode. | RC2.2 / RC2.5 | Resolved (`camera_zoom = 1.5` mobile default + `Fit` quick-bar & Pause/Settings `Reset layout & view`) |
| **RC2-P2-1** | **P2** | Settings Persistence | `GameSettings.load_from_disk()` casts loaded `ConfigFile` values directly without type checks or corruption isolation tests, and `load_from_disk` / `save_to_disk` lack custom-path test hooks. | RC2.1 / RC2.7 | Resolved (`_cfg_bool`/`_cfg_int`/`_cfg_float`/`_cfg_str` + `load_from_path`/`save_to_path` + corruption tests) |
| **RC2-P2-2** | **P2** | Multi-Run State | `_start_game()` does not explicitly reset `_inv_query`, `_hud_stats_expanded`, `_seen_spheres`, `_seen_bosses`, `_last_sphere_icon_depth`, or `audio.reset_event_cursor()` across successive runs in a single session. | RC2.4 / RC2.7 | Resolved (`_start_game()` clears all per-run UI caches cleanly) |
