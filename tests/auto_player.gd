class_name AutoPlayer
extends RefCounted
## A deterministic test bot that plays through World's public API only, the
## same calls the UI makes. Its decisions depend on world state alone, so a
## run can be replayed, saved and resumed. It knows the exit's location (a
## cheat the player does not get), which keeps soak runs short.
##
## Priorities: allocate stat & talent points along primary calling resource; heal
## when below 33% HP; manage Mask risk; engage adjacent/visible foes with
## combat/ranged talents, projectiles, or ranged weapons; unbind/identify;
## equip higher-scoring upgrades; transmute spare relics; pick up loot; interact
## opportunistically with Vaults, Shrines, Circles, Altars, NPCs, and emergent
## M6.7 sites when standing on them; walk toward the nearest visible hostile or exit.
## Note: heuristic parameters are fixed and never tuned against held-out salts.

var world: World
var _exit_map := PackedInt32Array()
var _exit_floor := ""

## M7.1 tunables. The defaults are the original M6.10 behaviour exactly; the
## policies in policy_player.gd change them, and never on the basis of results.
var heal_mul := 3 ## heal when hp * heal_mul < max_hp
var rest_below_pct := 70 ## rest when hp% is below this and nothing is in view
var projectile_all := false ## throw projectiles at ordinary foes, not just elites and bosses
var false_light_vs_unique := true
var approach_unaware := true ## walk toward foes that have not noticed the player
var tactical := false ## opt-in: kite at range, use stealth masks, cast offensive/escape scrolls & proactive wards


func _init(w: World) -> void:
	world = w


