extends TestCase
## M7.2 regression: active talents that no bot policy ever used in the M7.1
## soaks (14 of them, mostly situational cleanses and repositioning). Bot
## silence is not proof they work, so each is driven directly here.

const CLASS_OF := {
	"unyielding_march": "fallen_knight", "unbroken_wall": "preliator_warden",
	"transmute_pain": "occultist", "quiet_absolution": "rite_weaver", "cleanse_vapor": "false_light_alchemist",
	"fade_to_ash": "assassin", "backstep": "assassin", "vault_step": "tithe_marksman",
	"chain_reversal": "rite_weaver", "unwork_chains": "ophite_binder",
	"rite_blink": "rite_weaver", "slip_the_margin": "ophite_binder",
	"volatile_salve": "false_light_alchemist", "philosophers_loan": "false_light_alchemist",
}


func _world(tid: String, rows: Array = ["#######", "#.....#", "#..@..#", "#.....#", "#######"], monsters: Dictionary = {}) -> World:
	var w := TestHelpers.ascii_world(rows, monsters, "human", String(CLASS_OF[tid]))
	w.player.talents[tid] = 1
	w.player.resource = 99
	return w


func test_every_previously_unused_talent_is_defined_and_class_matched() -> void:
	for tid in CLASS_OF:
		ok(db().has("talents", tid), "%s exists" % tid)
		eq(String(db().get_def("talents", tid)["class_id"]), String(CLASS_OF[tid]), "%s belongs to its calling" % tid)
		eq(String(db().get_def("talents", tid)["kind"]), "active", "%s is active" % tid)


func test_heal_and_brace_talents() -> void:
	for tid in ["unyielding_march", "unbroken_wall"]:
		var w := _world(tid)
		w.player.hp = 1
		ok(w.player_use_talent(tid), "%s usable" % tid)
		ok(w.player.hp > 1, "%s mends" % tid)
		ok(w.player.has_status("braced"), "%s braces" % tid)
		ok(w.player.cooldown(tid) > 0, "%s starts a cooldown" % tid)


func test_cleanse_and_heal_talents() -> void:
	for tid in ["transmute_pain", "quiet_absolution", "cleanse_vapor"]:
		var w := _world(tid)
		w.player.hp = 1
		w.apply_status(w.player, "reckoning")
		w.apply_status(w.player, "isolation")
		ok(w.player_use_talent(tid), "%s usable" % tid)
		ok(w.player.hp > 1, "%s heals" % tid)
		ok(not w.player.has_status("reckoning"), "%s clears reckoning" % tid)
		ok(not w.player.has_status("isolation"), "%s clears isolation" % tid)
	var w2 := _world("volatile_salve")
	w2.player.hp = 1
	w2.apply_status(w2.player, "bleeding")
	ok(w2.player_use_talent("volatile_salve"), "volatile_salve usable")
	ok(w2.player.hp > 1 and not w2.player.has_status("bleeding"), "volatile_salve mends and stops bleeding")


func test_chain_breaking_talents() -> void:
	for tid in ["chain_reversal", "unwork_chains"]:
		var w := _world(tid)
		w.apply_status(w.player, "isolation")
		w.apply_status(w.player, "bleeding")
		w.apply_status(w.player, "pinned")
		w.subjugation = 4
		ok(w.player_use_talent(tid), "%s usable" % tid)
		for sid in ["isolation", "bleeding", "pinned"]:
			ok(not w.player.has_status(sid), "%s clears %s" % [tid, sid])
		ok(w.subjugation < 4, "%s lowers Subjugation" % tid)


func test_repositioning_talents() -> void:
	for tid in ["backstep", "vault_step"]:
		var w := _world(tid, ["########", "#.@g...#", "########"], {"g": "ghoul"})
		var before := w.player.pos
		ok(w.player_use_talent(tid), "%s usable" % tid)
		ok(Grid.chebyshev(w.player.pos, TestHelpers.monster(w, "ghoul").pos) >= 1, "%s keeps a legal tile" % tid)
		ok(w.player.pos != before or w.player.has_status("veiled"), "%s moves or veils" % tid)
	var wf := _world("fade_to_ash")
	ok(wf.player_use_talent("fade_to_ash"), "fade_to_ash usable")
	ok(wf.player.has_status("veiled"), "fade_to_ash veils")
	for tid in ["rite_blink", "slip_the_margin"]:
		var w := _world(tid)
		w.apply_status(w.player, "pinned")
		var dest := w._best_blink_tile(w.current_floor(), 4)
		ok(dest.x >= 0, "%s finds a tile" % tid)
		ok(w.player_use_talent(tid, dest), "%s usable" % tid)
		eq(w.player.pos, dest, "%s lands on the target" % tid)
		ok(not w.player.has_status("pinned"), "%s frees a pinned player" % tid)


