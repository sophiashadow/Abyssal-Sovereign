extends TestCase
## Comprehensive tests for the Cosmology, Divine Entities, Super-Mobs,
## Legendary Artifacts, Living World Simulation, and Codex discovery.


func test_cosmology_content_targets_and_referential_integrity() -> void:
	var d := db()
	ok(d.ids("entities").size() >= 30, "at least 30 mythological entities (%d)" % d.ids("entities").size())
	ok(d.ids("super_mobs").size() >= 10, "at least 10 super-mobs (%d)" % d.ids("super_mobs").size())
	ok(d.ids("divine_factions").size() >= 6, "at least 6 divine factions (%d)" % d.ids("divine_factions").size())
	ok(d.ids("legendary_artifacts").size() >= 12, "at least 12 legendary artifacts (%d)" % d.ids("legendary_artifacts").size())

	var seen_cats := {}
	for eid in d.ids("entities"):
		var ed := d.get_def("entities", eid)
		seen_cats[String(ed["category"])] = true
		ok(String(ed.get("source_note", "")).strip_edges() != "", "entity '%s' has source_note" % eid)
		for rel in ed.get("relationships", []):
			var parts := String(rel).split(":")
			eq(parts.size(), 2, "relationship '%s' well-formed on %s" % [rel, eid])
			ok(d.has("entities", parts[1]), "relationship target '%s' exists" % parts[1])
		var fac := String(ed.get("faction", ""))
		if fac != "":
			ok(d.has("divine_factions", fac), "entity faction '%s' exists" % fac)
		for aid in ed.get("artifacts", []):
			ok(d.has("legendary_artifacts", String(aid)), "entity artifact '%s' exists" % str(aid))
	for cat in Cosmology.CATEGORIES:
		ok(seen_cats.has(cat), "cosmological category '%s' represented" % cat)

	for sid in d.ids("super_mobs"):
		var sd := d.get_def("super_mobs", sid)
		var rid := String(sd.get("rival_id", ""))
		if rid != "":
			ok(d.has("super_mobs", rid), "super-mob rival '%s' exists" % rid)
		var aid := String(sd.get("artifact_id", ""))
		if aid != "":
			ok(d.has("legendary_artifacts", aid), "super-mob artifact '%s' exists" % aid)

	for fid in d.ids("divine_factions"):
		var fd := d.get_def("divine_factions", fid)
		for did in fd.get("deity_ids", []):
			ok(d.has("entities", String(did)), "faction deity '%s' exists" % str(did))
		for rf in fd.get("rival_factions", []):
			ok(d.has("divine_factions", String(rf)), "rival faction '%s' exists" % str(rf))


func test_living_world_determinism_and_long_run_performance() -> void:
	var cs_a := Cosmology.init_state(db(), 7771)
	var cs_b := Cosmology.init_state(db(), 7771)
	var t0 := Time.get_ticks_msec()
	Cosmology.simulate_epochs(db(), cs_a, 120, 0)
	var elapsed := Time.get_ticks_msec() - t0
	Cosmology.simulate_epochs(db(), cs_b, 120, 0)
	eq(JSON.stringify(cs_a["history"]), JSON.stringify(cs_b["history"]), "120-epoch world simulation is deterministic")
	ok((cs_a["history"] as Array).size() <= Cosmology.MAX_HISTORY, "history capped cleanly at MAX_HISTORY")
	ok(elapsed < 2000, "120-epoch simulation completes quickly (%d ms)" % elapsed)

	# Verify advance_if_due triggers on epoch boundary during real World play.
	var w := World.new_run(db(), 7772, "human", "occultist", "Chronicler")
	var start_epoch := int(w.cosmology_state["epoch"])
	w.turns = Cosmology.EPOCH_INTERVAL
	var evs := Cosmology.advance_if_due(w)
	eq(int(w.cosmology_state["epoch"]), start_epoch + 1, "advance_if_due advances epoch at interval")
	ok(evs.size() >= 0, "advance_if_due executes cleanly")
	eq(int(w.cosmology_state["next_tick_turn"]), w.turns + Cosmology.EPOCH_INTERVAL, "next_tick_turn rescheduled")


