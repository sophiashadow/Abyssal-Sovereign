extends TestCase
## Save format: round trip, resumed runs match uninterrupted ones, atomic
## file IO, and rejection of unsupported or corrupt saves.

const TEST_PATH := "user://test_run.save.json"


func _through_json(w: World) -> Dictionary:
	var json := JSON.new()
	json.parse(JSON.stringify(w.to_dict()))
	return json.data


func _reload(w: World) -> World:
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), _through_json(w), errors)
	eq(errors.size(), 0, "no load errors: %s" % ", ".join(errors))
	return w2


func test_v1_save_migrates_to_v2() -> void:
	var w := World.new_run(db(), 4242, "cambion", "occultist", "Mig")
	var d := _through_json(w)
	d["save_version"] = 1
	d["player"].erase("mask")
	d["player"].erase("mask_risk")
	d["player"]["traits"].erase("mask_stances")
	for k in d["floors"]:
		for a in d["floors"][k]["actors"]:
			a.erase("mask")
			a.erase("mask_risk")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v1 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated world loaded")
	if w2 != null:
		eq(w2.player.mask, "bare_face", "default mask applied")
		eq(w2.player.mask_risk, 0, "default mask_risk applied")
		ok(w2.player.has_trait("mask_stances"), "v1 occultist receives mask_stances trait")
		eq(w2.apotheosis, 0, "default apotheosis applied")
		eq(w2.way_serpent, 0, "default way_serpent applied")
		eq(w2.way_return, 0, "default way_return applied")


func test_v2_save_migrates_to_v3() -> void:
	var w := World.new_run(db(), 4242, "human", "assassin", "Mig2")
	var d := _through_json(w)
	d["save_version"] = 2
	d.erase("apotheosis")
	d.erase("way_serpent")
	d.erase("way_return")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v2 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v2 world loaded")
	if w2 != null:
		eq(w2.apotheosis, 0, "default apotheosis")
		eq(w2.way_serpent, 0, "default way_serpent")
		eq(w2.way_return, 0, "default way_return")


func test_v3_save_migrates_to_v4() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig3")
	var d := _through_json(w)
	d["save_version"] = 3
	d["player"].erase("stat_points")
	d["player"].erase("talent_points")
	d["player"].erase("resource")
	d["player"].erase("talents")
	d["player"].erase("cooldowns")
	d["player"]["traits"].erase("adaptable")
	for k in d["floors"]:
		for a in d["floors"][k]["actors"]:
			a.erase("stat_points")
			a.erase("talent_points")
			a.erase("resource")
			a.erase("talents")
			a.erase("cooldowns")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v3 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v3 world loaded")
	if w2 != null:
		eq(w2.player.talent_points, 1, "default talent_points applied")
		ok(w2.player.has_trait("adaptable"), "human receives adaptable trait")


func test_v4_save_migrates_to_v5() -> void:
	var w := World.new_run(db(), 4242, "revenant", "occultist", "Mig4")
	var d := _through_json(w)
	d["save_version"] = 4
	d["player"].erase("resists")
	d["player"].erase("specials")
	d["player"].erase("elite")
	for k in d["floors"]:
		for a in d["floors"][k]["actors"]:
			a.erase("resists")
			a.erase("specials")
			a.erase("elite")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v4 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v4 world loaded")
	if w2 != null:
		eq(w2.player.is_elite, false, "default elite flag applied")
		ok(w2.player.specials.is_empty(), "default specials empty")


func test_v5_save_migrates_to_v6() -> void:
	var w := World.new_run(db(), 4242, "human", "assassin", "Mig5")
	var d := _through_json(w)
	d["save_version"] = 5
	d.erase("id_known")
	d.erase("id_aliases")
	d.erase("uniques")
	for it in d["player"]["inv"]:
		for k in ["rar", "aff", "buc", "idn", "mods", "res", "dt", "st"]:
			it.erase(k)
	for slot in d["player"]["eq"]:
		for k in ["rar", "aff", "buc", "idn", "mods", "res", "dt", "st"]:
			d["player"]["eq"][slot].erase(k)
	for k in d["floors"]:
		for it in d["floors"][k]["items"]:
			for fk in ["rar", "aff", "buc", "idn", "mods", "res", "dt", "st"]:
				it.erase(fk)
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v5 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v5 world loaded")
	if w2 != null:
		eq(w2.player.inventory[0].buc, "uncursed", "default buc applied")
		ok(w2.player.inventory[0].identified, "default identified applied")