## Takes one action. Returns false if no action spent time (the bot is stuck).
func step() -> bool:
	if world.state != World.State.PLAYING:
		return false
	var p := world.player
	var m := world.current_floor()
	while p.stat_points > 0:
		var rk := p.resource_kind()
		var attr := "might" if rk == "stamina" else ("will" if rk == "resonance" else "agility")
		if not world.player_spend_stat(attr):
			break
	while p.talent_points > 0:
		if not _learn_next_talent():
			break
	if p.hp * heal_mul < p.stat("max_hp"):
		var heal := _find_consumable("heal")
		if heal >= 0:
			return world.player_use(heal)
	var pre := _policy_pre()
	if pre >= 0:
		return pre == 1
	if p.has_trait("mask_stances"):
		if p.mask != "bare_face" and p.mask_risk >= World.MASK_RISK_MAX - 2:
			return world.player_switch_mask("bare_face")
	for d in Grid.DIRS_8:
		var a := m.actor_at(p.pos + d)
		if a != null and a != p and m.can_step(p.pos, a.pos):
			if false_light_vs_unique and a.unique and not p.has_status("false_light") and not p.has_status("reckoning"):
				var vial := _find_consumable("status")
				if vial >= 0:
					return world.player_use(vial)
			if p.has_trait("mask_stances") and p.mask != "eris" and p.mask_risk < World.MASK_RISK_MAX - 3 and not p.has_status("isolation"):
				return world.player_switch_mask("eris")
			if tactical and _try_tactical_escape(a):
				return true
			if _try_combat_talent(a):
				return true
			return world.player_move(d)
	if p.has_trait("mask_stances") and p.mask != "bare_face" and world.visible_hostiles().is_empty():
		return world.player_switch_mask("bare_face")
	if m.get_tile(p.pos) == Tiles.STAIRS_DOWN and _may_descend():
		if world.can_rest():
			return world.player_rest(200) > 0
		if world.needs_gate_to_descend():
			return world.player_descend_gate(_gate_method())
		return world.player_stairs()
	if p.hp * 100 < p.stat("max_hp") * rest_below_pct and world.can_rest():
		return world.player_rest(50) > 0
	var unbind_idx := _find_scroll("unbind")
	if unbind_idx >= 0 and _has_cursed_equipped():
		return world.player_use(unbind_idx)
	var id_idx := _find_scroll("identify")
	if id_idx >= 0 and _unidentified_count() >= 2:
		return world.player_use(id_idx)
	var upgrade := _find_upgrade()
	if upgrade >= 0:
		return world.player_use(upgrade)
	var relic := _find_relic()
	if relic >= 0:
		return world.player_transmute_relic(relic)
	if not m.items_at(p.pos).is_empty() and world._can_carry(p, m.items_at(p.pos)[0]):
		return world.player_pickup()
	var feat := m.revealed_feature_at(p.pos)
	if Ecology.is_interactive(feat):
		var fk := String(feat.get("kind", ""))
		if fk == "vault_gate" and (_has_key() or _has_item("ophite_key")):
			if world.player_interact(p.pos, "key"):
				return true
		elif fk == "shrine":
			return world.player_interact(p.pos, "witness")
		elif fk == "ritual_circle" and p.hp * 10 < p.stat("max_hp") * 6:
			return world.player_interact(p.pos, "drain")
		elif fk == "altar" and _has_cursed_equipped() and p.hp > 4:
			return world.player_interact(p.pos, "cleanse")
		elif fk == "npc" and not bool(feat.get("used", false)):
			var nid := String(feat.get("sub", ""))
			if not world.npcs_met.has(nid):
				return world.player_interact(p.pos, "talk")
			return world.player_interact(p.pos, "service")
		elif fk == "sanctuary_hearth" and p.hp * 10 < p.stat("max_hp") * 8:
			return world.player_interact(p.pos, "rest_quiet")
		elif fk == "abandoned_rite":
			return world.player_interact(p.pos, "dismantle")
		elif fk == "echo_cache":
			return world.player_interact(p.pos, "read")
		elif fk == "rune_puzzle":
			return world.player_interact(p.pos, "solve_order")
	var target := _nearest_visible_hostile()
	if target != null and not approach_unaware and not target.awake and Grid.chebyshev(p.pos, target.pos) > 2:
		target = null
	if target != null:
		if tactical and _try_tactical_approach_or_scroll(target):
			return true
		if projectile_all or target.is_elite or target.unique or target.tags.has("boss"):
			var proj := _find_consumable("projectile")
			if proj >= 0 and Grid.chebyshev(p.pos, target.pos) <= int(p.inventory[proj].def(world.db).get("range", 4)):
				if world.player_use_at(proj, target.pos):
					return true
		if _try_ranged_talent(target):
			return true
		var rw := p.equipped("ranged")
		if rw != null:
			var r_max := int(rw.def(world.db).get("range", 5))
			var dist := Grid.chebyshev(p.pos, target.pos)
			if dist >= 2 and dist <= r_max and world.projectile_trace(p.pos, target.pos, r_max)["hit_actor"] == target:
				if tactical and dist == 2 and _should_kite(target):
					if _try_kite_step(target):
						return true
				if world.player_fire(target.pos):
					return true
		if p.has_status("pinned"):
			return world.player_wait()
		if tactical and _should_kite(target) and _try_kite_step(target):
			return true
		var d := Pathing.distance_map(m, target.pos)
		var s := Pathing.step_down(m, d, p.pos, func(q: Vector2i) -> bool: return m.actor_at(q) != null and q != target.pos)
		if s != p.pos:
			return world.player_move(s - p.pos)
	var goal := _policy_goal()
	if goal >= 0:
		return goal == 1
	if _exit_floor != world.floor_id:
		_exit_map = Pathing.distance_map(m, m.exit_pos)
		_exit_floor = world.floor_id
	var s2 := Pathing.step_down(m, _exit_map, p.pos, func(q: Vector2i) -> bool: return m.actor_at(q) != null)
	if s2 != p.pos:
		return world.player_move(s2 - p.pos)
	return world.player_wait()


## Policy hooks. -1 means "not handled"; 0 means an action was attempted and
## spent no time; 1 means an action spent time. The base bot handles nothing.
func _policy_pre() -> int:
	return -1


func _policy_goal() -> int:
	return -1


func _may_descend() -> bool:
	return true


## Plays until the run ends or `max_actions` actions have been taken.
func play(max_actions: int) -> void:
	for _i in max_actions:
		if not step():
			if world.state != World.State.PLAYING or not world.player_wait():
				return


func _find_consumable(effect: String) -> int:
	for i in world.player.inventory.size():
		var d := world.player.inventory[i].def(world.db)
		if String(d["kind"]) == "consumable" and String(d.get("effect", "")) == effect:
			return i
	return -1


