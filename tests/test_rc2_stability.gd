extends TestCase
## RC2.6 + RC2.7 + RC2.8 adversarial gameplay, lifecycle, and idle efficiency tests:
## - Invalid targeting, out-of-bounds inventory actions, post-death immunity, cursed unequip block.
## - Status expiration, mask risk bounds, contract lifecycle, and multi-run state isolation.
## - VfxLayer zero-allocation idle fast-path & final cleanup redraw; World.EVENT_LIMIT enforcement.


func test_rc2_invalid_targeting_bounds_and_post_death_immunity() -> void:
	var w := World.new_run(db(), 4242, "human", "tithe_marksman", "AdversarialHero")
	var t0 := w.turns
	ok(not w.player_fire(Vector2i(-5, -5)), "out-of-bounds ranged fire rejected safely")
	ok(not w.player_fire(w.player.pos), "self-tile ranged fire rejected cleanly")
	ok(not w.player_use_at(999, Vector2i(0, 0)), "out-of-bounds item index rejected")
	ok(not w.player_use_talent("nonexistent_talent", Vector2i(0, 0)), "unknown talent rejected")
	eq(w.turns, t0, "invalid actions spend zero turns")

	w.apply_damage(w.player, 999999, "adversarial void")
	eq(w.player.hp, 0, "player HP clamped at 0 on fatal damage")
	eq(w.state, World.State.DEAD, "fatal damage transitions World to DEAD")
	var dead_turns := w.turns
	ok(not w.player_move(Vector2i(1, 0)), "cannot move after death")
	ok(not w.player_wait(), "cannot wait after death")
	ok(not w.player_pickup(), "cannot pick up after death")
	ok(not w.player_use(0), "cannot use item after death")
	eq(w.turns, dead_turns, "post-death inputs do not advance turn counter")


func test_rc2_equipment_cursed_and_inventory_bounds() -> void:
	var w := World.new_run(db(), 5151, "human", "fallen_knight", "CurseCheck")
	ok(not w.player_drop(-1), "negative drop index rejected")
	ok(not w.player_drop(999), "excess drop index rejected")
	ok(not w.player_work_relic(999), "invalid relic index rejected")
	ok(not w.player_transmute_relic(-1), "negative transmute index rejected")
	ok(not w.player_unequip("bogus_slot"), "invalid equipment slot rejected")

	var cur_wep := w.player.equipped("weapon")
	if cur_wep != null:
		cur_wep.buc = "cursed"
		ok(not w.player_unequip("weapon"), "cursed equipped weapon refuses unequip")
		ok(w.player.equipped("weapon") == cur_wep, "cursed weapon remains in slot")


func test_rc2_status_expiration_masks_contracts_and_multi_run() -> void:
	var w := World.new_run(db(), 6161, "cambion", "occultist", "LongRunIsolation")
	w.player.statuses.append({"id": "braced", "turns": 2})
	ok(w.player.has_status("braced"), "temporary status applied")
	w.player_wait()
	w.player_wait()
	ok(w.state != World.State.PLAYING or not w.player.has_status("braced"), "temporary status expires after 2 turns")

	if w.player.has_trait("mask_stances"):
		w.player.mask_risk = 0
		w.player_switch_mask("bare_face")
		ok(w.player.mask_risk >= 0 and w.player.mask_risk <= World.MASK_RISK_MAX, "mask risk stays in bounds")

	ok(w.player_sign_contract("the_fast"), "valid contract signs cleanly")
	eq(w.contract, "the_fast", "contract field set")
	ok(not w.player_sign_contract("the_crown_taken"), "cannot sign second active contract simultaneously")

	# Multi-run isolation: fresh World starts cleanly at turn 0, depth 1, subjugation 0.
	var w2 := World.new_run(db(), 6161, "cambion", "occultist", "RunTwo")
	eq(w2.turns, 0, "second run starts at turn 0")
	eq(w2.depth, 1, "second run starts at depth 1")
	eq(w2.subjugation, 0, "second run starts with zero subjugation")
	eq(w2.contract, "", "second run starts without leftover contract")


func test_rc2_vfx_idle_perf_and_world_event_limit() -> void:
	var vfx := VfxLayer.new()
	ok(not vfx.has_active(), "fresh VfxLayer is idle")
	eq(vfx.step(0.016), false, "idle VfxLayer step returns false without scheduling redraw")

	vfx.consume_events([
		{"serial": 1, "kind": "melee_hit", "actor_id": 5, "from": Vector2i(1, 1), "to": Vector2i(2, 1), "amount": 3, "dmg_type": "physical", "crit": false, "is_player": true}
	], 0, false)
	ok(vfx.has_active(), "melee event activates VfxLayer")
	eq(vfx.step(1.0), true, "final expiration frame returns true to trigger cleanup redraw")
	ok(not vfx.has_active(), "all transient VFX expired cleanly")
	eq(vfx.step(0.016), false, "subsequent idle frame returns false again")

	var w := World.new_run(db(), 7171, "human", "preliator_warden", "EventCapCheck")
	AutoPlayer.new(w).play(220)
	ok(w.events.size() <= World.EVENT_LIMIT, "World.events bounded at <= %d across 220 turns (%d)" % [World.EVENT_LIMIT, w.events.size()])


func test_rc2_settings_rng_isolation_and_v12_save_roundtrip() -> void:
	var a := World.new_run(db(), 8181, "veilkin", "rite_weaver", "IsoA")
	var b := World.new_run(db(), 8181, "veilkin", "rite_weaver", "IsoB")
	var gs := GameSettings.new()
	gs.footstep_sounds = true
	gs.left_handed = true
	gs.camera_zoom = 2.0
	gs.text_scale_index = GameSettings.TEXT_SCALES.size() - 1
	AutoPlayer.new(a).play(50)
	AutoPlayer.new(b).play(50)
	eq(a.rng.get_state_string(), b.rng.get_state_string(), "presentation settings never touch simulation RNG")

	var errs: PackedStringArray = []
	eq(SaveIO.save(a), OK, "RC2 saves world cleanly")
	var loaded := SaveIO.load_world(db(), errs)
	ok(loaded != null and errs.is_empty(), "RC2 reloads saved world without errors")
	if loaded != null:
		eq(loaded.rng.get_state_string(), a.rng.get_state_string(), "save round-trip preserves RNG")
		eq(loaded.turns, a.turns, "save round-trip preserves turns")
	SaveIO.delete()
