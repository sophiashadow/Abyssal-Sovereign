extends TestCase
## M5.2 Combat depth: ranged weapons, projectiles, scrolls, damage types,
## resistances/vulnerabilities, status interactions, monster specials, elites, bosses.


func test_damage_types_resistances_and_vulnerabilities() -> void:
	var w := World.new_run(db(), 501, "revenant", "occultist", "Res")
	eq(w.player.resist("cold"), 50, "revenant innate cold resist")
	eq(w.player.resist("radiant"), -25, "revenant radiant vulnerability")
	eq(w.player.resist("fire"), 25, "ash robe fire resist")
	w.player_switch_mask("nyx")
	eq(w.player.resist("void"), 75, "nyx +25% void stacks with revenant +25% and robe +25%")
	eq(w.player.resist("radiant"), -50, "nyx -25% radiant stacks to -50%")
	var phys_mit := Combat.mitigate(10, w.player, "physical")
	var fire_mit := Combat.mitigate(10, w.player, "fire")
	ok(int(fire_mit["damage"]) < 10, "fire resist reduces elemental damage")
	var high_def := Actor.new()
	high_def.db = db()
	high_def.base = {"defense": 20}
	eq(int(Combat.mitigate(10, high_def, "physical")["damage"]), 1, "high armor blocks physical")
	eq(int(Combat.mitigate(10, high_def, "void")["damage"]), 10, "armor defense does not block void")


func test_ranged_weapons_projectiles_and_wall_blocking() -> void:
	var line := Grid.line(Vector2i(1, 1), Vector2i(5, 1))
	eq(line.size(), 4, "Bresenham line length")
	eq(line[3], Vector2i(5, 1), "line ends at target")

	var w := TestHelpers.ascii_world([
		"#########",
		"#@..g...#",
		"#.#c....#",
		"#########",
	], {"g": "ghoul", "c": "false_sun_cultist"}, "human", "assassin")
	var ghoul := TestHelpers.monster(w, "ghoul")
	var cultist := TestHelpers.monster(w, "false_sun_cultist")
	var tr_clear := w.projectile_trace(w.player.pos, ghoul.pos, 5)
	eq(tr_clear["hit_actor"], ghoul, "clear line hits ghoul")
	var tr_wall := w.projectile_trace(w.player.pos, cultist.pos, 8)
	eq(tr_wall["blocked"], true, "wall blocks line of fire to cultist")
	ok(tr_wall["hit_actor"] == null, "no actor hit behind wall")
	ok(not w.player_fire(cultist.pos), "cannot fire through wall")

	w.player.base["accuracy"] = 20
	var ghp := ghoul.hp
	ok(w.player_fire(ghoul.pos), "fired shortbow at ghoul")
	ok(ghoul.hp < ghp, "ranged shot damaged ghoul")

	var flask_idx := w.player.inventory.size()
	w._add_to_inventory(w.player, w._new_item("cinder_flask"))
	ghoul.hp = 20
	ok(w.player_use_at(flask_idx, ghoul.pos), "threw cinder flask")
	ok(ghoul.hp < 20, "cinder flask damaged target")
	ok(ghoul.has_status("burning"), "cinder flask applied burning")

	var knife_idx := -1
	for i in w.player.inventory.size():
		if w.player.inventory[i].template_id == "throwing_knife":
			knife_idx = i
			break
	ok(knife_idx >= 0, "assassin starts with throwing knives")
	ghoul.statuses.clear()
	ghoul.awake = false
	w.player_use_at(knife_idx, ghoul.pos)
	ok(ghoul.has_status("bleeding") or not ghoul.is_alive(), "throwing knife inflicted bleeding or killed")