func _find_scroll(spell_name: String) -> int:
	for i in world.player.inventory.size():
		var d := world.player.inventory[i].def(world.db)
		if String(d["kind"]) == "consumable" and String(d.get("effect", "")) == "scroll" and String(d.get("spell", "")) == spell_name:
			return i
	return -1


func _has_cursed_equipped() -> bool:
	for slot in Actor.SLOTS:
		var it := world.player.equipped(slot)
		if it != null and it.buc == "cursed":
			return true
	return false


func _has_item(tid: String) -> bool:
	for it in world.player.inventory:
		if it.template_id == tid:
			return true
	return false


func _has_key() -> bool:
	for it in world.player.inventory:
		if String(it.def(world.db).get("kind", "")) == "key":
			return true
	return false


func _unidentified_count() -> int:
	var n := 0
	for it in world.player.inventory:
		if not world.is_item_identified(it):
			n += 1
	return n


func _find_relic() -> int:
	for i in world.player.inventory.size():
		var d := world.player.inventory[i].def(world.db)
		if String(d["kind"]) == "relic":
			return i
	return -1


func _score(it: Item) -> int:
	var d := it.def(world.db)
	if it.identified and it.buc == "cursed":
		return -999
	var base := -1
	match String(d["kind"]):
		"weapon":
			base = Dice.max_value(String(d["damage"])) + Dice.min_value(String(d["damage"])) + int(d.get("accuracy", 0))
		"ranged":
			base = Dice.max_value(String(d["damage"])) + Dice.min_value(String(d["damage"])) + int(d.get("range", 4)) + int(d.get("accuracy", 0))
		"armor":
			base = int(d.get("defense", 0)) * 3 + int(d.get("evasion", 0))
		"amulet":
			base = 2
	if base < 0:
		return -1
	var bonus := it.total_mod(world.db, "damage") * 2 + it.total_mod(world.db, "defense") * 2 + it.total_mod(world.db, "might") + it.total_mod(world.db, "will") + it.total_mod(world.db, "agility") + it.total_mod(world.db, "accuracy") + it.total_mod(world.db, "evasion")
	if it.rarity == "artifact":
		bonus += 8
	elif it.rarity == "rare":
		bonus += 4
	elif it.rarity == "uncommon":
		bonus += 2
	if it.buc == "blessed":
		bonus += 2
	return base + bonus


func _find_upgrade() -> int:
	for i in world.player.inventory.size():
		var it := world.player.inventory[i]
		if it.identified and it.buc == "cursed":
			continue
		var slot := world._slot_for(it)
		if slot == "":
			continue
		var cur := world.player.equipped(slot)
		if cur != null and cur.buc == "cursed":
			continue
		if cur == null or _score(it) > _score(cur):
			return i
	return -1


func _nearest_visible_hostile() -> Actor:
	var best: Actor = null
	var best_d := 1 << 30
	for a in world.visible_hostiles():
		var d := Grid.chebyshev(a.pos, world.player.pos)
		if d < best_d:
			best = a
			best_d = d
	return best


func _learn_next_talent() -> bool:
	var p := world.player
	if tactical:
		# Climb one tree vertically (T1 -> T2 -> T3) so tactical soaks exercise late-game actives.
		var focus_tree := ""
		for owned in p.talents:
			var otd := world.db.get_def("talents", String(owned))
			if String(otd["class_id"]) == p.class_id:
				focus_tree = String(otd["tree"])
				break
		var best_t_id := ""
		var best_score := -1
		for tid in world.db.ids("talents"):
			var td := world.db.get_def("talents", tid)
			if String(td["class_id"]) != p.class_id or world.can_learn_talent(tid) != "":
				continue
			var score := (1000 if (focus_tree != "" and String(td["tree"]) == focus_tree) else 0) + int(td["tier"]) * 100 + (50 if String(td["kind"]) == "active" else 0)
			if score > best_score:
				best_score = score
				best_t_id = tid
		if best_t_id != "":
			return world.player_learn_talent(best_t_id)
		return false
	var best_id := ""
	var best_tier := 99
	for tid in world.db.ids("talents"):
		var td := world.db.get_def("talents", tid)
		if String(td["class_id"]) == p.class_id and world.can_learn_talent(tid) == "":
			var t := int(td["tier"])
			if t < best_tier:
				best_tier = t
				best_id = tid
	if best_id != "":
		return world.player_learn_talent(best_id)
	return false