func test_philosophers_loan_adds_no_apotheosis() -> void:
	var w := _world("philosophers_loan")
	var apo := w.apotheosis
	ok(w.player_use_talent("philosophers_loan"), "usable")
	ok(w.player.has_status("false_light"), "brightens the hand")
	eq(w.apotheosis, apo, "borrowed light adds no Apotheosis")
	var fl_turns := 0
	for s in w.player.statuses:
		if s["id"] == "false_light":
			fl_turns = int(s["turns"])
	eq(fl_turns, 7, "philosophers_loan applies brief 8-turn false_light (7 after action tick)")


func _talent_world(tid: String, class_id: String, map_rows: Array = ["#####", "#@.g#", "#####"]) -> World:
	var w := TestHelpers.ascii_world(map_rows, {"g": "ghoul"} if map_rows[1].contains("g") else {}, "human", class_id)
	w.player.level = 3
	w.player.talents[tid] = 1
	w.player.resource = 20
	return w


func test_phase2_talent_and_trait_parity() -> void:
	# bulwark_stance reduces ranged/special damage by 25%, not melee/traps.
	var wb := TestHelpers.ascii_world([
		"#####",
		"#@..#",
		"#####",
	], {}, "human", "preliator_warden")
	wb.apply_status(wb.player, "braced")
	var hp0 := wb.player.hp
	wb.apply_damage(wb.player, 8, "melee", "physical", false)
	eq(wb.player.hp, hp0 - 8, "bulwark_stance does not reduce non-ranged/special damage")
	wb.apply_damage(wb.player, 8, "bolt", "physical", true)
	eq(wb.player.hp, hp0 - 8 - 6, "bulwark_stance reduces ranged/special damage by 25%% (8 -> 6)")

	# iron_posture grants net +2 Stamina.
	var wi := _talent_world("iron_posture", "preliator_warden", ["#####", "#@..#", "#####"])
	wi.player.resource = 4
	ok(wi.player_use_talent("iron_posture"), "iron_posture usable")
	eq(wi.player.resource, 6, "iron_posture grants net +2 Stamina")

	# backstep refuses while pinned and grants 2-turn veiled.
	var wbk := _world("backstep")
	wbk.apply_status(wbk.player, "pinned")
	ok(not wbk.player_use_talent("backstep"), "backstep blocked while pinned")
	wbk._remove_status(wbk.player, "pinned")
	ok(wbk.player_use_talent("backstep"), "backstep usable when unpinned")
	var v_turns := 0
	for s in wbk.player.statuses:
		if s["id"] == "veiled":
			v_turns = int(s["turns"])
	eq(v_turns, 1, "backstep grants 2-turn veiled (1 after action tick)")

	# solar_distillate inflicts Hexed (not Exposure).
	var ws := _talent_world("solar_distillate", "false_light_alchemist")
	var gs := TestHelpers.monster(ws, "ghoul")
	ok(ws.player_use_talent("solar_distillate", gs.pos), "solar_distillate usable")
	ok(gs.has_status("hexed") and not gs.has_status("exposure"), "solar_distillate inflicts hexed")

	# chain_binder reduces subjugation on margin_collapse, radiant_rebuke, and arterial_cut.
	var wc := _talent_world("margin_collapse", "ophite_binder")
	wc.player.traits.append("chain_binder")
	wc.subjugation = 3
	ok(wc.player_use_talent("margin_collapse"), "margin_collapse usable")
	eq(wc.subjugation, 2, "chain_binder triggers on margin_collapse (unmaking_chorus)")

	# Re-applying bleeding onto an already-bleeding sundered target does not repeat 3 hemorrhage damage.
	var wh := TestHelpers.ascii_world([
		"#####",
		"#@.g#",
		"#####",
	], {"g": "ghoul"}, "human", "assassin")
	var gh := TestHelpers.monster(wh, "ghoul")
	gh.hp = 30
	wh.apply_status(gh, "sundered")
	wh.apply_status(gh, "bleeding")
	eq(gh.hp, 27, "first bleeding on sundered triggers 3 hemorrhage damage")
	wh.apply_status(gh, "bleeding")
	eq(gh.hp, 27, "re-applying bleeding does not repeat hemorrhage damage")