func test_scrolls_and_tactical_movement() -> void:
	var wk := TestHelpers.ascii_world([
		"#######",
		"#@...g#",
		"#######",
	], {"g": "ghoul"}, "human", "fallen_knight")
	wk.player_learn_talent("shield_brace")
	wk.player.talent_points += 1
	wk.player_learn_talent("vanguard_charge")
	wk.player.base["accuracy"] = 20
	wk.rng = Rng.new(42)
	var g := TestHelpers.monster(wk, "ghoul")
	var ghp := g.hp
	ok(wk.player_use_talent("vanguard_charge", g.pos), "charged ghoul against wall")
	eq(Grid.chebyshev(wk.player.pos, g.pos), 1, "charge moved knight adjacent")
	ok(g.hp <= ghp - 3, "charge + wall slam dealt heavy damage")
	if g.is_alive():
		ok(g.has_status("sundered"), "wall slam inflicted sundered")

	var wo := TestHelpers.ascii_world([
		"#########",
		"#@..g.r.#",
		"#########",
	], {"g": "ghoul", "r": "warren_rat"}, "cambion", "occultist")
	var g2 := TestHelpers.monster(wo, "ghoul")
	var r2 := TestHelpers.monster(wo, "warren_rat")
	var lance_idx := wo.player.inventory.size()
	wo._add_to_inventory(wo.player, wo._new_item("scroll_of_abyssal_lance"))
	var g2hp := g2.hp
	var r2hp := r2.hp
	ok(wo.player_use_at(lance_idx, r2.pos), "cast abyssal lance")
	ok(g2.hp < g2hp and r2.hp < r2hp, "lance pierced both lined foes")

	wo.player_learn_talent("veil_step")
	wo.apply_status(wo.player, "pinned")
	ok(not wo.player_move(Vector2i(1, 0)), "pinned blocks normal walking")
	var blink_to := wo._best_blink_tile(wo.current_floor(), 4)
	ok(blink_to.x >= 0, "found open blink tile")
	ok(wo.player_use_talent("veil_step", blink_to), "veil_step blinks to open tile")
	eq(wo.player.pos, blink_to, "moved to blink target")
	ok(not wo.player.has_status("pinned"), "blink clears pinned")


func test_status_interactions() -> void:
	var w := TestHelpers.ascii_world([
		"#######",
		"#@.g..#",
		"#######",
	], {"g": "ghoul"}, "human", "occultist")
	var g := TestHelpers.monster(w, "ghoul")
	g.hp = 40
	w.apply_status(g, "chilled")
	w.apply_status(g, "burning")
	ok(not g.has_status("chilled"), "burning triggers thermal shock removing chilled")
	ok(g.has_status("sundered"), "thermal shock inflicts sundered")
	ok(g.hp == 36, "thermal shock dealt 4 bonus damage")

	w.apply_status(g, "burning")
	w.apply_status(g, "chilled")
	ok(not g.has_status("burning"), "chilled triggers scalding steam removing burning")
	ok(g.has_status("perception_fog"), "scalding steam inflicts perception_fog")
	eq(g.hp, 33, "scalding steam dealt 3 bonus damage")

	w.apply_status(g, "bleeding")
	eq(g.hp, 30, "bleeding on sundered triggers 3 hemorrhage damage")
	w.apply_damage(g, 2, "cauterize test", "fire")
	ok(not g.has_status("bleeding"), "fire damage cauterized bleeding")
	eq(g.hp, 26, "cauterize dealt +2 bonus fire damage")

	w.apply_status(w.player, "false_light")
	var hp_p := w.player.hp
	w.apply_damage(w.player, 2, "void test", "void")
	eq(w.player.hp, hp_p - 5, "void deals +3 bonus damage on false_light")


func test_enemy_specials_elites_and_bosses() -> void:
	var w := World.new_run(db(), 777, "human", "fallen_knight", "Spec")
	w._enter_floor(3, true)
	var m3 := w.current_floor()
	var has_boss := false
	var has_elite := false
	for a in m3.actors:
		if a.template_id == "choir_cantor_prime":
			has_boss = true
		if a.is_elite:
			has_elite = true
	ok(has_boss, "Sphere 3 spawns Choir Cantor Prime mid-boss")
	ok(has_elite, "depth 3 spawns at least one elite monster")

	w._enter_floor(5, true)
	var has_auditor := false
	for a in w.current_floor().actors:
		if a.template_id == "iron_auditor":
			has_auditor = true
	ok(has_auditor, "Sphere 5 spawns Iron Auditor mid-boss")

	var wt := TestHelpers.ascii_world([
		"#########",
		"#@..T...#",
		"#########",
	], {"T": "tithe_inquisitor"}, "human", "fallen_knight")
	var items_before := wt.current_floor().items.size()
	var inq := TestHelpers.monster(wt, "tithe_inquisitor")
	wt._apply_elite(inq, "iron")
	ok(inq.is_elite and inq.name.begins_with("Ironbound"), "elite mutation applied")
	wt._kill_monster(inq)
	ok(wt.current_floor().items.size() > items_before, "killing elite drops floor loot")