func _can_use_talent(tid: String) -> bool:
	var p := world.player
	if p.talent_rank(tid) <= 0 or p.cooldown(tid) > 0:
		return false
	return p.resource >= int(world.db.get_def("talents", tid).get("cost", 0))


func _try_combat_talent(foe: Actor) -> bool:
	var p := world.player
	if (p.has_status("isolation") or p.has_status("perception_fog") or p.has_status("bleeding")) and _can_use_talent("break_the_chain"):
		return world.player_use_talent("break_the_chain")
	if p.has_status("reckoning") and p.hp * 2 < p.stat("max_hp") and _can_use_talent("transmute_pain"):
		return world.player_use_talent("transmute_pain")
	if p.hp * 2 < p.stat("max_hp"):
		if _can_use_talent("fade_to_ash") and not p.has_status("veiled"):
			return world.player_use_talent("fade_to_ash")
		if _can_use_talent("crippling_shot") and target_has_status(foe, "chilled"):
			return world.player_use_talent("crippling_shot", foe.pos)
	for def_tid in ["unyielding_march", "shield_brace", "unbroken_wall", "iron_posture", "threshold_hold", "volatile_salve", "cleanse_vapor", "quiet_absolution", "sanctify_ground"]:
		if _can_use_talent(def_tid):
			return world.player_use_talent(def_tid)
	for off_tid in ["coup_de_grace", "flurry", "arterial_cut", "sunder_strike", "iron_cleave", "gaze_of_lilith", "siphon_surge", "unmake_record", "defiant_decree",
		"bulwark_slam", "warden_bash", "counter_sweep", "summon_ward_sigil", "ophite_ward", "place_snare", "unmaking_chorus", "margin_collapse"]:
		if _can_use_talent(off_tid):
			return world.player_use_talent(off_tid)
	return false

# Helper: check if a target is under the given status (statuses are
# Array[Dictionary], so the typed `has` never matches a bare String).
func target_has_status(foe: Actor, status: String) -> bool:
	return foe.has_status(status)

func _try_ranged_talent(foe: Actor) -> bool:
	var dist := Grid.chebyshev(world.player.pos, foe.pos)
	for tid in ["crippling_shot", "vanguard_charge", "siege_breaker", "unmake_record", "erasure_seal", "gaze_of_lilith", "siphon_surge", "void_tether", "caustic_bolt", "shadow_step", "defiant_decree",
			"execution_bolt", "twin_quarrel", "piercing_bolt", "barbed_quarrel", "beacon_shot", "snare_shot", "pinning_volley",
			"hex_sigil", "serpent_hex", "radiant_rebuke", "solar_distillate", "null_litany", "alchemical_bomb", "frost_tincture", "thermal_catalysis", "chain_shackle", "warden_challenge"]:
		if _can_use_talent(tid) and dist <= int(world.db.get_def("talents", tid).get("range", 0)):
			return world.player_use_talent(tid, foe.pos)
	return false