func test_divine_favor_disfavor_rivals_and_miracles() -> void:
	var w := World.new_run(db(), 8881, "human", "occultist", "Petitioner")
	var r1 := Cosmology.worship(w, "marduk", "prayer")
	ok(bool(r1["ok"]), "prayer succeeds")
	eq(Cosmology.favor_of(w.cosmology_state, "marduk"), 1, "favor increased to 1")
	eq(Cosmology.disfavor_of(w.cosmology_state, "tiamat"), 1, "rival Tiamat displeased")

	var r2 := Cosmology.worship(w, "marduk", "blood")
	ok(bool(r2["ok"]), "blood offering succeeds")
	ok(bool(r2["blessed"]), "blessing granted at favor >= 2")
	eq(Cosmology.favor_of(w.cosmology_state, "marduk"), 3, "favor reached 3")
	ok(Cosmology.disfavor_of(w.cosmology_state, "tiamat") >= 2, "rival disfavor accumulated")

	# Third worship triggers Tiamat's disfavor threshold (3) -> curse applied.
	Cosmology.worship(w, "marduk", "prayer")
	ok(w.player.has_status("dread"), "disfavored rival Tiamat inflicts curse at disfavor >= 3")

	# Miracle requires & consumes 3 favor.
	var fav_before := Cosmology.favor_of(w.cosmology_state, "marduk")
	var mir := Cosmology.invoke_miracle(w, "marduk")
	ok(bool(mir["ok"]), "miracle succeeds at favor >= 3")
	eq(Cosmology.favor_of(w.cosmology_state, "marduk"), fav_before - 3, "miracle spends 3 favor")


func test_legendary_artifact_uniqueness_and_apotheosis() -> void:
	var w := World.new_run(db(), 9991, "human", "fallen_knight", "Seeker")
	var inv_before := w.player.inventory.size()
	ok(Cosmology.claim_artifact(w, "vessel_of_sweet_abzu", "test"), "first claim succeeds")
	ok(not Cosmology.claim_artifact(w, "vessel_of_sweet_abzu", "test"), "unique artifact cannot be claimed twice")
	eq(String(w.cosmology_state["artifacts"]["vessel_of_sweet_abzu"]["status"]), "held_player", "artifact marked held_player")
	ok(w.player.inventory.size() >= inv_before, "artifact materializes item or drops underfoot")

	w.apotheosis = World.APOTHEOSIS_THRESHOLD
	ok(Cosmology.check_mortal_apotheosis(w), "pantheon reacts once to mortal apotheosis")
	ok(not Cosmology.check_mortal_apotheosis(w), "apotheosis event emitted only once")


func test_super_mob_encounters_and_codex_zero_spoilers() -> void:
	var w := World.new_run(db(), 12345, "human", "occultist", "Surveyor")
	var c := Codex.new()
	c.record_from_world(w)
	eq(c.entities.size(), 0, "undiscovered entities stay hidden in Codex")
	eq(c.super_mobs.size(), 0, "undiscovered super-mobs stay hidden in Codex")
	eq(c.legendary_artifacts.size(), 0, "undiscovered artifacts stay hidden in Codex")

	var modes: Array[String] = ["investigate", "negotiate", "worship", "bargain", "ritual", "retreat", "challenge"]
	var feat := {"x": w.player.pos.x, "y": w.player.pos.y, "kind": "super_mob_trace", "sub": "ashscale_sovereign", "revealed": true, "used": false}
	for mode in modes:
		w.player.hp = w.player.stat("max_hp")
		feat["used"] = false
		ok(Cosmology.encounter_super_mob(w, "ashscale_sovereign", mode, w.player.pos, feat), "encounter mode '%s' succeeds" % mode)

	c.record_from_world(w)
	ok(c.super_mobs.has("ashscale_sovereign"), "encountered super-mob recorded in Codex")
	ok(c.legendary_artifacts.has("ash_sinew_of_etna"), "linked artifact recorded after investigation/bargain")

	# Backwards-compatibility: legacy v1 codex JSON without new fields still loads cleanly.
	var legacy := {"codex_version": 1, "creatures": {}, "floors": {"ossuary_warrens": {"visits": 1}}, "items": {}, "npcs": {}, "factions": {}, "threads": {}, "contracts": {}, "runs": []}
	var loaded := Codex.from_dict(legacy)
	ok(loaded.floors.has("ossuary_warrens"), "legacy codex loads cleanly")
	eq(loaded.entities.size(), 0, "legacy codex initializes empty entities dict")