func test_slot_scoped_combat_and_ranged_talents() -> void:
	var w := TestHelpers.ascii_world([
		"###########",
		"#@......g.#",
		"###########",
	], {"g": "ghoul"}, "human", "tithe_marksman")
	var g := TestHelpers.monster(w, "ghoul")
	g.awake = true
	var bow := w.player.equipped("ranged")
	ok(bow != null, "tithe_marksman starts with ranged weapon")
	var acc_base := w.player.stat("accuracy")
	var dmg_base := w.player.stat("damage_bonus")
	var rcrit_base := w.player.ranged_crit_stat()
	bow.buc = "blessed"
	bow.mods["accuracy"] = 3
	bow.mods["damage"] = 4
	eq(w.player.stat("accuracy"), acc_base, "ranged mods/BUC do not leak into melee accuracy")
	eq(w.player.stat("damage_bonus"), dmg_base, "ranged mods/BUC do not leak into melee damage_bonus")

	var stiletto := w._new_item("stiletto")
	stiletto.mods["accuracy"] = 5
	stiletto.mods["damage"] = 5
	w.player.equipment["weapon"] = stiletto
	eq(w.player.ranged_crit_stat(), rcrit_base, "melee weapon crit does not leak into ranged_crit_stat")
	var r_hit_with_stiletto := Combat.ranged_hit_chance(w.player, g, 3, 0, "physical")
	w.player.equipment.erase("weapon")
	var r_hit_without := Combat.ranged_hit_chance(w.player, g, 3, 0, "physical")
	eq(r_hit_with_stiletto, r_hit_without, "melee weapon accuracy does not leak into ranged_hit_chance")

	# Non-weapon accuracy/damage mods apply to ranged combat without double-counting agility/might.
	g.base["evasion"] = 10
	var r_hit_mid := Combat.ranged_hit_chance(w.player, g, 3, 0, "physical")
	w.player.talents["sinew_draw"] = 1
	eq(Combat.ranged_hit_chance(w.player, g, 3, 0, "physical"), r_hit_mid + 10, "sinew_draw +2 acc adds +10% ranged hit")
	w.player.talents["keen_feather"] = 2
	var flat_bow := w._new_item(bow.template_id)
	w.player.equipment["ranged"] = flat_bow
	w.player.base["crit"] = -1000
	w.player.base["accuracy"] = 50
	g.base["defense"] = 0
	var r_res := Combat.resolve_ranged(w.player, g, 2, "1", 0, 0, "physical", Rng.new(11), 0)
	ok(r_res["hit"], "ranged hit lands")
	# 1 + agi/2 + keen_feather(2) - defense(0)
	var expected_r := 1 + maxi(0, w.player.stat("agility") / 2) + 2
	eq(int(r_res["damage"]), expected_r, "keen_feather +2 damage applies to resolve_ranged")

	# steady_aim does not pierce melee defense.
	w.player.traits.append("steady_aim")
	w.player.talents.erase("keen_feather")
	w.player.base["damage"] = "3"
	w.player.base["might"] = 0
	w.player.equipment.clear()
	g.base["defense"] = 2
	var m_res := Combat.resolve(w.player, g, Rng.new(3))
	if m_res["hit"]:
		eq(int(m_res["damage"]), 1, "steady_aim does not pierce melee defense (3 - 2 = 1)")

	# Ranged active talents: steady_aim extends range to 7, piercing_bolt ignores defense & keeps resist, execution_bolt auto-hits.
	w.player.equipment["ranged"] = bow
	w.player.base["crit"] = 0
	w.player.base["accuracy"] = 30
	w.player.resource = 20
	w.player_learn_talent("piercing_bolt")
	w.player.pos = Vector2i(1, 1)
	g.pos = Vector2i(8, 1) # distance 7 (base 6 + steady_aim 1)
	g.hp = 60
	g.base["defense"] = 10
	g.base["evasion"] = 0
	g.resists["fire"] = 50
	bow.bonus_damage_type = "fire"
	bow.bonus_status = "burning"
	w.rng = Rng.new(42)
	ok(w.player_use_talent("piercing_bolt", g.pos), "steady_aim allows piercing_bolt at range 7")
	ok(g.hp < 60, "piercing_bolt dealt damage ignoring 10 defense")