func _try_tactical_escape(adj_foe: Actor) -> bool:
	var p := world.player
	var vis_count := world.visible_hostiles().size()
	var low_hp := p.hp * 10 < p.stat("max_hp") * 4
	var mid_hp := p.hp * 10 < p.stat("max_hp") * 6
	var outnumbered := vis_count >= 2
	var chained := p.has_status("isolation") or p.has_status("perception_fog") or p.has_status("bleeding") or p.has_status("entangled")
	# Chain-breakers & anti-status talents/scrolls first.
	if chained:
		for ct in ["unwork_chains", "chain_reversal", "break_the_chain"]:
			if _can_use_talent(ct) and world.player_use_talent(ct):
				return true
		var cb_idx := _find_scroll("chain_break")
		if cb_idx >= 0 and world.player_use(cb_idx):
			return true
	# Class-specific escapes, disengages, and defensive saves.
	if p.class_id == "assassin":
		if (low_hp or (mid_hp and outnumbered)) and _can_use_talent("backstep") and world.player_use_talent("backstep"):
			return true
		if (low_hp or (mid_hp and not p.has_status("veiled"))) and _can_use_talent("fade_to_ash") and world.player_use_talent("fade_to_ash"):
			return true
	elif p.class_id == "tithe_marksman":
		if _can_use_talent("vault_step") and world.player_use_talent("vault_step"):
			return true
	elif p.class_id == "rite_weaver":
		if (low_hp or mid_hp or outnumbered) and _can_use_talent("rite_blink"):
			var bpos := _find_blink_tile(adj_foe, 4)
			if bpos.x >= 0 and world.player_use_talent("rite_blink", bpos):
				return true
	elif p.class_id == "ophite_binder":
		if (low_hp or mid_hp or outnumbered) and _can_use_talent("slip_the_margin"):
			var bpos := _find_blink_tile(adj_foe, 4)
			if bpos.x >= 0 and world.player_use_talent("slip_the_margin", bpos):
				return true
	elif p.class_id == "occultist":
		if p.mask_risk >= World.MASK_RISK_MAX - 4 and _can_use_talent("sovereign_vent") and world.player_use_talent("sovereign_vent", adj_foe.pos):
			return true
		if (low_hp or (mid_hp and outnumbered)) and _can_use_talent("veil_step"):
			var bpos := _find_blink_tile(adj_foe, 4)
			if bpos.x >= 0 and world.player_use_talent("veil_step", bpos):
				return true
	elif p.class_id == "false_light_alchemist":
		if low_hp and _can_use_talent("philosophers_loan") and world.player_use_talent("philosophers_loan"):
			return true
	elif p.class_id == "preliator_warden":
		if (mid_hp or adj_foe.unique or adj_foe.is_elite) and not p.has_status("braced"):
			for wt in ["iron_posture", "threshold_hold", "unbroken_wall"]:
				if _can_use_talent(wt) and world.player_use_talent(wt):
					return true
	elif p.class_id == "fallen_knight":
		if (mid_hp or adj_foe.unique or adj_foe.is_elite) and not p.has_status("braced"):
			for kt in ["shield_brace", "unyielding_march"]:
				if _can_use_talent(kt) and world.player_use_talent(kt):
					return true
	# Healing & defensive buff scrolls when threatened.
	if low_hp:
		for hsp in ["reclaim_vigor", "oath_salve", "iron_skin", "sanctuary_ward", "quiet_shroud"]:
			var h_idx := _find_scroll(hsp)
			if h_idx >= 0 and world.player_use(h_idx):
				return true
	if not low_hp and not (outnumbered and _is_ranged_class()):
		return false
	if low_hp and (adj_foe.unique or outnumbered):
		var phase_idx := _find_scroll("phase_step")
		if phase_idx >= 0 and world.player_use(phase_idx):
			return true
	if _is_ranged_class() and not p.has_status("pinned"):
		return _try_kite_step(adj_foe)
	return false


func _find_blink_tile(away_from: Actor, max_range: int) -> Vector2i:
	var p := world.player
	var m := world.current_floor()
	var best := Vector2i(-1, -1)
	var best_d := Grid.chebyshev(p.pos, away_from.pos)
	for dy in range(-max_range, max_range + 1):
		for dx in range(-max_range, max_range + 1):
			var q := p.pos + Vector2i(dx, dy)
			if not m.in_bounds(q) or not m.is_walkable(q) or not m.is_visible(q) or m.actor_at(q) != null:
				continue
			if Grid.chebyshev(p.pos, q) > max_range:
				continue
			var d := Grid.chebyshev(q, away_from.pos)
			if d > best_d:
				best_d = d
				best = q
	return best