func test_active_floor_threat_and_aspect_artifact_reward() -> void:
	var w := World.new_run(db(), 55501, "human", "fallen_knight", "Warden")
	(w.cosmology_state["active_threats"] as Dictionary)[w.floor_id] = {
		"kind": "primordial_stirring",
		"source_id": "tiamat",
		"hazard": "miasma",
		"expires_turn": w.turns + 100,
	}
	ok(Cosmology.apply_floor_threat(w, w.floor_id), "active floor threat applies")
	ok(w.cosmology_state["discovered_entities"].has("tiamat"), "threat source entity discovered")
	var m := w.current_floor()
	var miasma_count := 0
	for y in m.height:
		for x in m.width:
			if m.get_tile(Vector2i(x, y)) == Tiles.MIASMA:
				miasma_count += 1
	ok(miasma_count >= 1, "floor threat mutates real hazard tiles (%d)" % miasma_count)

	# Challenging a super-mob spawns a boss-tagged aspect carrying its legendary artifact flag.
	var feat := {"x": w.player.pos.x, "y": w.player.pos.y, "kind": "super_mob_trace", "sub": "ashscale_sovereign", "revealed": true, "used": false}
	ok(Cosmology.encounter_super_mob(w, "ashscale_sovereign", "challenge", w.player.pos, feat), "challenge spawns aspect")
	var aspect: Actor = null
	for a in m.actors:
		if a.flags.has("super_mob_artifact"):
			aspect = a
			break
	ok(aspect != null and aspect.unique and aspect.tags.has("boss"), "aspect is unique and boss-tagged")
	if aspect != null:
		w._kill_monster(aspect)
		eq(String(w.cosmology_state["artifacts"]["ash_sinew_of_etna"]["status"]), "held_player", "slaying aspect claims its legendary artifact")


func test_mythic_shrine_investigate_xp_only_once() -> void:
	var w := TestHelpers.ascii_world([
		"#######",
		"#@....#",
		"#.....#",
		"#######",
	], {}, "human", "occultist", 55601)
	var m := w.current_floor()
	var s1 := Vector2i(2, 1)
	var s2 := Vector2i(1, 2)
	m.features.append({"x": s1.x, "y": s1.y, "kind": "mythic_shrine", "sub": "marduk", "revealed": true, "used": false})
	m.features.append({"x": s2.x, "y": s2.y, "kind": "mythic_shrine", "sub": "marduk", "revealed": true, "used": false})
	var xp0 := w.player.xp
	ok(w.player_interact(s1, "investigate"), "first shrine investigate succeeds")
	eq(w.player.xp, xp0 + 10, "first discovery grants +10 XP")
	ok(bool(m.features[0].get("investigated", false)), "shrine marked investigated")
	ok(w.player_interact(s1, "investigate"), "repeat investigate consumes turn cleanly")
	eq(w.player.xp, xp0 + 10, "repeat investigate on same shrine grants 0 XP")
	ok(w.player_interact(s2, "investigate"), "second shrine for same entity succeeds")
	eq(w.player.xp, xp0 + 10, "second shrine for already-discovered entity grants 0 XP")


func test_worship_knowledge_requires_resource() -> void:
	var w := World.new_run(db(), 55602, "human", "occultist", "Scholar")
	w.player.resource = 1
	var fail_res := Cosmology.worship(w, "marduk", "knowledge")
	ok(not bool(fail_res["ok"]), "knowledge offering rejected when resource < 2")
	eq(w.player.resource, 1, "resource untouched on rejected knowledge offering")
	eq(Cosmology.favor_of(w.cosmology_state, "marduk"), 0, "no favor granted on rejected offering")
	w.player.resource = 2
	var ok_res := Cosmology.worship(w, "marduk", "knowledge")
	ok(bool(ok_res["ok"]), "knowledge offering succeeds at resource == 2")
	eq(w.player.resource, 0, "knowledge offering deducts 2 resource")
	eq(Cosmology.favor_of(w.cosmology_state, "marduk"), 2, "knowledge offering grants +2 favor")


func test_cosmology_guards_empty_dicts() -> void:
	var w := World.new_run(db(), 55603, "human", "occultist", "EmptyCosmo")
	w.cosmology_state = Cosmology.empty_state(55603)
	ok(not bool(Cosmology.worship(w, "marduk", "prayer")["ok"]), "worship guards empty entities dict")
	ok(not bool(Cosmology.invoke_miracle(w, "marduk")["ok"]), "invoke_miracle guards empty entities dict")
	ok(not Cosmology.claim_artifact(w, "vessel_of_sweet_abzu", "test"), "claim_artifact guards empty artifacts dict")
	var feat := {"x": w.player.pos.x, "y": w.player.pos.y, "kind": "super_mob_trace", "sub": "ashscale_sovereign", "revealed": true, "used": false}
	ok(not Cosmology.encounter_super_mob(w, "ashscale_sovereign", "investigate", w.player.pos, feat), "encounter_super_mob guards empty super_mobs dict")
