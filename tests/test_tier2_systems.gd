extends TestCase
## Automated verification for Tier 2 systems (T2.2-T2.5):
## - T2.2: run-level affix memory & non-spoiling inferior-duplicate tagging
## - T2.3: delayed pressure-plate traps & linked emitters
## - T2.4: terrain-adaptive ambush_choke room archetypes
## - T2.5: voluntary conduct mastery seals in Morgue


func test_t22_affix_memory_and_inferior_duplicate() -> void:
	var w := World.new_run(db(), 2201, "human", "fallen_knight", "Affix")
	w.player.equipment.erase("weapon")
	var good := w._new_item("notched_longsword")
	good.affixes.clear()
	Affixes.apply_affix(good, "brutal")
	good.identified = false
	eq(w.knows_affix("brutal"), false, "unidentified affix not yet memorized")
	ok(w.identify_item(good), "identify_item returns true on first reveal")
	ok(w.knows_affix("brutal"), "identifying records affix in run memory")
	w.player.equipment["weapon"] = good

	# Strictly worse duplicate of the same base template
	var worse := w._new_item("notched_longsword")
	worse.identified = true
	ok(Assist.is_inferior_duplicate(w, worse), "strictly worse identified dupe is flagged")

	# Unidentified dupe must never leak
	worse.identified = false
	ok(not Assist.is_inferior_duplicate(w, worse), "unidentified dupe is never flagged")
	worse.identified = true

	# Qualitative advantages preserve item from inferior tagging
	var fire_blade := w._new_item("notched_longsword")
	fire_blade.identified = true
	fire_blade.bonus_damage_type = "fire"
	ok(not Assist.is_inferior_duplicate(w, fire_blade), "different damage type is not inferior")

	var status_blade := w._new_item("notched_longsword")
	status_blade.identified = true
	status_blade.bonus_status = "burning"
	ok(not Assist.is_inferior_duplicate(w, status_blade), "unique on-hit status is not inferior")

	var blessed_blade := w._new_item("notched_longsword")
	blessed_blade.identified = true
	blessed_blade.buc = "blessed"
	ok(not Assist.is_inferior_duplicate(w, blessed_blade), "blessed item vs uncursed is not inferior")

	# Equip-time identification routes through identify_item() and records affix memory (PR #4)
	var eq_sword := w._new_item("notched_longsword")
	eq_sword.affixes.clear()
	Affixes.apply_affix(eq_sword, "swift")
	eq_sword.identified = false
	eq(w.knows_affix("swift"), false, "unequipped affix not yet memorized")
	w._add_to_inventory(w.player, eq_sword)
	ok(w.player_use(w.player.inventory.find(eq_sword)), "equipping unidentified sword succeeds")
	ok(eq_sword.identified, "equipping identifies the sword")
	ok(w.knows_affix("swift"), "equip-time reveal records affix in run memory")

	# Save/load rebuilds affix_memory with SAVE_VERSION := 15
	var errs: PackedStringArray = []
	var reloaded := World.from_dict(db(), w.to_dict(), errs)
	eq(errs.size(), 0, "v15 save round-trip clean: %s" % ", ".join(errs))
	ok(reloaded.knows_affix("brutal"), "affix_memory rebuilt cleanly on load")
	ok(reloaded.knows_affix("swift"), "equip-time affix_memory rebuilt cleanly on load")