func _try_tactical_approach_or_scroll(target: Actor) -> bool:
	var p := world.player
	var dist := Grid.chebyshev(p.pos, target.pos)
	var tough := target.is_elite or target.unique or target.tags.has("boss")
	# Stealth: wear Nyx while approaching unaware foes to reduce notice chance.
	if p.has_trait("mask_stances") and not target.awake and dist >= 2 and dist <= 6 and p.mask != "nyx" and p.mask_risk < World.MASK_RISK_MAX - 4 and not p.has_status("isolation"):
		return world.player_switch_mask("nyx")
	# Warden braces proactively when approaching ranged foes or elites/bosses.
	if p.class_id == "preliator_warden" and not p.has_status("braced") and dist >= 2 and dist <= 5:
		if tough or String(world.db.get_def("monsters", target.template_id).get("ranged_damage", "")) != "":
			if _can_use_talent("iron_posture") and world.player_use_talent("iron_posture"):
				return true
	# Knight braces slightly earlier against bosses/elites.
	if p.class_id == "fallen_knight" and tough and not p.has_status("braced") and dist >= 2 and dist <= 3:
		if _can_use_talent("shield_brace") and world.player_use_talent("shield_brace"):
			return true
	# Assassin: drop pursuit / gain Veiled before closing on dangerous awake foes, or ambush unaware foes with throwing knife/shortbow at <=4.
	if p.class_id == "assassin":
		if target.awake and dist >= 2 and dist <= 3 and not p.has_status("veiled") and (tough or p.hp * 10 < p.stat("max_hp") * 7):
			if _can_use_talent("fade_to_ash") and world.player_use_talent("fade_to_ash"):
				return true
		if not target.awake and dist >= 2 and dist <= 4:
			var tk := _find_consumable("projectile")
			if tk >= 0 and dist <= int(p.inventory[tk].def(world.db).get("range", 4)):
				if world.player_use_at(tk, target.pos):
					return true
	# Proactive wards & snares when a foe is closing in.
	if dist >= 2 and dist <= 3:
		for ward_tid in ["summon_ward_sigil", "ophite_ward", "place_snare"]:
			if _can_use_talent(ward_tid) and world.player_use_talent(ward_tid):
				return true
	# Offensive & control scrolls (using verified spell names from content/core/items.json).
	if tough and dist <= 6:
		for sp in ["abyssal_lance", "audit_banish", "false_dawn", "rime_nova", "cinder_storm", "void_snare"]:
			var s_idx := _find_scroll(sp)
			if s_idx < 0:
				continue
			var s_rng := int(p.inventory[s_idx].def(world.db).get("range", 3))
			if dist <= s_rng and world.player_use_at(s_idx, target.pos):
				return true
		for bsp in ["haste_litany", "iron_skin", "cinder_ward", "consecrate_tile"]:
			var b_idx := _find_scroll(bsp)
			if b_idx >= 0 and world.player_use(b_idx):
				return true
	return false


func _is_ranged_class() -> bool:
	return world.player.class_id in ["tithe_marksman", "rite_weaver", "ophite_binder", "false_light_alchemist"]


func _should_kite(target: Actor) -> bool:
	var p := world.player
	if p.has_status("pinned") or p.equipped("ranged") == null:
		return false
	var dist := Grid.chebyshev(p.pos, target.pos)
	if p.class_id == "assassin":
		return p.hp * 10 < p.stat("max_hp") * 5 and dist <= 2
	if not _is_ranged_class():
		return false
	# Only kite when hurt or the foe is slowed/pinned (kiting a speed-100 foe at full HP wastes turns).
	if dist <= 2 and (p.hp * 10 < p.stat("max_hp") * 7 or target.has_status("chilled") or target.has_status("pinned")):
		return true
	return false


func _try_kite_step(target: Actor) -> bool:
	var p := world.player
	var m := world.current_floor()
	var cur_d := Grid.chebyshev(p.pos, target.pos)
	var best_dir := Vector2i.ZERO
	var best_score := -999
	for d in Grid.DIRS_8:
		var np := p.pos + d
		if not m.can_step(p.pos, np) or m.actor_at(np) != null:
			continue
		var nd := Grid.chebyshev(np, target.pos)
		if nd <= cur_d:
			continue
		var score := nd * 10
		if m.is_visible(target.pos):
			score += 5
		if score > best_score:
			best_score = score
			best_dir = d
	if best_dir != Vector2i.ZERO:
		return world.player_move(best_dir)
	return false


## Sphere Gate method. With no contract this is the M6.10 rule; an active
## contract changes it only to keep that contract's oath (The Taken Name forbids
## By Name and Given Back, so cross with the Serpent's Key).
func _gate_method() -> String:
	if world.contract == "the_taken_name":
		return "serpents_key"
	return "given_back" if world.apotheosis >= World.APOTHEOSIS_THRESHOLD - 2 else "by_name"