func test_v6_save_migrates_to_v7() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig6")
	var d := _through_json(w)
	d["save_version"] = 6
	for k in d["floors"]:
		d["floors"][k].erase("features")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v6 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v6 world loaded")
	if w2 != null:
		ok(w2.current_floor().features is Array, "features list restored")


func test_v7_save_migrates_to_v8() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig7")
	var d := _through_json(w)
	d["save_version"] = 7
	d.erase("subjugation")
	d.erase("contract")
	d.erase("contract_progress")
	d.erase("contract_log")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v7 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v7 world loaded")
	if w2 != null:
		eq(w2.subjugation, 0, "default subjugation applied")
		eq(w2.contract, "", "default contract empty")
		eq(w2.contract_progress, 0, "default contract_progress zero")
		ok(w2.contract_log.is_empty(), "default contract_log empty")


func test_v8_save_migrates_to_v9() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig8")
	var d := _through_json(w)
	d["save_version"] = 8
	var legacy_floors := {}
	for fid in d["floors"]:
		var fl: Dictionary = d["floors"][fid]
		fl.erase("floor_id")
		fl.erase("portals")
		legacy_floors[str(int(fl["depth"]))] = fl
	d["floors"] = legacy_floors
	d.erase("floor_id")
	d.erase("atlas")
	d.erase("visited_floors")
	d.erase("max_sphere_reached")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v8 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v8 world loaded")
	if w2 != null:
		eq(w2.floor_id, "ossuary_warrens", "spine floor_id restored")
		ok(w2.visited_floors.has("ossuary_warrens"), "visited_floors backfilled")
		eq(w2.max_sphere_reached, 1, "max_sphere_reached backfilled")


func test_v9_save_migrates_to_v10() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig9")
	var d := _through_json(w)
	d["save_version"] = 9
	d.erase("npc_standing")
	d.erase("faction_flags")
	d.erase("npcs_met")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v9 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v9 world loaded")
	if w2 != null:
		ok(w2.npc_standing.is_empty(), "npc_standing backfilled")
		ok(w2.faction_flags.is_empty(), "faction_flags backfilled")
		ok(w2.npcs_met.is_empty(), "npcs_met backfilled")


func test_v10_save_migrates_to_v11() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig10")
	var d := _through_json(w)
	d["save_version"] = 10
	d.erase("threads_state")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v10 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v10 world loaded")
	if w2 != null:
		ok(w2.threads_state.has("active") and w2.threads_state.has("completed"), "threads_state backfilled")


func test_v12_save_migrates_to_v13() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig12")
	var d := _through_json(w)
	d["save_version"] = 12
	d.erase("cosmology_state")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v12 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v12 world loaded")
	if w2 != null:
		ok(Cosmology.is_valid_state(w2.cosmology_state), "cosmology_state backfilled validly")


func test_v13_save_migrates_to_v14() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig13")
	w.conduct_no_damage = true
	w.conduct_melee_only = true
	var d := _through_json(w)
	d["save_version"] = 13
	d.erase("conduct")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v13 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v13 world loaded")
	if w2 != null:
		ok(not w2.conduct_no_damage and not w2.conduct_no_healing and not w2.conduct_melee_only,
			"legacy run loads untracked (no conduct claimed)")
		w2.conduct_no_damage = true
		var w3 := _reload(w2)
		ok(w3.conduct_no_damage, "conduct survives save/load round trip")


func test_round_trip_is_exact() -> void:
	var w := World.new_run(db(), 4242, "cambion", "occultist", "Rt")
	w.player_spend_stat("will")
	w.player_learn_talent("gaze_of_lilith")
	AutoPlayer.new(w).play(60)
	var w2 := _reload(w)
	eq(JSON.stringify(w2.to_dict()), JSON.stringify(w.to_dict()), "serializes identically after load")