func test_t23_delayed_trap_and_linked_emitter_damage_occupant_only() -> void:
	var w := TestHelpers.ascii_world([
		"#######",
		"#@..g.#",
		"#.....#",
		"#######",
	], {"g": "ghoul"}, "human", "fallen_knight")
	var m := w.current_floor()
	var plate_pos := Vector2i(2, 1)
	var emit_pos := Vector2i(4, 1)
	m.features.append({
		"kind": "trap", "sub": "spike", "x": plate_pos.x, "y": plate_pos.y,
		"revealed": false, "used": false, "delayed_turns": 2, "link_id": "g1", "self_fire": true,
	})
	m.features.append({
		"kind": "emitter", "sub": "cinder", "name": "cinder jet", "damage": "1d4+2",
		"damage_type": "fire", "status": "burning", "radius": 0, "delayed_turns": 2,
		"x": emit_pos.x, "y": emit_pos.y, "revealed": false, "used": false, "link_id": "g1",
	})
	var hp_start := w.player.hp
	var ghoul := TestHelpers.monster(w, "ghoul")
	ghoul.awake = false
	var ghoul_hp_start := ghoul.hp

	# Step onto plate -> arms both plate and linked emitter, zero immediate damage
	w.player_move(Vector2i(1, 0))
	eq(w.player.hp, hp_start, "delayed trap deals no immediate damage")
	var avoid := Assist.avoid_set(m)
	ok(avoid.has(plate_pos), "avoid_set includes ticking trap")
	ok(avoid.has(emit_pos), "avoid_set includes ticking emitter")
	ok(bool(m.features[0].get("is_ticking", false)), "plate is ticking")
	ok(bool(m.features[1].get("is_ticking", false)), "linked emitter is ticking")

	# Step back off plate and wait for countdown to fire on the ghoul only
	w.player_move(Vector2i(-1, 0))
	eq(w.player.hp, hp_start, "player stepped away before blast and stayed unharmed")
	if ghoul.is_alive() and ghoul.pos == emit_pos:
		ok(ghoul.hp < ghoul_hp_start or ghoul.has_status("burning"), "linked emitter struck the ghoul")
	ok(not bool(m.features[0].get("is_ticking", false)), "plate finished firing")
	ok(not bool(m.features[1].get("is_ticking", false)), "emitter finished firing")


func test_t24_terrain_adaptive_ambush_choke() -> void:
	for tc in [
		["water", Tiles.WATER_SHALLOW],
		["sanctuary", Tiles.SANCTUARY_FLOOR],
		["iron_grate", Tiles.IRON_GRATE],
		["standard", Tiles.WALL],
	]:
		var terrain := String(tc[0])
		var expected_tile := int(tc[1])
		var m := FloorMap.new()
		m.setup(12, 10)
		var r := Rect2i(1, 1, 9, 7)
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				m.set_tile(Vector2i(x, y), Tiles.FLOOR)
		m.up_pos = Vector2i(1, 1)
		var c := Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
		RoomArchetypes._stamp_room(m, r, "ambush_choke", {}, {"terrain": terrain})
		eq(m.get_tile(Vector2i(c.x - 1, c.y)), expected_tile, "%s ambush_choke left tile" % terrain)
		eq(m.get_tile(Vector2i(c.x + 1, c.y)), expected_tile, "%s ambush_choke right tile" % terrain)
		if terrain == "water":
			eq(m.get_tile(c), Tiles.IRON_GRATE, "water ambush_choke adds center grate")


func test_t25_conduct_seals_in_morgue() -> void:
	var w := World.new_run(db(), 2501, "human", "fallen_knight", "Sealed")
	w.state = World.State.WON
	var rng_before := w.rng.get_state_string()
	var seals := Morgue.conduct_seals(w)
	eq(w.rng.get_state_string(), rng_before, "conduct_seals preserves RNG")
	eq(seals.size(), 3, "fresh victory run holds all 3 seals")
	var txt := Morgue.format(w, db())
	ok(txt.find("--- Conducts & Seals ---") >= 0, "Morgue includes Conducts & Seals section")
	ok(txt.find("Seal: Untouched") >= 0 and txt.find("Seal: Unmended") >= 0 and txt.find("Seal: Steel Only") >= 0, "names all 3 victory seals")

	w.conduct_no_damage = false
	w.conduct_no_healing = false
	w.conduct_melee_only = false
	eq(Morgue.conduct_seals(w).size(), 0, "broken conducts yield no seals")
	ok(Morgue.format(w, db()).find("--- Conducts & Seals ---") < 0, "omits section when no conducts hold")

	w.state = World.State.DEAD
	w.conduct_melee_only = true
	ok(Morgue.conduct_seals(w)[0].begins_with("Held: Steel Only"), "death labels unbroken conduct as Held")