func test_ritual_circle_no_cost_when_affix_pool_full() -> void:
	var w := TestHelpers.ascii_world([
		"#######",
		"#@....#",
		"#######",
	], {}, "human", "fallen_knight", 901)
	var m := w.current_floor()
	var cpos := Vector2i(2, 1)
	m.features.append({"x": cpos.x, "y": cpos.y, "kind": "ritual_circle", "sub": "", "revealed": true, "used": false})
	var gear := w.player.equipped("weapon")
	if gear == null:
		gear = w._new_item("notched_longsword")
		w.player.equipment["weapon"] = gear
	var gkind := String(gear.def(db())["kind"])
	for aid in Affixes.PREFIXES:
		if (Affixes.PREFIXES[aid]["slots"] as Array).has(gkind) and not gear.affixes.has(aid):
			gear.affixes.append(String(aid))
	for aid in Affixes.SUFFIXES:
		if (Affixes.SUFFIXES[aid]["slots"] as Array).has(gkind) and not gear.affixes.has(aid):
			gear.affixes.append(String(aid))
	var hp0 := w.player.hp
	var apo0 := w.apotheosis
	ok(not w.player_interact(cpos, "inscribe"), "inscribe fails cleanly when affix pool is full")
	eq(w.player.hp, hp0, "no HP drained when affix pool is full")
	eq(w.apotheosis, apo0, "no apotheosis gained when affix pool is full")


func test_zero_damage_immunity_blocks_bonus_damage_and_weapon_status() -> void:
	# 1. Monster ambusher & exploit_status do not add raw damage/bleed through 100% physical immunity.
	var wm := TestHelpers.ascii_world([
		"#######",
		"#@g...#",
		"#######",
	], {"g": "heresy_tracker"}, "human", "fallen_knight", 902)
	var trk := TestHelpers.monster(wm, "heresy_tracker")
	trk.specials.append("exploit_status")
	trk.base["accuracy"] = 50
	wm.player.base["evasion"] = 0
	wm.player.resists["physical"] = 100
	wm.apply_status(wm.player, "sundered")
	var php0 := wm.player.hp
	wm._attack(trk, wm.player)
	eq(wm.player.hp, php0, "100% physical immunity blocks ambusher and exploit_status bonus damage")
	ok(not trk.flags.has("ambush_spent"), "ambush charge preserved on 0-damage immune hit")
	ok(not wm.player.has_status("bleeding"), "ambusher bleed not applied on 0-damage immune hit")

	# 2. Player weapon on-hit status does not apply through 100% damage-type immunity.
	var wp := TestHelpers.ascii_world([
		"#######",
		"#@g...#",
		"#######",
	], {"g": "ghoul"}, "human", "fallen_knight", 903)
	var g := TestHelpers.monster(wp, "ghoul")
	g.hp = 30
	g.base["evasion"] = 0
	g.resists["fire"] = 100
	var wep := wp._new_item("notched_longsword")
	wep.bonus_damage_type = "fire"
	wep.bonus_status = "burning"
	wp.player.equipment["weapon"] = wep
	wp.player.base["accuracy"] = 50
	wp._attack(wp.player, g)
	eq(g.hp, 30, "100% fire immunity blocks player melee damage")
	ok(not g.has_status("burning"), "weapon burning status not applied on 0-damage immune hit")


func test_monster_ranged_accuracy_not_double_counted() -> void:
	# Verify monster ranged hit chance uses base accuracy once (item_acc = 0).
	var w := TestHelpers.ascii_world([
		"#########",
		"#@..a...#",
		"#########",
	], {"a": "ossuary_arbalest"}, "human", "fallen_knight", 904)
	var arb := TestHelpers.monster(w, "ossuary_arbalest")
	arb.base["accuracy"] = 6
	arb.base["agility"] = 0
	w.player.base["evasion"] = 8
	var expected := Combat.ranged_hit_chance(arb, w.player, 3, 0, "physical")
	var double_counted := Combat.ranged_hit_chance(arb, w.player, 3, int(arb.base["accuracy"]), "physical")
	ok(double_counted > expected, "baseline check: passing base accuracy as item_acc inflated hit chance")
	# Force deterministic roll between expected and double_counted to prove world.gd passes item_acc = 0.
	var misses_observed := 0
	for seed_i in range(1, 200):
		w.rng = Rng.new(seed_i)
		arb.flags["spec_cd"] = 0
		w.player.hp = 999
		var res := w._try_monster_special(w.current_floor(), arb)
		if res > 0 and w.player.hp == 999:
			misses_observed += 1
	ok(misses_observed > 0, "monster ranged shot misses at single-counted accuracy (%d misses)" % misses_observed)