## The strongest save test: a run saved and resumed midway must end exactly
## like the same run played straight through.
func test_resumed_run_matches_uninterrupted_run() -> void:
	for seed_value in [11, 2026, 90001]:
		var straight := World.new_run(db(), seed_value, "human", "fallen_knight", "S")
		AutoPlayer.new(straight).play(400)
		var resumed := World.new_run(db(), seed_value, "human", "fallen_knight", "S")
		AutoPlayer.new(resumed).play(150)
		resumed = _reload(resumed)
		AutoPlayer.new(resumed).play(250)
		eq(JSON.stringify(resumed.to_dict()), JSON.stringify(straight.to_dict()), "seed %d resumed == straight" % seed_value)


func test_save_io_writes_atomically_and_loads() -> void:
	var w := World.new_run(db(), 7, "revenant", "assassin", "Io")
	AutoPlayer.new(w).play(30)
	SaveIO.delete(TEST_PATH)
	eq(SaveIO.save(w, TEST_PATH), OK, "saved")
	ok(SaveIO.exists(TEST_PATH), "file exists")
	ok(not FileAccess.file_exists(TEST_PATH + ".tmp"), "no temp file left behind")
	var errors: PackedStringArray = []
	var w2 := SaveIO.load_world(db(), errors, TEST_PATH)
	ok(w2 != null, "loaded")
	if w2 != null:
		eq(JSON.stringify(w2.to_dict()), JSON.stringify(w.to_dict()), "identical")
	eq(SaveIO.save(w, TEST_PATH), OK, "overwrite works")
	SaveIO.delete(TEST_PATH)
	ok(not SaveIO.exists(TEST_PATH), "deleted")


func _expect_rejected(d: Variant, what: String) -> void:
	var errors: PackedStringArray = []
	var w := World.from_dict(db(), d, errors)
	ok(w == null, "%s: rejected" % what)
	ok(errors.size() > 0, "%s: explained" % what)


func test_unsupported_version_is_rejected() -> void:
	var d := _through_json(World.new_run(db(), 1, "human", "assassin", "V"))
	d["save_version"] = 99
	_expect_rejected(d, "future version")
	d.erase("save_version")
	_expect_rejected(d, "no version")


func test_corrupt_saves_are_rejected_not_crashed() -> void:
	var base := _through_json(World.new_run(db(), 3, "human", "occultist", "C"))
	var cases := {
		"missing player": func(d: Dictionary) -> void: d.erase("player"),
		"player missing hp": func(d: Dictionary) -> void: d["player"].erase("hp"),
		"unknown monster": func(d: Dictionary) -> void: d["floors"][d["floor_id"]]["actors"][0]["t"] = "not_a_monster",
		"unknown item": func(d: Dictionary) -> void: d["player"]["inv"].append({"id": 999, "t": "nope", "q": 1, "x": 0, "y": 0}),
		"truncated terrain": func(d: Dictionary) -> void: d["floors"][d["floor_id"]]["tiles"] = "AAAA",
		"floors not an object": func(d: Dictionary) -> void: d["floors"] = [],
		"bad rng": func(d: Dictionary) -> void: d["rng"] = "banana",
		"unknown species": func(d: Dictionary) -> void: d["player"]["species"] = "angel",
		"bad slot": func(d: Dictionary) -> void: d["player"]["eq"]["crown"] = d["player"]["eq"]["weapon"],
		"current floor missing": func(d: Dictionary) -> void:
			d["depth"] = 3
			d["floor_id"] = "gilded_choir",
		"out-of-range depth": func(d: Dictionary) -> void: d["depth"] = 99,
		"invalid mask": func(d: Dictionary) -> void: d["player"]["mask"] = "bogus",
		"string save_version": func(d: Dictionary) -> void: d["save_version"] = "3",
	}
	for what in cases:
		var d: Dictionary = base.duplicate(true)
		(cases[what] as Callable).call(d)
		_expect_rejected(d, what)


