extends TestCase
## M9.1 / M9.3 / M9.5 polish regression tests:
## - AssetRegistry lookup caching matches uncached lookups and clears cleanly.
## - VfxLayer melee lunge respects reduced_motion and instant_actions.
## - Simulation determinism and SAVE_VERSION 12 stay untouched.


func test_asset_registry_cache_parity_and_clear() -> void:
	var reg := AssetRegistry.new()
	var r1 := reg.tile_region(1, Tiles.FLOOR, 2)
	var r2 := reg.tile_region(1, Tiles.FLOOR, 2)
	ok(not r1.is_empty(), "cached tile region resolves")
	eq(r1["rect"], r2["rect"], "cached rect matches")
	eq(String(r1["atlas"]), String(r2["atlas"]), "cached atlas matches")
	var e1 := reg.emblem_region("title_crest")
	var e2 := reg.emblem_region("title_crest")
	eq(e1["rect"], e2["rect"], "cached emblem matches")
	reg.clear_cache()
	var r3 := reg.tile_region(1, Tiles.FLOOR, 2)
	eq(r1["rect"], r3["rect"], "re-resolves identically after cache clear")


func test_vfx_melee_lunge_and_accessibility_flags() -> void:
	var vfx := VfxLayer.new()
	var evs: Array[Dictionary] = [
		{"serial": 1, "kind": "melee_hit", "actor_id": 7, "from": Vector2i(2, 2), "to": Vector2i(3, 2), "amount": 4, "dmg_type": "physical", "crit": false, "is_player": true},
	]
	vfx.consume_events(evs, 0, false)
	ok(vfx.lunges.has(7), "melee_hit schedules lunge for attacker")
	vfx.step(0.04)
	ok(vfx.actor_tile_offset(7).x > 0.0, "lunge offsets attacker toward target")
	for _i in 6:
		vfx.step(0.05)
	ok(not vfx.lunges.has(7), "lunge expires cleanly")

	vfx.clear()
	vfx.reduced_motion = true
	vfx.consume_events(evs, 0, false)
	ok(not vfx.lunges.has(7), "reduced_motion suppresses melee lunge")

	vfx.clear()
	vfx.reduced_motion = false
	vfx.instant_actions = true
	vfx.consume_events(evs, 0, false)
	ok(not vfx.lunges.has(7), "instant_actions suppresses melee lunge")


func test_world_save_version_and_determinism_preserved() -> void:
	eq(World.SAVE_VERSION, 12, "SAVE_VERSION remains 12")
	var a := World.new_run(db(), 9393, "human", "fallen_knight", "PolA")
	var b := World.new_run(db(), 9393, "human", "fallen_knight", "PolB")
	AutoPlayer.new(a).play(60)
	AutoPlayer.new(b).play(60)
	eq(a.rng.get_state_string(), b.rng.get_state_string(), "RNG invariant")


func test_audio_unpause_preserves_zero_master_mute() -> void:
	var am := AudioManager.new()
	am.ensure_buses()
	var gs := GameSettings.new()
	gs.audio_enabled = true
	gs.vol_master = 0.0
	am.apply_settings(gs)
	var midx := AudioServer.get_bus_index("Master")
	ok(AudioServer.is_bus_mute(midx), "Master muted when vol_master is 0")
	am.set_paused(true)
	am.set_paused(false)
	ok(AudioServer.is_bus_mute(midx), "unpausing preserves zero-volume Master mute")
	gs.vol_master = 0.85
	am.apply_settings(gs)
	ok(not AudioServer.is_bus_mute(midx), "Master unmutes when vol_master restored")
	am.free()


func test_audio_movement_emits_no_footstep_sfx() -> void:
	var w := World.new_run(db(), 9494, "human", "fallen_knight", "QuietStep")
	var am := AudioManager.new()
	am.ensure_buses()
	var gs := GameSettings.new()
	gs.audio_enabled = true
	eq(gs.footstep_sounds, false, "footstep_sounds defaults to disabled")
	am.apply_settings(gs)
	w.events.append({"serial": 999999, "kind": "move", "is_player": true, "to": w.player.pos, "tile": Tiles.FLOOR})
	eq(am.handle_events(w, false), 0, "player movement does not trigger footstep SFX by default")

	gs.footstep_sounds = true
	am.apply_settings(gs)
	w.events.append({"serial": 1000000, "kind": "move", "is_player": true, "to": w.player.pos, "tile": Tiles.FLOOR})
	eq(am.handle_events(w, true), 0, "skip_steps suppresses footstep even when enabled")
	w.events.append({"serial": 1000001, "kind": "move", "is_player": true, "to": w.player.pos, "tile": Tiles.FLOOR})
	eq(am.handle_events(w, false, true), 0, "suppress_spam suppresses footstep during rest/auto")
	w.events.append({"serial": 1000002, "kind": "move", "is_player": true, "to": w.player.pos, "tile": Tiles.FLOOR})
	eq(am.handle_events(w, false, false), 1, "opt-in footstep_sounds plays step when enabled manually")

	# Batch SFX cap prevents spam bursts while still passing death.
	for i in range(6):
		w.events.append({"serial": 1000010 + i, "kind": "trap_trigger", "pos": w.player.pos})
	w.events.append({"serial": 1000020, "kind": "death", "pos": w.player.pos})
	var capped := am.handle_events(w, false, false)
	eq(capped, AudioManager.MAX_SFX_PER_BATCH + 1, "batch caps normal SFX at MAX_SFX_PER_BATCH while preserving death")
	am.free()


func test_settings_footstep_persistence_and_corruption_recovery() -> void:
	var tmp_path := "user://test_rc2_settings_tmp.cfg"
	var abs_tmp := ProjectSettings.globalize_path(tmp_path)
	if FileAccess.file_exists(abs_tmp):
		DirAccess.remove_absolute(abs_tmp)
	var s1 := GameSettings.new()
	s1.footstep_sounds = true
	s1.vol_master = 0.4
	s1.save_to_path(tmp_path)
	var s2 := GameSettings.new()
	s2.load_from_path(tmp_path)
	eq(s2.footstep_sounds, true, "footstep_sounds persists across restart")
	ok(is_equal_approx(s2.vol_master, 0.4), "vol_master persists across restart")

	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	f.store_string("[display]\ntext_scale_index=\"corrupt\"\ncamera_zoom=-99\n[audio]\nfootstep_sounds=\"nope\"\nvol_master=42.0\n")
	f.close()
	var s3 := GameSettings.new()
	s3.load_from_path(tmp_path)
	eq(s3.footstep_sounds, false, "corrupted bool falls back safely")
	ok(s3.camera_zoom >= 0.75 and s3.vol_master <= 1.0, "out-of-range settings clamp safely")
	if FileAccess.file_exists(abs_tmp):
		DirAccess.remove_absolute(abs_tmp)