func test_unreadable_file_is_rejected() -> void:
	var f := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	f.store_string("{\"save_version\": 1, \"pla")
	f.close()
	var errors: PackedStringArray = []
	ok(SaveIO.load_world(db(), errors, TEST_PATH) == null, "truncated file rejected")
	ok(errors.size() > 0 and errors[0].contains("unreadable"), "explained")
	SaveIO.delete(TEST_PATH)
	errors.clear()

	var f2 := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	f2.store_string("[1, 2, 3]")
	f2.close()
	ok(SaveIO.load_world(db(), errors, TEST_PATH) == null, "non-object JSON rejected")
	ok(errors.size() > 0 and errors[0].contains("JSON object"), "non-object JSON has clear message")
	SaveIO.delete(TEST_PATH)
	errors.clear()

	# Additional SaveCheck structural bounds.
	var base := _through_json(World.new_run(db(), 3, "human", "occultist", "S"))
	var extra_cases := {
		"negative w and h": func(d: Dictionary) -> void:
			d["floors"][d["floor_id"]]["w"] = -5
			d["floors"][d["floor_id"]]["h"] = -5,
		"invalid state": func(d: Dictionary) -> void: d["state"] = 9,
		"dead hp in playing state": func(d: Dictionary) -> void:
			d["state"] = 0
			d["player"]["hp"] = 0,
		"bad item quantity": func(d: Dictionary) -> void: d["player"]["inv"][0]["q"] = 0,
		"bad status turns": func(d: Dictionary) -> void: d["player"]["statuses"].append({"id": "braced", "turns": -1}),
		"bad threads_state active type": func(d: Dictionary) -> void: d["threads_state"]["active"] = [],
		"bad portal target": func(d: Dictionary) -> void: d["floors"][d["floor_id"]]["portals"].append({"x": 1, "y": 1, "target": "no_such_floor"}),
		"bad atlas target": func(d: Dictionary) -> void: d["atlas"]["no_such_floor"] = [],
	}
	for what in extra_cases:
		var d: Dictionary = base.duplicate(true)
		(extra_cases[what] as Callable).call(d)
		_expect_rejected(d, what)
	ok(SaveIO.load_world(db(), errors, TEST_PATH) == null, "missing file")
	eq(errors[0] if errors.size() > 0 else "", "no saved run", "explained")


func test_v14_save_migrates_to_v15() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Mig14")
	var d := _through_json(w)
	d["save_version"] = 14
	d.erase("affix_memory")
	var errors: PackedStringArray = []
	var w2 := World.from_dict(db(), d, errors)
	eq(errors.size(), 0, "v14 save migrates cleanly: %s" % ", ".join(errors))
	ok(w2 != null, "migrated v14 world loaded")
	if w2 != null:
		eq(w2.affix_property_memory.size(), 0, "legacy run loads with empty affix memory")
		eq(w2.inferior_item_ids.size(), 0, "legacy run loads with no inferior markers")


func test_affix_memory_survives_save_load_round_trip() -> void:
	var w := World.new_run(db(), 4242, "human", "fallen_knight", "Affix")
	var a := w._new_item("notched_longsword")
	Affixes.apply_affix(a, "brutal")
	a.identified = false
	w.identify_item(a)
	var b := w._new_item("notched_longsword")
	Affixes.apply_affix(b, "brutal")
	b.identified = false
	w.identify_item(b)
	ok(w.inferior_item_ids.has(b.id), "second identical brutal blade is marked inferior")
	ok(w.affix_property_memory.has("notched_longsword"), "memory recorded the template")
	var w2 := _reload(w)
	ok(w2 != null, "round trip loaded")
	if w2 == null:
		return
	eq(w2.affix_property_memory, w.affix_property_memory, "affix memory survives JSON save/load unchanged")
	eq(w2.inferior_item_ids, w.inferior_item_ids, "inferior markers survive JSON save/load unchanged")
	var c := w2._new_item("notched_longsword")
	Affixes.apply_affix(c, "brutal")
	c.identified = false
	w2.identify_item(c)
	ok(w2.inferior_item_ids.has(c.id), "after load, a later duplicate is still compared against the saved history")
	var d := _through_json(w)
	d["affix_memory"] = "garbage"
	var errors: PackedStringArray = []
	var w3 := World.from_dict(db(), d, errors)
	ok(w3 != null and errors.is_empty(), "malformed affix memory does not block loading")
	if w3 != null:
		eq(w3.affix_property_memory.size(), 0, "malformed affix memory loads empty")
