class_name World
extends RefCounted
## The whole simulation state of one run, and the only API the UI calls.
## No Nodes, no rendering, no input: tests and headless tools drive it the
## same way the game screen does.
##
## Turn model: every actor has `next_time`. The scheduler always runs the
## living actor with the lowest (next_time, id); acting adds the action's
## cost scaled by speed (100 = one normal turn at speed 100). The player has
## id 1, so the player wins ties. Player actions return true if they spent
## time; the world then runs monsters until it is the player's turn again.

const SAVE_VERSION := 15
const SUBJUGATION_LIMIT := 6
## Eight Chains grammar: monster tag -> status laid on the player and chance per hit.
## (chain_fog is delivered by the litany in _monster_turn.)
const CHAIN_TAGS := {
	"chain_isolation": {"status": "isolation", "pct": 35},
	"chain_debility": {"status": "debility", "pct": 30},
	"chain_threat": {"status": "dread", "pct": 30},
	"chain_indulgence": {"status": "false_light", "pct": 20},
	"chain_omnipotence": {"status": "exposure", "pct": 25},
	"chain_degradation": {"status": "degradation", "pct": 30},
	"chain_trivial": {"status": "demanded", "pct": 30},
}
const PLAYER_ID := 1
const COST_MOVE := 100
const COST_ATTACK := 100
const COST_WAIT := 100
const COST_ITEM := 100
const COST_STAIRS := 100
const NOTICE_PCT := 60
## T2.1 monster goal diversity. Index order is also the tie-break: a strict
## `>` comparison keeps the lowest index, so `attack` wins every tie.
const GOAL_ATTACK := 0
const GOAL_FLEE := 1
const GOAL_FLANK := 2
const GOAL_PROTECT := 3
const GOAL_KITE := 4
const AI_WEIGHT_ATTACK := 100.0
const AI_WEIGHT_FLEE := 90.0
const AI_WEIGHT_PROTECT := 70.0
const AI_WEIGHT_KITE := 55.0
const AI_WEIGHT_FLANK := 40.0
## Below this health fraction a monster may break contact (scaled by how
## close to death it is), and the search radius / hazard price of that detour.
const AI_FLEE_HP_PCT := 0.30
const AI_FLEE_RADIUS := 8
const AI_HAZARD_PENALTY := 4
const MASK_RISK_MAX := 12
const APOTHEOSIS_THRESHOLD := 8
const GATE_METHODS: Array[String] = ["stormed", "serpents_key", "given_back", "by_name"]
const LOG_LIMIT := 300
const EVENT_LIMIT := 64
## The player recovers 1 health every this many turns (scaled by the
## species' heal_mult: a revenant mends at half speed).
const REGEN_TURNS := 10

enum State { PLAYING, DEAD, WON }

var db: ContentDB
var run_seed: int = 0
var depth: int = 1
var floor_id: String = ""
var floors: Dictionary = {} # floor_id -> FloorMap
var atlas: Dictionary = {} # floor_id -> Array[{"target", "label", "kind"}]
var visited_floors: Array[String] = []
var max_sphere_reached: int = 1
var player: Actor
var rng: Rng
var time: int = 0
var turns: int = 0 # player actions taken
var state: State = State.PLAYING
var death_cause: String = ""
var apotheosis: int = 0
var way_serpent: int = 0
var way_return: int = 0
## Subjugation clock: every chain that lands advances it; at the limit you are Entangled.
var subjugation: int = 0
var contract: String = ""
var contract_progress: int = 0
## contract id -> "fulfilled" | "broken"
var contract_log: Dictionary = {}
## M7.8 run profile id (content/core/difficulty.json). Saved with the run.
var difficulty: String = "exile"
var next_entity_id: int = 2
var id_known: Dictionary = {}
var id_aliases: Dictionary = {}
var spawned_uniques: Array[String] = []
var npc_standing: Dictionary = {} # npc_id -> int (-2..+3)
var faction_flags: Dictionary = {} # faction_id -> active pole id
var npcs_met: Array[String] = []
var threads_state: Dictionary = {"pool": [], "active": {}, "completed": [], "refused": [], "failed": [], "pending": []}
var cosmology_state: Dictionary = {}
var messages: Array[Dictionary] = []
## M7.1 optional local observer. Null in normal play; never saved or read by the sim.
var telemetry: Telemetry = null
## Bumped whenever messages change, so the UI can redraw lazily.
var log_serial: int = 0
## M8.6 read-only cosmetic presentation event ring buffer (never saved, never touches RNG).
var events: Array[Dictionary] = []
var event_serial: int = 0
## T1.5 / T2.5 voluntary conduct ledger. Pure observer: it only records what
## the run already did, grants no power, and never touches RNG. A flag starts
## true and is cleared the first time the conduct is broken; legacy (v13 and
## older) saves load as false, because their runs were never tracked.
var conduct_no_damage := false
var conduct_no_healing := false
var conduct_melee_only := false
## Transient (never saved): player health at the start of the current action,
## compared in `_finish_player_action` to catch deliberate healing while
## letting the natural regen tick pass.
var _hp_before_action := 0
var _maxhp_before_action := 0
## T2.2 Run-level affix memory (affix_id -> true). Rebuilt from identified items
## on load so save compatibility stays untouched and deterministic.
var affix_memory: Dictionary = {}
## T3.2 Conduct-driven patron covenants & opt-in curse-lock bargains (v15).
var covenants_state: Dictionary = {"active": [], "broken": []}
## T3.3 Coarse-tick autonomous rival delvers leaving traces (v15).
var rivals_state: Dictionary = {}
## T4.3 Once-per-run oath-burning desperation escape & Auditor-Hunter (v15).
var oath_burn_used: bool = false
var auditor_active: bool = false
var auditor_slain: bool = false

## Transient (never saved): optional T3.1 Replay recorder attached by UI or tests.
var replay_recorder: Replay = null
var _rec_cmd: Dictionary = {}
var _rec_lock := false

var _player_dist := PackedInt32Array()
var _player_dist_pos := Vector2i(-99999, -99999)
## Transient (never saved): set when the player's attack misses, so the
## once-only "miss" hint can explain hit chance. See Hints.
var player_missed_once := false


# ---------------------------------------------------------------- creation

static func new_run(content: ContentDB, seed_value: int, species_id: String, class_id: String, hero_name: String, profile_id: String = "exile") -> World:
	var w := World.new()
	w.db = content
	w.run_seed = seed_value
	w.difficulty = Difficulty.normalise(content, profile_id)
	w.rng = Rng.new(Rng.derive(seed_value, "play"))
	w.player = w._make_player(species_id, class_id, hero_name)
	Difficulty.adjust_starting_pack(w, w.player)
	w._init_discovery()
	w._build_atlas()
	w.threads_state = Threads.init_state(content, w.atlas, seed_value)
	w.cosmology_state = Cosmology.init_state(content, seed_value)
	w.conduct_no_damage = true
	w.conduct_no_healing = true
	w.conduct_melee_only = true
	w.affix_memory = {}
	w.covenants_state = Covenants.empty_state()
	w.rivals_state = Rivals.init_state(w.atlas, seed_value)
	w.oath_burn_used = false
	w.auditor_active = false
	w.auditor_slain = false
	w._hp_before_action = w.player.hp
	w._maxhp_before_action = w.player.stat("max_hp")
	w._enter_floor(1, true)
	var fd := w.current_floor_def()
	w.log_msg("You descend beneath Terra Tenebrae. %s." % fd.get("name", "The dark"), "lore")
	w.log_msg(String(fd.get("description", "")), "lore")
	w._begin_player_turn()
	return w


func _build_atlas() -> void:
	atlas.clear()
	var arng := Rng.new(Rng.derive(run_seed, "atlas"))
	var active_ids: Dictionary = {}
	for d in range(1, db.max_depth() + 1):
		var sid := db.spine_floor_id(d)
		active_ids[sid] = true
		atlas[sid] = []
		var branches := db.branch_floors_for_depth(d)
		var pool := branches.duplicate()
		var chosen: Array[Dictionary] = []
		var count := mini(2, pool.size())
		for _i in count:
			var idx := arng.range_i(0, pool.size() - 1)
			chosen.append(pool[idx])
			pool.remove_at(idx)
		for bf in chosen:
			var bid := String(bf["id"])
			active_ids[bid] = true
			atlas[bid] = []
			(atlas[sid] as Array).append({"target": bid, "label": String(bf["name"]), "kind": "branch_in"})
	var active_keys := active_ids.keys()
	active_keys.sort()
	for fid in active_keys:
		var fdef := db.floor_def(String(fid))
		if fdef.has("alt_down"):
			var tgt := String(fdef["alt_down"])
			if active_ids.has(tgt):
				var tdef := db.floor_def(tgt)
				(atlas[fid] as Array).append({"target": tgt, "label": String(tdef["name"]), "kind": "alt_down"})
				(atlas[tgt] as Array).append({"target": String(fid), "label": String(fdef["name"]), "kind": "branch_out"})


func _make_player(species_id: String, class_id: String, hero_name: String) -> Actor:
	var sp := db.get_def("species", species_id)
	var cl := db.get_def("classes", class_id)
	var a := Actor.new()
	a.db = db
	a.id = PLAYER_ID
	a.is_player = true
	a.template_id = "player"
	a.name = hero_name if hero_name.strip_edges() != "" else "the Nameless"
	a.glyph = "@"
	a.color = "#e0008f"
	a.species_id = species_id
	a.class_id = class_id
	var attrs := {}
	for k in ContentSchema.ATTRIBUTES:
		attrs[k] = int(sp.get("attributes", {}).get(k, 0)) + int(cl.get("attributes", {}).get(k, 0))
	a.base = {
		"max_hp": int(sp["hp"]) + int(cl["hp"]),
		"might": attrs["might"], "agility": attrs["agility"], "will": attrs["will"],
		"accuracy": int(cl.get("accuracy", 0)), "evasion": int(cl.get("evasion", 0)),
		"defense": 0, "damage": "1d2", "speed": 100, "sight": 8, "crit": 0, "perception": 10,
	}
	for k in sp.get("mods", {}):
		a.base[k] = int(a.base.get(k, 0)) + int(sp["mods"][k])
	for t in sp.get("traits", []):
		a.traits.append(String(t))
	for t in cl.get("traits", []):
		a.traits.append(String(t))
	for dt in sp.get("resists", {}):
		a.resists[String(dt)] = int(sp["resists"][dt])
	a.hp = a.stat("max_hp")
	for tid in cl.get("starting_equipment", []):
		var it := _new_item(String(tid))
		a.equipment[_slot_for(it)] = it
	for tid in cl.get("starting_items", []):
		_add_to_inventory(a, _new_item(String(tid)))
	a.hp = a.stat("max_hp")
	a.stat_points = 2 if a.has_trait("adaptable") else 1
	a.talent_points = 1
	a.resource = a.max_resource()
	a.awake = true
	return a


func _init_discovery() -> void:
	var potions := Affixes.POTION_ALIASES.duplicate()
	var scrolls := Affixes.SCROLL_ALIASES.duplicate()
	_shuffle_strings(potions)
	_shuffle_strings(scrolls)
	var pi := 0
	var si := 0
	for tid in db.ids("items"):
		var d := db.get_def("items", tid)
		if String(d.get("kind", "")) != "consumable":
			continue
		if String(d.get("effect", "")) == "scroll":
			id_aliases[tid] = scrolls[si % scrolls.size()]
			si += 1
		else:
			id_aliases[tid] = potions[pi % potions.size()]
			pi += 1
	for it in player.inventory:
		id_known[it.template_id] = true


func _shuffle_strings(arr: Array[String]) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.range_i(0, i)
		var tmp := arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


func item_name(it: Item) -> String:
	return it.display_name(db, id_known, id_aliases)


func is_item_identified(it: Item) -> bool:
	return it.is_identified_in(db, id_known)


func record_affix_memory(it: Item) -> void:
	if it == null:
		return
	for aid in it.affixes:
		affix_memory[String(aid)] = true


func knows_affix(aid: String) -> bool:
	return bool(affix_memory.get(aid, false))


func _rebuild_affix_memory() -> void:
	affix_memory.clear()
	if player != null:
		for slot in Actor.SLOTS:
			var eq_it := player.equipped(slot)
			if eq_it != null and is_item_identified(eq_it):
				record_affix_memory(eq_it)
		for inv_it in player.inventory:
			if is_item_identified(inv_it):
				record_affix_memory(inv_it)
	for fid in floors:
		var fm: FloorMap = floors[fid]
		if fm == null:
			continue
		for fit in fm.items:
			if is_item_identified(fit):
				record_affix_memory(fit)


func identify_item(it: Item) -> bool:
	var changed := false
	if String(it.def(db).get("kind", "")) == "consumable":
		if not bool(id_known.get(it.template_id, false)):
			id_known[it.template_id] = true
			changed = true
	elif not it.identified:
		it.identified = true
		record_affix_memory(it)
		changed = true
	if changed and turns > 0:
		_emit_event("identify", {"item_id": it.template_id, "pos": player.pos})
	return changed
func identify_pack() -> int:
	var count := 0
	for slot in Actor.SLOTS:
		var eq_it := player.equipped(slot)
		if eq_it != null and identify_item(eq_it):
			count += 1
	for it in player.inventory:
		if identify_item(it):
			count += 1
	return count


func _is_notable_item(it: Item) -> bool:
	if it == null:
		return false
	return it.rarity in ["rare", "artifact"] or String(it.def(db).get("kind", "")) == "relic"


func _record_equipped_bio(line: String) -> void:
	if player == null:
		return
	for slot in Actor.SLOTS:
		var eq := player.equipped(slot)
		if _is_notable_item(eq):
			eq.record_bio(line)


func unbind_curses(only_equipped: bool = false) -> int:
	var uncursed := 0
	for slot in Actor.SLOTS:
		var it := player.equipped(slot)
		if it != null and it.buc == "cursed":
			it.buc = "uncursed"
			it.identified = true
			if _is_notable_item(it):
				it.record_bio("Unbound in Sphere %d" % depth)
			uncursed += 1
	if not only_equipped:
		for it in player.inventory:
			if it.buc == "cursed":
				it.buc = "uncursed"
				it.identified = true
				if _is_notable_item(it):
					it.record_bio("Unbound in Sphere %d" % depth)
				uncursed += 1
	if uncursed == 0 and not only_equipped:
		for slot in Actor.SLOTS:
			var it := player.equipped(slot)
			if it != null and it.buc == "uncursed":
				it.buc = "blessed"
				it.identified = true
				log_msg("Your %s shines with quiet blessing." % item_name(it), "good")
				return 1
	return uncursed


func _maybe_artifact_drop() -> Item:
	var pool: Array[String] = []
	for tid in db.ids("items"):
		if String(db.get_def("items", tid).get("rarity", "common")) == "artifact" and not spawned_uniques.has(tid):
			pool.append(tid)
	if pool.is_empty():
		return null
	var chosen := String(rng.pick(pool))
	spawned_uniques.append(chosen)
	var it := _new_item(chosen)
	Affixes.roll_equipment(it, db, depth, rng, true)
	return it


func _new_item(template_id: String) -> Item:
	var it := Item.new()
	it.id = next_entity_id
	next_entity_id += 1
	it.template_id = template_id
	return it


func _new_monster(template_id: String, p: Vector2i) -> Actor:
	var d := db.get_def("monsters", template_id)
	var a := Actor.new()
	a.db = db
	a.id = next_entity_id
	next_entity_id += 1
	a.template_id = template_id
	a.name = String(d["name"])
	a.glyph = String(d["glyph"])
	a.color = String(d["color"])
	a.pos = p
	a.base = {
		"max_hp": int(d["hp"]), "might": 0, "agility": 0, "will": 0,
		"accuracy": int(d["accuracy"]), "evasion": int(d["evasion"]), "defense": int(d["defense"]),
		"damage": String(d["damage"]), "damage_type": String(d.get("damage_type", "physical")),
		"speed": int(d["speed"]), "sight": 8, "crit": 0, "perception": int(d["perception"]),
	}
	if d.has("ranged_damage"):
		a.base["ranged_damage"] = String(d["ranged_damage"])
	if d.has("ranged_range"):
		a.base["ranged_range"] = int(d["ranged_range"])
	a.hp = int(d["hp"])
	a.xp_value = int(d["xp"])
	a.unique = bool(d.get("unique", false))
	for dt in d.get("resists", {}):
		a.resists[String(dt)] = int(d["resists"][dt])
	for sp in d.get("specials", []):
		a.specials.append(String(sp))
	for t in d.get("tags", []):
		a.tags.append(String(t))
	return a


func _slot_for(it: Item) -> String:
	match String(it.def(db)["kind"]):
		"weapon":
			return "weapon"
		"ranged":
			return "ranged"
		"armor":
			return "armor"
		"amulet":
			return "amulet"
	return ""


# ---------------------------------------------------------------- floors

func current_floor() -> FloorMap:
	return floors[floor_id]


func current_floor_def() -> Dictionary:
	return db.floor_def(floor_id)


func portal_at(p: Vector2i) -> Dictionary:
	return current_floor().portal_at(p)


func _floor_seed(d: int) -> int:
	return Rng.derive(run_seed, "floor:%d" % d)


func _floor_seed_for(fid: String) -> int:
	var fd := db.floor_def(fid)
	if String(fd.get("region_kind", "spine")) == "spine":
		return _floor_seed(int(fd["depth"]))
	return Rng.derive(run_seed, "floor:" + fid)


func _apply_elite(mon: Actor, kind: String) -> void:
	mon.is_elite = true
	if not mon.tags.has("elite"):
		mon.tags.append("elite")
	var bonus_hp := maxi(3, mon.hp / 3)
	mon.base["max_hp"] = int(mon.base["max_hp"]) + bonus_hp
	mon.hp = int(mon.base["max_hp"])
	mon.xp_value = int(roundf(float(mon.xp_value) * 1.6))
	match kind:
		"cinder":
			mon.name = "Ashen " + mon.name
			mon.color = "#ff7a33"
			mon.base["accuracy"] = int(mon.base["accuracy"]) + 1
			mon.base["damage_type"] = "fire"
			mon.resists["fire"] = maxi(50, int(mon.resists.get("fire", 0)))
			if not mon.specials.has("cinder_bolt"):
				mon.specials.append("cinder_bolt")
			if not mon.specials.has("lay_hazard"):
				mon.specials.append("lay_hazard")
		"rime":
			mon.name = "Rime-bound " + mon.name
			mon.color = "#6ec6ff"
			mon.base["defense"] = int(mon.base["defense"]) + 1
			mon.base["damage_type"] = "cold"
			mon.resists["cold"] = maxi(50, int(mon.resists.get("cold", 0)))
			if not mon.specials.has("grave_chill"):
				mon.specials.append("grave_chill")
			if not mon.specials.has("exploit_status"):
				mon.specials.append("exploit_status")
		"void":
			mon.name = "Apostate " + mon.name
			mon.color = "#c77dff"
			mon.base["evasion"] = int(mon.base["evasion"]) + 1
			mon.base["damage_type"] = "void"
			mon.resists["void"] = maxi(50, int(mon.resists.get("void", 0)))
			if not mon.specials.has("void_bolt"):
				mon.specials.append("void_bolt")
			if not mon.tags.has("chain_fog"):
				mon.tags.append("chain_fog")
		"iron":
			mon.name = "Ironbound " + mon.name
			mon.color = "#e09f5a"
			mon.base["defense"] = int(mon.base["defense"]) + 1
			mon.base["accuracy"] = int(mon.base["accuracy"]) + 1
			mon.resists["physical"] = maxi(20, int(mon.resists.get("physical", 0)))
			if not mon.specials.has("iron_shackle"):
				mon.specials.append("iron_shackle")
			if not mon.specials.has("telegraph_slam"):
				mon.specials.append("telegraph_slam")
		"radiant":
			mon.name = "Gilded " + mon.name
			mon.color = "#f2c35c"
			mon.base["accuracy"] = int(mon.base["accuracy"]) + 1
			mon.base["damage_type"] = "radiant"
			mon.resists["radiant"] = maxi(50, int(mon.resists.get("radiant", 0)))
			if not mon.specials.has("solar_bolt"):
				mon.specials.append("solar_bolt")
			if not mon.specials.has("judgment_nova"):
				mon.specials.append("judgment_nova")
			if not mon.tags.has("chain_omnipotence"):
				mon.tags.append("chain_omnipotence")
		"swift":
			mon.name = "Fleet " + mon.name
			mon.color = "#78bea7"
			mon.base["speed"] = int(mon.base["speed"]) + 25
			mon.base["evasion"] = int(mon.base["evasion"]) + 2
			if not mon.specials.has("warren_pounce"):
				mon.specials.append("warren_pounce")
			if not mon.specials.has("exploit_status"):
				mon.specials.append("exploit_status")
		"vampiric":
			mon.name = "Crimson " + mon.name
			mon.color = "#ff4d6d"
			mon.base["bonus_damage"] = int(mon.base.get("bonus_damage", 0)) + 1
			if not mon.specials.has("leech_bite"):
				mon.specials.append("leech_bite")
			if not mon.specials.has("warren_pounce"):
				mon.specials.append("warren_pounce")
		"warded":
			mon.name = "Sealed " + mon.name
			mon.color = "#aab6c8"
			mon.base["defense"] = int(mon.base["defense"]) + 2
			for dt in ["fire", "cold", "void"]:
				mon.resists[dt] = maxi(25, int(mon.resists.get(dt, 0)))
			if not mon.specials.has("protect_ally"):
				mon.specials.append("protect_ally")
			if not mon.specials.has("support_ward"):
				mon.specials.append("support_ward")


func _build_floor(d: int) -> FloorMap:
	return _build_floor_by_id(db.spine_floor_id(d))


var _role_cache: Dictionary = {}


## Tactical role per monster id, derived from its specials (difficulty
## pass). DungeonGen uses this only to compose same-room squads; spawn
## counts and weights are unchanged.
func _monster_roles() -> Dictionary:
	if not _role_cache.is_empty():
		return _role_cache
	for mid in db.ids("monsters"):
		var def := db.get_def("monsters", mid)
		var sp: Array = def.get("specials", [])
		var role := "melee"
		if sp.has("support_ward") or sp.has("support_rally") or sp.has("protect_ally"):
			role = "support"
		elif sp.has("ranged_shot") or sp.has("cinder_bolt") or sp.has("grave_chill") or sp.has("void_bolt") or sp.has("solar_bolt") or sp.has("drain_resource") or sp.has("iron_shackle") or sp.has("kite_ranged"):
			role = "ranged"
		elif int(def.get("defense", 0)) >= 3 or int(def.get("hp", 0)) >= 32:
			role = "frontline"
		elif int(def.get("speed", 100)) >= 115 or sp.has("warren_pounce") or sp.has("ambusher"):
			role = "fast"
		_role_cache[mid] = role
	return _role_cache


func _build_floor_by_id(fid: String) -> FloorMap:
	var fd := db.floor_def(fid)
	var d := int(fd["depth"])
	var extra: Array = atlas.get(fid, [])
	var m := DungeonGen.generate(Difficulty.apply_to_floor(db, difficulty, fd), _floor_seed_for(fid), extra, _monster_roles())
	for pt in m.portals:
		var tid := String(pt.get("target", ""))
		if db.has("floors", tid):
			pt["label"] = String(db.floor_def(tid)["name"])
	for s in m.spawns:
		if s["kind"] == "monster":
			var mon := _new_monster(String(s["id"]), s["pos"])
			if s.has("elite"):
				_apply_elite(mon, String(s["elite"]))
			_apply_difficulty_scaling(mon, d)
			mon.next_time = time + rng.range_i(0, 99)
			m.actors.append(mon)
		else:
			var it: Item = null
			if d >= 3 and rng.chance_pct(8):
				it = _maybe_artifact_drop()
			if it == null:
				it = _new_item(String(s["id"]))
				Affixes.roll_equipment(it, db, d, rng, bool(s.get("magic", false)))
			it.pos = s["pos"]
			m.items.append(it)
	m.spawns.clear()
	_place_floor_npcs(m, fd)
	_place_floor_cosmology(m, fd)
	return m


func _place_floor_cosmology(m: FloorMap, fd: Dictionary) -> void:
	if db == null or db.ids("entities").is_empty():
		return
	var fid := String(fd.get("id", m.floor_id))
	var sp := clampi(int(fd.get("depth", 1)), 1, 7)
	var crng := Rng.new(Rng.derive(run_seed, "cosmo_floor:" + fid))
	# Place one ancient deity shrine on ~70% of floors (100% on Sphere 1 so discovery is immediate).
	if sp == 1 or crng.chance_pct(70):
		var eid := Cosmology.entity_for_sphere(db, sp, crng)
		var spot := _free_npc_spot(m, crng)
		if eid != "" and spot.x >= 0:
			var ed := db.get_def("entities", eid)
			m.features.append({
				"x": spot.x, "y": spot.y,
				"kind": "mythic_shrine", "sub": eid,
				"cosmo_label": "Shrine of %s" % String(ed["name"]),
				"revealed": true, "used": false,
			})
	# Place rare super-mob evidence / encounter trace (~65% of floors, Sphere 2+; or Sphere 1 trace 40%).
	if (sp >= 2 and crng.chance_pct(65)) or (sp == 1 and crng.chance_pct(40)):
		var sid := Cosmology.smob_for_sphere(db, sp, crng)
		var tspot := _free_npc_spot(m, crng)
		if sid != "" and tspot.x >= 0:
			var sd := db.get_def("super_mobs", sid)
			m.features.append({
				"x": tspot.x, "y": tspot.y,
				"kind": "super_mob_trace", "sub": sid,
				"cosmo_label": "Trace: %s" % String(sd["name"]).split(",")[0],
				"revealed": true, "used": false,
			})


func _apply_difficulty_scaling(mon: Actor, d: int) -> void:
	if difficulty == "adversary":
		var bhp := maxi(2, mon.hp * 15 / 100)
		mon.base["max_hp"] = int(mon.base["max_hp"]) + bhp
		mon.hp = int(mon.base["max_hp"])
		if d >= 3:
			mon.base["accuracy"] = int(mon.base.get("accuracy", 0)) + 1
	elif difficulty == "sovereign":
		var bhp := maxi(4, mon.hp * 30 / 100)
		mon.base["max_hp"] = int(mon.base["max_hp"]) + bhp
		mon.hp = int(mon.base["max_hp"])
		mon.base["accuracy"] = int(mon.base.get("accuracy", 0)) + (2 if d >= 3 else 1)
		if d >= 2:
			mon.base["bonus_damage"] = int(mon.base.get("bonus_damage", 0)) + (2 if d >= 5 else 1)


func _free_npc_spot(m: FloorMap, nrng: Rng) -> Vector2i:
	var candidates: Array[Vector2i] = []
	for r in m.rooms:
		for y in range(r.position.y + 1, r.end.y - 1):
			for x in range(r.position.x + 1, r.end.x - 1):
				var p := Vector2i(x, y)
				if not (m.get_tile(p) in [Tiles.FLOOR, Tiles.SANCTUARY_FLOOR]):
					continue
				if p == m.up_pos or p == m.down_pos or p == m.exit_pos:
					continue
				if not m.feature_at(p).is_empty() or m.actor_at(p) != null:
					continue
				candidates.append(p)
	if candidates.is_empty():
		return Vector2i(-1, -1)
	return candidates[nrng.range_i(0, candidates.size() - 1)]


func _place_floor_npcs(m: FloorMap, fd: Dictionary) -> void:
	var fid := String(fd["id"])
	var npc_pool: Array[String] = []
	for nid in db.ids("npcs"):
		var flist: Array = db.get_def("npcs", nid).get("floors", [])
		if flist.has(fid):
			npc_pool.append(String(nid))
	if npc_pool.is_empty():
		return
	npc_pool.sort()
	var nrng := Rng.new(_floor_seed_for(fid) ^ 0x4E5043)
	var thread_npcs: Array[String] = []
	for nid in npc_pool:
		if not Threads.matching_threads_for_npc(threads_state, db, nid).is_empty():
			thread_npcs.append(nid)
	var count := mini(npc_pool.size(), maxi(2 if String(fd.get("region_kind", "")) == "settlement" else 1, thread_npcs.size()))
	for _i in count:
		if npc_pool.is_empty():
			break
		var nid := String(nrng.pick(thread_npcs)) if not thread_npcs.is_empty() else String(nrng.pick(npc_pool))
		thread_npcs.erase(nid)
		npc_pool.erase(nid)
		var spot := _free_npc_spot(m, nrng)
		if spot.x < 0:
			break
		var ndef := db.get_def("npcs", nid)
		m.features.append({
			"kind": "npc",
			"sub": nid,
			"npc_name": "%s (%s)" % [String(ndef["name"]), String(ndef["role"])],
			"x": spot.x, "y": spot.y,
			"revealed": true, "used": false,
		})


func npc_standing_of(npc_id: String) -> int:
	return int(npc_standing.get(npc_id, 0))


func faction_pole_of(faction_id: String) -> String:
	return String(faction_flags.get(faction_id, ""))


func adjust_npc_standing(npc_id: String, delta: int) -> void:
	npc_standing[npc_id] = clampi(npc_standing_of(npc_id) + delta, -2, 3)


func set_faction_pole(faction_id: String, pole: String) -> void:
	faction_flags[faction_id] = pole


func _enter_floor(d: int, arriving_from_above: bool) -> void:
	_enter_floor_by_id(db.spine_floor_id(d), "above" if arriving_from_above else "below")


func _enter_floor_by_id(target_id: String, arrival_kind: String, from_id: String = "") -> void:
	if floor_id != "" and floors.has(floor_id) and player in current_floor().actors:
		current_floor().actors.erase(player)
	var first_ever := not floors.has(target_id)
	floor_id = target_id
	var fd := db.floor_def(target_id)
	depth = int(fd["depth"])
	if depth > max_sphere_reached:
		_record_equipped_bio("Entered Sphere %d (%s)" % [depth, String(fd.get("name", target_id))])
	max_sphere_reached = maxi(max_sphere_reached, depth)
	if not visited_floors.has(target_id):
		visited_floors.append(target_id)
	if first_ever:
		floors[target_id] = _build_floor_by_id(target_id)
	var m := current_floor()
	if Rivals.stamp_trace_on_floor(self, m):
		log_msg("Fresh tallow wax marks the floor — another exile passed this way.", "lore")
	if auditor_active and not auditor_slain:
		_ensure_auditor_on_floor(m)
	var target := m.up_pos if arrival_kind == "above" else (m.down_pos if m.down_pos.x >= 0 else m.up_pos)
	if from_id != "":
		for pt in m.portals:
			if String(pt.get("target", "")) == from_id:
				target = Vector2i(int(pt["x"]), int(pt["y"]))
				break
	if target_id == db.spine_floor_id(1) and arrival_kind == "above" and first_ever:
		player.pos = _adjacent_free(m, target)
	else:
		player.pos = _nearest_free(m, target)
	m.actors.insert(0, player)
	for a in m.actors:
		if not a.is_player:
			a.next_time = maxi(a.next_time, time + 1)
	_player_dist_pos = Vector2i(-99999, -99999)
	if telemetry != null:
		telemetry.on_floor(self, target_id)
		_tel("floor_first" if first_ever else "floor_revisit", target_id)
	_thread_event("floor", target_id)
	_thread_event("visit_floor", target_id)
	Cosmology.apply_floor_threat(self, target_id)
	if not first_ever or target_id != db.spine_floor_id(1):
		_maybe_surface_venefica_naming()


func _adjacent_free(m: FloorMap, p: Vector2i) -> Vector2i:
	for dir in Grid.DIRS_8:
		var q := p + dir
		if m.is_walkable(q) and m.actor_at(q) == null:
			return q
	return _nearest_free(m, p)


func _nearest_free(m: FloorMap, p: Vector2i) -> Vector2i:
	if m.actor_at(p) == null and m.is_walkable(p):
		return p
	var dist := Pathing.distance_map(m, p)
	var best := p
	var best_d := 1 << 30
	for y in m.height:
		for x in m.width:
			var q := Vector2i(x, y)
			var dq := dist[m.idx(q)]
			if dq > 0 and dq < best_d and m.actor_at(q) == null:
				best = q
				best_d = dq
	return best


# ---------------------------------------------------------------- log

func _emit_event(kind: String, data: Dictionary = {}) -> void:
	event_serial += 1
	var ev := data.duplicate()
	ev["serial"] = event_serial
	ev["kind"] = kind
	ev["turn"] = turns
	events.append(ev)
	if events.size() > EVENT_LIMIT:
		events.pop_front()


func _tel(cat: String, key: String, n: int = 1) -> void:
	if telemetry != null:
		telemetry.count(cat, key, n)


func log_msg(text: String, kind: String = "info") -> void:
	if text == "":
		return
	messages.append({"t": text, "k": kind, "n": turns})
	if messages.size() > LOG_LIMIT:
		messages.pop_front()
	log_serial += 1


# ---------------------------------------------------------------- player actions
# Each returns true when the action spent time (and so advanced the world).

func _rec_start(action: String, args: Array = []) -> void:
	if replay_recorder == null or _rec_lock:
		return
	_rec_cmd = {"t": turns, "a": action, "args": args.duplicate(true)}


func _rec_now(action: String, args: Array = []) -> void:
	if replay_recorder == null or _rec_lock:
		return
	replay_recorder.record(turns, action, args)


func _flush_rec() -> void:
	if replay_recorder == null or _rec_cmd.is_empty():
		return
	replay_recorder.record(int(_rec_cmd["t"]), String(_rec_cmd["a"]), _rec_cmd["args"])
	_rec_cmd.clear()


func _rec_cancel() -> void:
	_rec_cmd.clear()


func player_move(dir: Vector2i) -> bool:
	if state != State.PLAYING or dir == Vector2i.ZERO:
		return false
	_rec_start("move", [dir.x, dir.y])
	var m := current_floor()
	var target := player.pos + dir
	var other := m.actor_at(target)
	if other != null and other != player:
		if not m.can_step(player.pos, target):
			_rec_cancel()
			return false
		if telemetry != null:
			telemetry.on_action(self, "melee")
		_attack(player, other)
		return _finish_player_action(COST_ATTACK)
	if player.has_status("pinned"):
		var rem := player.status_turns("pinned")
		log_msg("You are shackled in place (%d %s left) — press Space or '.' to advance a turn, strike an adjacent foe, shoot, or blink free." % [rem, "turn" if rem == 1 else "turns"], "danger")
		_rec_cancel()
		return false
	if m.get_tile(target) == Tiles.DOOR_SEALED:
		log_msg("The Unwritten Door will not open while its warden stands.", "info")
		_rec_cancel()
		return false
	var feat_ahead := m.revealed_feature_at(target)
	if feat_ahead.get("kind", "") == "secret_door" and not bool(feat_ahead.get("used", false)):
		_open_secret_door(target)
		return _finish_player_action(COST_ITEM)
	if not m.can_step(player.pos, target):
		_rec_cancel()
		return false
	var move_cost := COST_MOVE + (25 if m.get_tile(target) == Tiles.WATER_SHALLOW else 0)
	var old_pos := player.pos
	player.pos = target
	_emit_event("move", {"actor_id": player.id, "from": old_pos, "to": target, "tile": m.get_tile(target), "is_player": true})
	_on_actor_enter_tile(player, target)
	if state != State.PLAYING:
		_flush_rec()
		return true
	_describe_floor_here()
	if m.get_tile(target) == Tiles.DOOR_OPEN:
		_flush_rec()
		_win()
		return true
	return _finish_player_action(move_cost)


func player_wait() -> bool:
	if state != State.PLAYING:
		return false
	_rec_start("wait")
	player.flags["wait_turn"] = turns + 1
	return _finish_player_action(COST_WAIT)


func player_pickup(skip_dropped: bool = false) -> bool:
	if state != State.PLAYING:
		return false
	_rec_start("pickup", [skip_dropped])
	var here := current_floor().items_at(player.pos)
	if here.is_empty():
		log_msg("There is nothing here to take.")
		_rec_cancel()
		return false
	var it: Item = null
	for cand in here:
		if skip_dropped and cand.dropped:
			continue
		it = cand
		break
	if it == null:
		_rec_cancel()
		return false # only the player's own drops are here; nothing to auto-take
	if not _can_carry(player, it):
		log_msg("Your pack is full.", "danger")
		_rec_cancel()
		return false
	current_floor().items.erase(it)
	var shown := item_name(it)
	it.dropped = false
	_add_to_inventory(player, it)
	log_msg("You take the %s." % shown, "good")
	return _finish_player_action(COST_ITEM)


## Picks up all non-dropped items underfoot until the pack is full. Spends 1 turn
## if at least one item was collected.
func player_pickup_all(skip_dropped: bool = true) -> int:
	if state != State.PLAYING:
		return 0
	_rec_start("pickup_all", [skip_dropped])
	var here := current_floor().items_at(player.pos)
	if here.is_empty():
		_rec_cancel()
		return 0
	var taken := 0
	var last_name := ""
	var full := false
	for cand in here:
		if skip_dropped and cand.dropped:
			continue
		if not _can_carry(player, cand):
			full = true
			break
		current_floor().items.erase(cand)
		last_name = item_name(cand)
		cand.dropped = false
		_add_to_inventory(player, cand)
		taken += 1
	if taken == 0:
		if full:
			log_msg("Your pack is full.", "danger")
		_rec_cancel()
		return 0
	if taken == 1:
		log_msg("You take the %s." % last_name, "good")
	else:
		log_msg("You take %d items." % taken, "good")
	if full:
		log_msg("Your pack is full; some items remain.", "info")
	_finish_player_action(COST_ITEM)
	return taken


func player_drop(index: int) -> bool:
	if state != State.PLAYING or index < 0 or index >= player.inventory.size():
		return false
	_rec_start("drop", [index])
	var it := player.inventory[index]
	player.inventory.remove_at(index)
	it.pos = player.pos
	it.dropped = true # left here on purpose: automation must not take it back
	current_floor().items.append(it)
	log_msg("You drop the %s." % item_name(it))
	return _finish_player_action(COST_ITEM)


## Drops multiple inventory items in one turn. Deduplicates and sorts indices
## descending so removal never shifts lower indices.
func player_drop_many(indices: Array) -> int:
	if state != State.PLAYING or indices.is_empty():
		return 0
	_rec_start("drop_many", [indices.duplicate()])
	var uniq := {}
	for raw in indices:
		var idx := int(raw)
		if idx >= 0 and idx < player.inventory.size():
			uniq[idx] = true
	if uniq.is_empty():
		_rec_cancel()
		return 0
	var sorted_idx: Array[int] = []
	for k in uniq:
		sorted_idx.append(int(k))
	sorted_idx.sort()
	sorted_idx.reverse()
	var dropped_n := 0
	var last_name := ""
	for idx in sorted_idx:
		var it := player.inventory[idx]
		player.inventory.remove_at(idx)
		it.pos = player.pos
		it.dropped = true
		current_floor().items.append(it)
		last_name = item_name(it)
		dropped_n += 1
	if dropped_n == 1:
		log_msg("You drop the %s." % last_name)
	else:
		log_msg("You drop %d items." % dropped_n)
	_finish_player_action(COST_ITEM)
	return dropped_n


## Equips or uses the inventory item at `index`, depending on its kind.
func player_use(index: int) -> bool:
	return player_use_at(index, Vector2i(-1, -1))


func player_use_at(index: int, target_pos: Vector2i = Vector2i(-1, -1)) -> bool:
	if state != State.PLAYING or index < 0 or index >= player.inventory.size():
		return false
	if target_pos.x >= 0:
		_rec_start("use_at", [index, target_pos.x, target_pos.y])
	else:
		_rec_start("use", [index])
	var it := player.inventory[index]
	var d := it.def(db)
	if String(d["kind"]) == "consumable":
		var eff := String(d["effect"])
		var acted := false
		if eff == "projectile":
			acted = _throw_consumable(it, index, d, target_pos)
		elif eff == "scroll":
			acted = _cast_scroll(it, index, d, target_pos)
		else:
			_consume(player, it, index)
			acted = _finish_player_action(COST_ITEM)
		if acted:
			id_known[it.template_id] = true
			_tel("consumable", it.template_id)
			# Conduct (T1.5): projectiles and scrolls are not basic melee.
			if eff == "projectile" or eff == "scroll":
				conduct_melee_only = false
			if telemetry != null:
				telemetry.on_action(self, "consumable")
		if not acted:
			_rec_cancel()
		return acted
	if String(d["kind"]) == "relic":
		return player_work_relic(index)
	var slot := _slot_for(it)
	var old := player.equipped(slot)
	if old != null and old.buc == "cursed":
		identify_item(old)
		log_msg("The cursed %s will not let go! Read a scroll of unbinding or break the chain." % item_name(old), "danger")
		_rec_cancel()
		return false
	var was_unid := not it.identified
	identify_item(it)
	_tel("equip", _slot_for(it) + ":" + it.template_id + (":" + it.rarity if it.rarity != "common" else ""))
	player.inventory.remove_at(index)
	var hp_frac := float(player.hp) / float(player.stat("max_hp"))
	player.equipment[slot] = it
	if old != null:
		player.inventory.insert(index, old)
	# Gear that changes max health keeps the same fraction of health.
	player.hp = clampi(int(roundf(hp_frac * player.stat("max_hp"))), 1, player.stat("max_hp"))
	if was_unid and it.buc == "cursed":
		log_msg("You ready the %s—and feel a cold lock snap shut!" % item_name(it), "danger")
	else:
		log_msg("You ready the %s." % item_name(it), "good")
	return _finish_player_action(COST_ITEM)


func projectile_trace(from: Vector2i, to: Vector2i, max_range: int) -> Dictionary:
	var m := current_floor()
	var path: Array[Vector2i] = []
	var last_free := from
	var impact := from
	var hit_actor: Actor = null
	var blocked := false
	for p in Grid.line(from, to):
		if Grid.chebyshev(from, p) > max_range:
			break
		if not m.in_bounds(p) or not m.is_transparent(p) or not m.is_walkable(p):
			blocked = true
			impact = last_free
			break
		path.append(p)
		impact = p
		last_free = p
		var a := m.actor_at(p)
		if a != null and a.is_alive():
			hit_actor = a
			break
	return {"path": path, "hit_actor": hit_actor, "impact": impact, "last_free": last_free, "blocked": blocked}


func _resolve_target_pos(target_pos: Vector2i, max_range: int, need_clear_shot: bool = false) -> Vector2i:
	if target_pos.x >= 0:
		return target_pos
	var m := current_floor()
	var best: Actor = null
	var best_d := 1 << 30
	for a in m.actors:
		if not a.is_player and a.is_alive() and m.is_visible(a.pos):
			var dist := Grid.chebyshev(player.pos, a.pos)
			if dist <= max_range and dist < best_d:
				if need_clear_shot:
					var tr := projectile_trace(player.pos, a.pos, max_range)
					if tr["hit_actor"] != a:
						continue
				best = a
				best_d = dist
	if best != null:
		return best.pos
	var fallback := nearest_visible_hostile(max_range)
	return fallback.pos if fallback != null else Vector2i(-1, -1)


func player_fire(target_pos: Vector2i = Vector2i(-1, -1)) -> bool:
	if state != State.PLAYING:
		return false
	if target_pos.x >= 0:
		_rec_start("fire", [target_pos.x, target_pos.y])
	else:
		_rec_start("fire", [])
	var w := player.equipped("ranged")
	if w == null:
		log_msg("You have no ranged weapon equipped.", "info")
		_rec_cancel()
		return false
	var d := w.def(db)
	var max_range := int(d.get("range", 5)) + (1 if player.has_trait("steady_aim") else 0)
	var tpos := _resolve_target_pos(target_pos, max_range, true)
	if tpos.x < 0:
		log_msg("No target in range.", "info")
		_rec_cancel()
		return false
	var m := current_floor()
	var dist := Grid.chebyshev(player.pos, tpos)
	if dist == 0 or dist > max_range or not m.is_visible(tpos):
		log_msg("Target is out of range or sight.", "info")
		_rec_cancel()
		return false
	var tr := projectile_trace(player.pos, tpos, max_range)
	var foe: Actor = tr["hit_actor"]
	if tr["blocked"] and foe == null:
		log_msg("Your line of fire is blocked.", "info")
		_rec_cancel()
		return false
	# Conduct (T1.5): a ranged shot is not a basic melee attack.
	conduct_melee_only = false
	_check_covenant_taboos("ranged")
	if foe == null:
		log_msg("Your shot flies into empty air.", "info")
		return _finish_player_action(COST_ATTACK)
	if telemetry != null:
		telemetry.on_action(self, "ranged")
	var dtype := w.effective_damage_type(db)
	var res := Combat.resolve_ranged(player, foe, Grid.chebyshev(player.pos, foe.pos),
		String(d["damage"]), int(d.get("accuracy", 0)) + w.total_mod(db, "accuracy"), int(d.get("crit", 0)), dtype, rng, w.total_mod(db, "damage"))
	foe.awake = true
	_remember_player(foe)
	if not res["hit"]:
		_emit_event("ranged_shot", {"from": player.pos, "to": foe.pos, "hit": false, "dmg_type": dtype})
		player_missed_once = true
		log_msg("Your shot misses the %s%s." % [foe.name, _miss_suffix(res)], "combat")
		return _finish_player_action(COST_ATTACK)
	var dmg := int(res["damage"])
	_emit_event("ranged_shot", {"from": player.pos, "to": foe.pos, "hit": true, "dmg_type": dtype, "amount": dmg})
	var note := _combat_note(res)
	log_msg("You shoot the %s for %d%s." % [foe.name, dmg, note], "combat")
	if player.resource_kind() == "poise" and (bool(res["crit"]) or bool(res["sneak"])):
		player.resource = mini(player.max_resource(), player.resource + 1)
	apply_damage(foe, dmg, player.name, dtype)
	var st := w.effective_status(db)
	if foe.is_alive() and st != "":
		apply_status(foe, st)
	return _finish_player_action(COST_ATTACK)


## "(72% to hit)" suffix for a miss log line, from Combat's rolled chance.
func _miss_suffix(res: Dictionary, at_you: bool = false) -> String:
	return " (%d%% to hit%s)" % [int(res.get("chance", 0)), " you" if at_you else ""]


func _combat_note(res: Dictionary) -> String:
	var parts: PackedStringArray = []
	var dtype := String(res.get("type", "physical"))
	if dtype != "physical":
		parts.append(dtype)
	var r := int(res.get("resist", 0))
	if r > 0:
		parts.append("resisted")
	elif r < 0:
		parts.append("vulnerable")
	if bool(res.get("crit", false)):
		parts.append("critical")
	return " (%s)" % ", ".join(parts) if not parts.is_empty() else ""


func _throw_consumable(it: Item, index: int, d: Dictionary, target_pos: Vector2i) -> bool:
	var max_range := int(d.get("range", 4)) + (1 if player.has_trait("steady_aim") else 0)
	var tpos := _resolve_target_pos(target_pos, max_range, true)
	if tpos.x < 0:
		log_msg("No target in range for %s." % d["name"], "info")
		return false
	var m := current_floor()
	if Grid.chebyshev(player.pos, tpos) > max_range or not m.is_visible(tpos):
		log_msg("Target is out of range or sight.", "info")
		return false
	var tr := projectile_trace(player.pos, tpos, max_range)
	var foe: Actor = tr["hit_actor"]
	var aoe := int(d.get("aoe_radius", 0))
	if tr["blocked"] and foe == null and aoe <= 0:
		log_msg("Your throw is blocked by stone.", "info")
		return false
	var dtype := String(d.get("damage_type", "physical"))
	var alch_flask := player.has_trait("alchemical_potency") and String(d.get("glyph", "")) == "!"
	if aoe > 0:
		var center: Vector2i = foe.pos if foe != null else Vector2i(tr["impact"])
		var targets: Array[Actor] = []
		for a in m.actors:
			if not a.is_player and a.is_alive() and Grid.chebyshev(center, a.pos) <= aoe:
				targets.append(a)
		if targets.is_empty():
			log_msg("The %s shatters harmlessly." % d["name"], "info")
		for a in targets:
			a.awake = true
			_remember_player(a)
			var raw := Dice.roll(String(d["damage"]), rng)
			if alch_flask:
				raw = maxi(1, int(roundf(float(raw) * 1.10)))
			var mit := Combat.mitigate(raw, a, dtype)
			log_msg("The %s blasts the %s for %d (%s)." % [d["name"], a.name, int(mit["damage"]), dtype], "combat")
			apply_damage(a, int(mit["damage"]), player.name, dtype)
			if a.is_alive() and d.has("status"):
				apply_status(a, String(d["status"]))
	else:
		if foe == null:
			log_msg("Your %s hits nothing." % d["name"], "info")
		else:
			var res := Combat.resolve_ranged(player, foe, Grid.chebyshev(player.pos, foe.pos),
				String(d["damage"]), 2, 0, dtype, rng)
			foe.awake = true
			_remember_player(foe)
			if not res["hit"]:
				player_missed_once = true
				log_msg("Your %s misses the %s%s." % [d["name"], foe.name, _miss_suffix(res)], "combat")
			else:
				var hit_d := int(res["damage"])
				if alch_flask:
					hit_d = maxi(1, int(roundf(float(hit_d) * 1.20)))
				log_msg("Your %s strikes the %s for %d%s." % [d["name"], foe.name, hit_d, _combat_note(res)], "combat")
				apply_damage(foe, hit_d, player.name, dtype)
				if foe.is_alive() and d.has("status"):
					apply_status(foe, String(d["status"]))
	it.quantity -= 1
	if it.quantity <= 0:
		player.inventory.remove_at(index)
	return _finish_player_action(COST_ITEM)


func _cast_scroll(it: Item, index: int, d: Dictionary, target_pos: Vector2i) -> bool:
	var m := current_floor()
	var spell := String(d["spell"])
	var max_range := int(d.get("range", 5))
	var will_v := maxi(0, player.stat("will"))
	match spell:
		"phase_step":
			var dest := target_pos
			if dest.x < 0:
				dest = _best_blink_tile(m, max_range)
			if dest.x < 0 or Grid.chebyshev(player.pos, dest) > max_range or not m.is_visible(dest) or not m.is_walkable(dest) or m.actor_at(dest) != null:
				log_msg("No valid open tile in phase range.", "info")
				return false
			player.pos = dest
			_remove_status(player, "pinned")
			update_fov()
			log_msg("You read the %s and fold through the air." % d["name"], "good")
		"abyssal_lance":
			var tpos := _resolve_target_pos(target_pos, max_range, false)
			if tpos.x < 0 or tpos == player.pos or not m.is_visible(tpos):
				log_msg("No target in line for the lance.", "info")
				return false
			var ray_end := player.pos
			for p in Grid.line(player.pos, player.pos + (tpos - player.pos) * max_range):
				if Grid.chebyshev(player.pos, p) > max_range or not m.in_bounds(p) or not m.is_transparent(p) or not m.is_walkable(p):
					break
				ray_end = p
			var hits: Array[Actor] = []
			for p in Grid.line(player.pos, ray_end):
				var a := m.actor_at(p)
				if a != null and not a.is_player and a.is_alive():
					hits.append(a)
			if hits.is_empty():
				log_msg("The lance of void cuts only stone and air.", "info")
			for a in hits:
				a.awake = true
				_remember_player(a)
				var raw := Dice.roll("2d6", rng) + will_v
				var mit := Combat.mitigate(raw, a, "void")
				log_msg("Abyssal lance pierces the %s for %d (void)." % [a.name, int(mit["damage"])], "combat")
				apply_damage(a, int(mit["damage"]), player.name, "void")
		"cinder_ward":
			var hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= max_range:
					a.awake = true
					_remember_player(a)
					var raw := Dice.roll("2d5", rng) + will_v
					var mit := Combat.mitigate(raw, a, "fire")
					apply_damage(a, int(mit["damage"]), player.name, "fire")
					if a.is_alive():
						apply_status(a, "burning")
					hits += 1
			apply_status(player, "braced")
			log_msg("Cinder ward erupts across %d foe%s and braces your stance." % [hits, "" if hits == 1 else "s"], "good")
		"identify":
			var n := identify_pack()
			log_msg("The witness sheds calm light: %d item%s identified." % [n, "" if n == 1 else "s"] if n > 0 else "Nothing in your pack remains hidden.", "good")
		"unbind":
			var n := unbind_curses(false)
			log_msg("Cold iron locks snap open (%d unbound)." % n if n > 0 else "No curses bound you.", "good")
		"sanctuary_ward":
			apply_status(player, "sanctuary_ward")
			subjugation = maxi(0, subjugation - 1)
			var healed := Dice.roll("1d6", rng) + 2
			player.hp = mini(player.stat("max_hp"), player.hp + healed)
			log_msg("Quiet sanctuary light steadies your guard (+%d HP, -1 Subjugation)." % healed, "good")
		"chain_break":
			for cid in ["pinned", "bleeding", "demanded", "dread", "debility", "degradation", "perception_fog", "entangled", "isolation", "exposure"]:
				_remove_status(player, cid)
			subjugation = maxi(0, subjugation - 2)
			log_msg("The writ strikes your name off the docket; the Chains slacken (-2 Subjugation).", "good")
		"map_reveal":
			for fy in range(maxi(0, player.pos.y - 18), mini(m.height, player.pos.y + 19)):
				for fx in range(maxi(0, player.pos.x - 18), mini(m.width, player.pos.x + 19)):
					m.set_explored(Vector2i(fx, fy))
			for f in m.features:
				if Grid.chebyshev(player.pos, Vector2i(int(f["x"]), int(f["y"]))) <= 18:
					f["revealed"] = true
			update_fov()
			log_msg("Survey lines flare briefly across the stone, revealing walls and seams.", "good")
		"blink_swap":
			var foe := nearest_visible_hostile(max_range)
			if foe == null:
				var dest := _best_blink_tile(m, max_range)
				if dest.x < 0:
					log_msg("No visible anchor for the translocation.", "info")
					return false
				player.pos = dest
			else:
				var foe_pos := foe.pos
				foe.pos = player.pos
				player.pos = foe_pos
				_remove_status(player, "pinned")
			update_fov()
			log_msg("You invert coordinates across the Geometry!", "good")
		"rime_nova":
			var r_hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= max_range:
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(Dice.roll("2d5", rng) + will_v, a, "cold")
					apply_damage(a, int(mit["damage"]), player.name, "cold")
					if a.is_alive():
						apply_status(a, "chilled")
					r_hits += 1
			log_msg("An ossuary frost-wave sweeps %d foe%s." % [r_hits, "" if r_hits == 1 else "s"], "good")
		"false_dawn":
			var f_hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= max_range:
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(Dice.roll("2d5", rng) + will_v, a, "radiant")
					apply_damage(a, int(mit["damage"]), player.name, "radiant")
					if a.is_alive():
						apply_status(a, "exposure")
					f_hits += 1
			log_msg("Harsh solar glare exposes %d foe%s." % [f_hits, "" if f_hits == 1 else "s"], "good")
		"void_snare":
			var v_hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= max_range:
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(Dice.roll("2d4", rng) + will_v, a, "void")
					apply_damage(a, int(mit["damage"]), player.name, "void")
					if a.is_alive():
						apply_status(a, "pinned")
					v_hits += 1
			log_msg("Chalk threads pin %d foe%s in the Margin." % [v_hits, "" if v_hits == 1 else "s"], "good")
		"iron_skin":
			_remove_status(player, "sundered")
			apply_status(player, "iron_skin")
			log_msg("Your coat and guard set like cold pig-iron.", "good")
		"haste_litany":
			apply_status(player, "haste_litany")
			log_msg("Your stride slips ahead of the sentry's count.", "good")
		"reclaim_vigor":
			var h_amt := Dice.roll("3d4+4", rng)
			player.hp = mini(player.stat("max_hp"), player.hp + h_amt)
			player.resource = mini(player.max_resource(), player.resource + 6)
			log_msg("Quiet breath returns (+%d HP, +6 %s)." % [h_amt, player.resource_label()], "good")
			_contract_event("heal_item")
		"consecrate_tile":
			for d8 in Grid.DIRS_8:
				var tp: Vector2i = player.pos + d8
				if m.in_bounds(tp) and m.get_tile(tp) in [Tiles.FLOOR, Tiles.ASH_EMBER, Tiles.RIME_ICE, Tiles.MIASMA, Tiles.SOLAR_GLARE]:
					m.set_tile(tp, Tiles.SANCTUARY_FLOOR)
			if m.get_tile(player.pos) == Tiles.FLOOR:
				m.set_tile(player.pos, Tiles.SANCTUARY_FLOOR)
			log_msg("Chalk dust settles; clean sanctuary stone rings your feet.", "good")
		"audit_banish":
			var foe := nearest_visible_hostile(max_range)
			if foe == null:
				log_msg("No visible foe to strike from the roll.", "info")
				return false
			if foe.unique:
				var mit := Combat.mitigate(Dice.roll("2d6+2", rng) + will_v, foe, "void")
				apply_damage(foe, int(mit["damage"]), player.name, "void")
				log_msg("The writ tears at %s for %d (void)!" % [foe.name, int(mit["damage"])], "combat")
			else:
				var far := _best_blink_tile(m, 6)
				if far.x >= 0:
					foe.pos = far
					apply_status(foe, "chilled")
					log_msg("A void warrant hurls the %s across the chamber." % foe.name, "good")
		"quiet_shroud":
			apply_status(player, "quiet_shroud")
			apply_status(player, "veiled")
			log_msg("Linen silence draws tightly around your silhouette.", "good")
		"cinder_storm":
			var c_hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= max_range:
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(Dice.roll("2d6", rng) + will_v, a, "fire")
					apply_damage(a, int(mit["damage"]), player.name, "fire")
					if a.is_alive():
						apply_status(a, "burning")
					c_hits += 1
			log_msg("Dry furnace embers sweep %d foe%s." % [c_hits, "" if c_hits == 1 else "s"], "good")
		"oath_salve":
			_remove_status(player, "reckoning")
			_remove_status(player, "forsworn")
			apply_status(player, "apostate_focus")
			log_msg("You strike an unsigned tally; reckoning releases its grip.", "good")
	_trigger_ritual_cadence()
	it.quantity -= 1
	if it.quantity <= 0:
		player.inventory.remove_at(index)
	return _finish_player_action(COST_ITEM)


func _trigger_ritual_cadence() -> void:
	if player.has_trait("ritual_cadence"):
		player.resource = mini(player.max_resource(), player.resource + 4)
		apply_status(player, "braced")
		log_msg("Your ritual cadence steadies breath and guard (+4 Resonance, Braced).", "good")


func _best_blink_tile(m: FloorMap, max_range: int) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_score := -999999
	var foe := nearest_visible_hostile(max_range)
	for dy in range(-max_range, max_range + 1):
		for dx in range(-max_range, max_range + 1):
			var p := player.pos + Vector2i(dx, dy)
			if p == player.pos or Grid.chebyshev(player.pos, p) > max_range:
				continue
			if not m.is_visible(p) or not m.is_walkable(p) or m.actor_at(p) != null:
				continue
			var score := Grid.chebyshev(p, foe.pos) * 10 if foe != null else Grid.chebyshev(player.pos, p)
			if score > best_score:
				best_score = score
				best = p
	return best


func player_work_relic(index: int) -> bool:
	if state != State.PLAYING or index < 0 or index >= player.inventory.size():
		return false
	_rec_start("work_relic", [index])
	var it := player.inventory[index]
	var d := it.def(db)
	if String(d["kind"]) != "relic":
		_rec_cancel()
		return false
	_tel("relic_worked", it.template_id)
	var sid := String(d["work_status"])
	var cost := int(d.get("work_cost_hp", 0))
	if cost > 0 and player.has_trait("infernal_blood"):
		cost = maxi(1, cost - 1)
	if player.has_status(sid):
		log_msg("The %s is already active." % d["name"])
		_rec_cancel()
		return false
	if cost > 0 and player.hp <= cost:
		log_msg("You lack the blood to work the %s." % d["name"], "danger")
		_rec_cancel()
		return false
	if telemetry != null:
		telemetry.on_relic(self, "work", it.template_id)
	player.hp -= cost
	apotheosis += 1
	apply_status(player, sid)
	if sid in ["confessors_clarity", "lamp_vigil", "witness_mirror_work"]:
		if player.has_status("perception_fog"):
			_remove_status(player, "perception_fog")
			log_msg("The grey fog parts.", "good")
		if sid != "witness_mirror_work":
			var n := identify_pack()
			if n > 0:
				log_msg("Its light lays bare %d hidden item%s." % [n, "" if n == 1 else "s"], "good")
	if sid == "archive_lens_work":
		for f in current_floor().features:
			if Grid.chebyshev(player.pos, Vector2i(int(f["x"]), int(f["y"]))) <= 6:
				f["revealed"] = true
	if sid == "rime_bell_work":
		for a in current_floor().actors:
			if not a.is_player and a.is_alive() and Grid.chebyshev(player.pos, a.pos) <= 2:
				apply_status(a, "chilled")
	if sid in ["crown_decree", "unwritten_ledger_work"]:
		_remove_status(player, "entangled")
		subjugation = maxi(0, subjugation - (subjugation if sid == "crown_decree" else 2))
	if sid in ["almoners_grace", "salt_hourglass_work"]:
		player.resource = mini(player.max_resource(), player.resource + (4 if sid == "almoners_grace" else 3))
	if sid == "almoners_grace":
		_contract_event("heal_item")
	if player.has_trait("penance_vigor"):
		player.resource = mini(player.max_resource(), player.resource + 2)
		player.hp = mini(player.stat("max_hp"), player.hp + 1)
	update_fov()
	var msg := "You work the %s (-%d HP)." % [d["name"], cost] if cost > 0 else "You work the %s." % d["name"]
	log_msg(msg, "good")
	_emit_event("relic_work", {"pos": player.pos, "item_id": it.template_id})
	_thread_event("relic", it.template_id)
	_thread_event("work_relic", it.template_id)
	return _finish_player_action(COST_ITEM)


func player_transmute_relic(index: int) -> bool:
	if state != State.PLAYING or index < 0 or index >= player.inventory.size():
		return false
	_rec_start("transmute_relic", [index])
	var it := player.inventory[index]
	var d := it.def(db)
	if String(d["kind"]) != "relic":
		_rec_cancel()
		return false
	var mods: Dictionary = d.get("transmute_mods", {})
	_tel("relic_transmuted", it.template_id)
	if telemetry != null:
		telemetry.on_relic(self, "transmute", it.template_id)
	_grant_permanent(mods)
	player.inventory.remove_at(index)
	var freed := unbind_curses(true)
	if freed > 0:
		log_msg("The transmutation snaps the curse on your gear!", "good")
	apotheosis += 2
	way_serpent += 1
	update_fov()
	log_msg("You transmute the %s; its power stays with you." % d["name"], "lore")
	_emit_event("relic_transmute", {"pos": player.pos, "item_id": it.template_id})
	_thread_event("relic", it.template_id)
	_thread_event("transmute_relic", it.template_id)
	return _finish_player_action(COST_ITEM)


func player_unequip(slot: String) -> bool:
	if state != State.PLAYING:
		return false
	_rec_start("unequip", [slot])
	var it := player.equipped(slot)
	if it == null:
		_rec_cancel()
		return false
	if it.buc == "cursed":
		it.identified = true
		log_msg("The cursed %s refuses to come off!" % item_name(it), "danger")
		_rec_cancel()
		return false
	if player.inventory.size() >= Actor.INVENTORY_LIMIT:
		log_msg("Your pack is full.", "danger")
		_rec_cancel()
		return false
	player.equipment.erase(slot)
	player.inventory.append(it)
	player.hp = mini(player.hp, player.stat("max_hp"))
	log_msg("You set aside the %s." % item_name(it))
	return _finish_player_action(COST_ITEM)


func _gate_target_id() -> String:
	var m := current_floor()
	var t := m.get_tile(player.pos)
	if t == Tiles.STAIRS_DOWN and depth < db.max_depth():
		return db.spine_floor_id(depth + 1)
	var pt := m.portal_at(player.pos)
	if not pt.is_empty():
		var tid := String(pt.get("target", ""))
		if tid != "" and int(db.floor_def(tid).get("depth", depth)) > depth:
			return tid
	return ""


func gate_target_def() -> Dictionary:
	var tid := _gate_target_id()
	return db.floor_def(tid) if tid != "" else {}


func needs_gate_to_descend() -> bool:
	if state != State.PLAYING:
		return false
	var tid := _gate_target_id()
	return tid != "" and not floors.has(tid)


func player_descend_gate(method: String) -> bool:
	if state != State.PLAYING:
		return false
	_rec_start("descend_gate", [method])
	var tid := _gate_target_id()
	if tid == "":
		log_msg("There are no stairs here.")
		_rec_cancel()
		return false
	if not GATE_METHODS.has(method):
		_rec_cancel()
		return false
	var first_visit := not floors.has(tid)
	if first_visit:
		match method:
			"stormed":
				var cost := mini(3, maxi(0, player.hp - 1))
				player.hp -= cost
				apotheosis += 2
				log_msg("You force the Sphere Gate open.", "danger")
			"serpents_key":
				var cost := mini(2, maxi(0, player.hp - 1))
				player.hp -= cost
				way_serpent += 1
				apotheosis += 1
				log_msg("You slip the Serpent's Key into the seam of the gate.", "lore")
			"given_back":
				var cidx := -1
				for i in player.inventory.size():
					var id_def := player.inventory[i].def(db)
					if String(id_def["kind"]) == "consumable" and String(id_def.get("effect", "")) != "heal":
						cidx = i
						break
				if cidx < 0:
					for i in player.inventory.size():
						if String(player.inventory[i].def(db)["kind"]) == "consumable":
							cidx = i
							break
				if cidx >= 0:
					var cit := player.inventory[cidx]
					cit.quantity -= 1
					if cit.quantity <= 0:
						player.inventory.remove_at(cidx)
				else:
					player.hp -= mini(3, maxi(0, player.hp - 1))
				way_return += 1
				apotheosis = maxi(0, apotheosis - 2)
				log_msg("You lay down leverage at the threshold and pass.", "good")
			"by_name":
				apotheosis = maxi(0, apotheosis - 1)
				log_msg("You speak your own name to the gate; something below hears it.", "lore")
				if player.has_trait("mask_stances") and not player.is_venefica_unlocked():
					player.unlock_venefica(true)
					log_msg("The gate answers your spoken name — Lux Venefica can now unify early (m).", "good")
	if first_visit:
		_tel("gate", method)
		if telemetry != null:
			telemetry.on_action(self, "gate:" + method)
		_contract_event("gate:" + method)
		_contract_event("descend")
		_emit_event("seal_break", {"pos": player.pos, "method": method, "target": tid})
	var from_id := floor_id
	var via_portal := not current_floor().portal_at(player.pos).is_empty()
	_enter_floor_by_id(tid, "portal" if via_portal else "above", from_id if via_portal else "")
	if first_visit and method == "by_name":
		var nearest: Actor = null
		var best_d := 1 << 30
		for a in current_floor().actors:
			if not a.is_player and a.is_alive():
				var d_m := Grid.chebyshev(a.pos, player.pos)
				if d_m < best_d:
					best_d = d_m
					nearest = a
		if nearest != null:
			nearest.awake = true
			_remember_player(nearest)
	var fd := current_floor_def()
	var sphere := String(fd.get("sphere", ""))
	var fname := "%s (%s)" % [fd.get("name", "the next floor"), sphere] if sphere != "" else String(fd.get("name", "the next floor"))
	log_msg("You descend to %s." % fname, "lore")
	log_msg(String(fd.get("description", "")), "lore")
	return _finish_player_action(COST_STAIRS)


## Takes the stairs or branch passage under the player, if any.
func player_stairs() -> bool:
	if state != State.PLAYING:
		return false
	_rec_start("stairs", [])
	var m := current_floor()
	var pt := m.portal_at(player.pos)
	if not pt.is_empty():
		var tid := String(pt.get("target", ""))
		if tid == "" or not db.has("floors", tid):
			_rec_cancel()
			return false
		if int(db.floor_def(tid).get("depth", depth)) > depth:
			return player_descend_gate("stormed")
		var first_visit := not floors.has(tid)
		_enter_floor_by_id(tid, "portal", m.floor_id)
		var fd := current_floor_def()
		log_msg("You cross into %s." % fd.get("name", tid), "lore")
		if first_visit:
			log_msg(String(fd.get("description", "")), "lore")
		return _finish_player_action(COST_STAIRS)
	var t := m.get_tile(player.pos)
	if t == Tiles.STAIRS_DOWN:
		return player_descend_gate("stormed")
	if t == Tiles.STAIRS_UP:
		if depth == 1:
			log_msg("Above is the Architect's daylight. You did not come down here to go back.")
			_rec_cancel()
			return false
		_enter_floor(depth - 1, false)
		log_msg("You climb back to %s." % current_floor_def().get("name", "the floor above"), "lore")
		return _finish_player_action(COST_STAIRS)
	log_msg("There are no stairs here.")
	_rec_cancel()
	return false


static func fracture_mask_for(cause: String) -> String:
	if cause in ["false_light", "chain_indulgence", "exposure", "chain_omnipotence", "perception_fog", "philosophers_loan"]:
		return "lilith"
	if cause in ["entangled", "isolation", "dread", "pinned", "chain_isolation", "chain_threat"]:
		return "eris"
	return "nyx"


func can_unify_venefica() -> String:
	if player == null or not player.has_trait("mask_stances"):
		return "Requires Mask Governance."
	if not player.is_venefica_unlocked():
		return "Wear Nyx, Eris & Lilith (%d/3) or speak your Name at a gate." % player.masks_worn().size()
	if player.mask == Masks.UNION_ID:
		return "Already unified."
	if player.has_status("false_light"):
		return "Cannot unify under the False Light."
	if player.has_status("entangled"):
		return "Cannot unify while Entangled."
	if player.mask_seized_turns() > 0 or player.has_status("dissolution") or player.has_status("isolation") or player.has_status("exposure"):
		return "Resolve Mask seizure first."
	return ""


func fracture_venefica(cause: String, reason: String = "") -> String:
	if player == null or not player.has_trait("mask_stances") or player.mask != Masks.UNION_ID:
		return ""
	var pick := fracture_mask_for(cause)
	player.mask = pick
	player.set_mask_seized_turns(8)
	player.mask_risk = maxi(player.mask_risk, MASK_RISK_MAX / 2)
	player.flags["venefica_fractures"] = int(player.flags.get("venefica_fractures", 0)) + 1
	var sid := Masks.seizure_status(pick)
	if sid != "":
		apply_status(player, sid)
	var why := reason if reason != "" else cause
	log_msg("Lux Venefica fractures (%s)! %s seizes the wheel." % [why, Masks.label(pick)], "danger")
	update_fov()
	return pick


func _maybe_surface_venefica_naming() -> bool:
	if player == null or not player.has_trait("mask_stances"):
		return false
	if not player.all_three_masks_worn() or bool(player.flags.get("venefica_named_seen", false)):
		return false
	player.flags["venefica_named_seen"] = true
	player.unlock_venefica(false)
	log_msg("A whisper carries across the stone — 'Venefica.' All three Masks answer to one name; Lux Venefica stirs within you (m).", "lore")
	return true


func player_switch_mask(mask_id: String) -> bool:
	if state != State.PLAYING or not player.has_trait("mask_stances") or not Masks.is_valid(mask_id):
		return false
	_rec_start("mask", [mask_id])
	if player.mask == mask_id:
		_rec_cancel()
		return false
	if mask_id != "bare_face" and player.mask_seized_turns() > 0:
		log_msg("Your Mask is still seized (%d turns remaining). Wear Bare Face to cool off." % player.mask_seized_turns(), "info")
		_rec_cancel()
		return false
	if mask_id == Masks.UNION_ID:
		var reason := can_unify_venefica()
		if reason != "":
			log_msg(reason, "info")
			_rec_cancel()
			return false
		player.mask = Masks.UNION_ID
		player.set_mask_seized_turns(0)
		log_msg("Nyx, Eris, and Lilith converge: you stand unified as Lux Venefica.", "good")
	else:
		player.mask = mask_id
		if mask_id == "bare_face":
			player.mask_risk = maxi(0, player.mask_risk - 2)
			if player.mask_seized_turns() > 0:
				player.set_mask_seized_turns(maxi(0, player.mask_seized_turns() - 2))
			log_msg("You drop the Mask and wear your Bare Face.", "info")
		else:
			var all_three := player.record_mask_worn(mask_id)
			log_msg("You put on %s." % Masks.label(mask_id), "good")
			if all_three:
				if not player.is_venefica_unlocked():
					player.unlock_venefica(false)
					log_msg("All three Masks have answered: Lux Venefica can now be unified (m).", "good")
				_maybe_surface_venefica_naming()
	player.resource = mini(player.resource, player.max_resource())
	_emit_event("mask_switch", {"pos": player.pos, "mask": player.mask})
	update_fov()
	var cost := COST_WAIT / 2 if player.talent_rank("quick_shift") > 0 else COST_WAIT
	return _finish_player_action(cost)


func player_spend_stat(attr: String) -> bool:
	if state != State.PLAYING or player.stat_points <= 0 or not ContentSchema.ATTRIBUTES.has(attr):
		return false
	player.base[attr] = int(player.base.get(attr, 0)) + 1
	player.stat_points -= 1
	if attr == "might":
		player.hp = mini(player.stat("max_hp"), player.hp + 2)
	player.resource = mini(player.max_resource(), player.resource + 2)
	log_msg("Your %s rises to %d." % [attr.capitalize(), player.stat(attr)], "good")
	_rec_now("spend_stat", [attr])
	return true


func can_learn_talent(tid: String) -> String:
	if state != State.PLAYING:
		return "Run has ended."
	if not db.has("talents", tid):
		return "Unknown talent."
	var td := db.get_def("talents", tid)
	if String(td["class_id"]) != player.class_id:
		return "Not your calling."
	if player.talent_points <= 0:
		return "No talent points."
	var rank := player.talent_rank(tid)
	if rank >= int(td["max_rank"]):
		return "Already mastered."
	if int(td["tier"]) >= 3 and player.level < 6:
		return "Requires level 6."
	if int(td["tier"]) >= 2 and player.level < 3:
		return "Requires level 3."
	var prereq := String(td.get("prereq", ""))
	if prereq != "" and player.talent_rank(prereq) <= 0:
		return "Requires %s." % db.get_def("talents", prereq)["name"]
	return ""


func player_learn_talent(tid: String) -> bool:
	var reason := can_learn_talent(tid)
	if reason != "":
		log_msg(reason, "info")
		return false
	player.talents[tid] = player.talent_rank(tid) + 1
	player.talent_points -= 1
	_tel("talent_learned", tid)
	update_fov()
	var td := db.get_def("talents", tid)
	log_msg("Learned %s (rank %d/%d)." % [td["name"], player.talent_rank(tid), int(td["max_rank"])], "good")
	_rec_now("learn_talent", [tid])
	return true


func nearest_visible_hostile(max_range: int = 99) -> Actor:
	var m := current_floor()
	var best: Actor = null
	var best_d := 1 << 30
	for a in m.actors:
		if not a.is_player and a.is_alive() and m.is_visible(a.pos):
			var d := Grid.chebyshev(player.pos, a.pos)
			if d <= max_range and d < best_d:
				best = a
				best_d = d
	return best


func learned_active_talents() -> Array[String]:
	var out: Array[String] = []
	for tid in db.ids("talents"):
		if player.talent_rank(tid) > 0 and String(db.get_def("talents", tid)["kind"]) == "active":
			out.append(tid)
	return out


func player_use_talent(tid: String, target_pos: Vector2i = Vector2i(-1, -1)) -> bool:
	if state != State.PLAYING or not db.has("talents", tid):
		return false
	if target_pos.x >= 0:
		_rec_start("talent", [tid, target_pos.x, target_pos.y])
	else:
		_rec_start("talent", [tid])
	var td := db.get_def("talents", tid)
	if String(td["kind"]) != "active" or player.talent_rank(tid) <= 0:
		_rec_cancel()
		return false
	var cd := player.cooldown(tid)
	if cd > 0:
		log_msg("%s is on cooldown (%d turns)." % [td["name"], cd], "info")
		_rec_cancel()
		return false
	var cost := int(td.get("cost", 0))
	if player.resource < cost:
		log_msg("Not enough %s for %s." % [player.resource_label().to_lower(), td["name"]], "danger")
		_rec_cancel()
		return false
	var eff_name := String(td.get("effect", tid))
	var rng_max := int(td.get("range", 0))
	if rng_max > 0 and player.has_trait("steady_aim") and eff_name in ["piercing_bolt", "barbed_quarrel", "beacon_shot", "execution_bolt", "twin_quarrel", "crippling_shot"]:
		rng_max += 1
	var targeting := String(td.get("targeting", "enemy" if rng_max > 0 else "self"))
	var target: Actor = null
	if targeting == "enemy" and rng_max > 0:
		var tpos := _resolve_target_pos(target_pos, rng_max, false)
		if tpos.x >= 0 and Grid.chebyshev(player.pos, tpos) <= rng_max and current_floor().is_visible(tpos):
			var a := current_floor().actor_at(tpos)
			if a != null and not a.is_player and a.is_alive():
				target = a
		if target == null:
			log_msg("No target in range for %s." % td["name"], "info")
			_rec_cancel()
			return false
	_tel("talent_used", tid)
	if telemetry != null:
		telemetry.on_action(self, "talent")
	var action_cost := _run_talent_effect(eff_name, td, target, target_pos)
	if action_cost < 0:
		_rec_cancel()
		return false
	# Conduct (T1.5): a talent is never a basic melee attack.
	conduct_melee_only = false
	player.resource -= cost
	var max_cd := int(td.get("cooldown", 0))
	if max_cd > 0:
		player.cooldowns[tid] = max_cd
	if player.has_trait("chain_binder") and eff_name in ["hex_sigil", "chain_shackle", "unmake_record", "crippling_shot", "warden_challenge", "alchemical_bomb", "frost_tincture", "pinning_volley", "sunder_strike", "unmaking_chorus", "radiant_rebuke", "arterial_cut", "defiant_decree", "warden_bash", "bulwark_slam", "piercing_bolt", "barbed_quarrel", "beacon_shot", "thermal_catalysis"]:
		subjugation = maxi(0, subjugation - 1)
	return _finish_player_action(action_cost)


func _run_talent_effect(eff: String, td: Dictionary, target: Actor, target_pos: Vector2i = Vector2i(-1, -1)) -> int:
	var m := current_floor()
	var will_v := maxi(0, player.stat("will"))
	var might_v := maxi(0, player.stat("might"))
	var cambion_bonus := 2 if (player.has_trait("infernal_blood") and apotheosis >= 2) else (1 if (player.has_trait("infernal_blood") and apotheosis > 0) else 0)
	var dtype := String(td.get("damage_type", "physical"))
	match eff:
		"sunder_strike":
			var r := Combat.resolve(player, target, rng)
			target.awake = true
			_remember_player(target)
			if r["hit"]:
				var dmg := int(r["damage"]) + 2
				log_msg("You sunder the %s for %d!" % [target.name, dmg], "combat")
				apply_damage(target, dmg, player.name, String(r["type"]))
				if target.is_alive():
					apply_status(target, "sundered")
			else:
				player_missed_once = true
				log_msg("Your sunder misses the %s%s." % [target.name, _miss_suffix(r)], "combat")
			return COST_ATTACK
		"iron_cleave":
			var foes: Array[Actor] = []
			for d in Grid.DIRS_8:
				var a := m.actor_at(player.pos + d)
				if a != null and not a.is_player and a.is_alive() and m.can_step(player.pos, a.pos):
					foes.append(a)
			if foes.is_empty():
				log_msg("No adjacent foes to cleave.", "info")
				return -1
			for a in foes:
				_attack(player, a)
			return COST_ATTACK
		"vanguard_charge":
			if player.has_status("pinned"):
				log_msg("You cannot charge while shackled in place.", "danger")
				return -1
			if not Grid.is_adjacent(player.pos, target.pos):
				var spot := _adjacent_free(m, target.pos)
				if spot == target.pos or not m.is_walkable(spot) or m.actor_at(spot) != null:
					log_msg("No path to charge the %s." % target.name, "info")
					return -1
				player.pos = spot
			var r := Combat.resolve(player, target, rng)
			target.awake = true
			_remember_player(target)
			if r["hit"]:
				var dmg := int(r["damage"]) + 2
				log_msg("You charge into the %s for %d!" % [target.name, dmg], "combat")
				apply_damage(target, dmg, player.name, String(r["type"]))
				if target.is_alive():
					var pdir := Grid.sign_vec(target.pos - player.pos)
					var push_to := target.pos + pdir
					if m.can_step(target.pos, push_to) and m.actor_at(push_to) == null:
						target.pos = push_to
						_on_actor_enter_tile(target, push_to)
					elif not m.is_walkable(push_to):
						var slam := Combat.mitigate(3, target, "physical")
						log_msg("You slam the %s into the stone (+%d)!" % [target.name, int(slam["damage"])], "combat")
						apply_damage(target, int(slam["damage"]), player.name, "physical")
						if target.is_alive():
							apply_status(target, "sundered")
			else:
				player_missed_once = true
				log_msg("Your charge misses the %s%s." % [target.name, _miss_suffix(r)], "combat")
			update_fov()
			return COST_ATTACK
		"shield_brace":
			apply_status(player, "braced")
			if String(td.get("id", "")) == "iron_posture":
				player.resource = mini(player.max_resource(), player.resource + 4)
			log_msg("You brace behind your guard.", "good")
			return COST_WAIT
		"unyielding_march":
			var heal := 6 + might_v
			player.hp = mini(player.stat("max_hp"), player.hp + heal)
			apply_status(player, "braced")
			log_msg("You march unbroken, mending %d health." % heal, "good")
			return COST_WAIT
		"break_the_chain":
			for sid in ["isolation", "perception_fog", "bleeding", "pinned"]:
				_remove_status(player, sid)
			unbind_curses(true)
			subjugation = 0
			_remove_status(player, "entangled")
			apply_status(player, "apostate_focus")
			update_fov()
			log_msg("You shatter the chains upon you.", "good")
			return COST_WAIT
		"defiant_decree":
			var base_d := 4 + might_v / 2 + cambion_bonus
			var hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= 3:
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(base_d, a, dtype)
					apply_damage(a, int(mit["damage"]), player.name, dtype)
					if a.is_alive():
						apply_status(a, "sundered")
					hits += 1
			if hits == 0:
				return -1
			log_msg("Your decree strikes %d foe%s (%s)!" % [hits, "" if hits == 1 else "s", dtype], "combat")
			return COST_ATTACK
		"veil_step":
			var max_r := int(td.get("range", 4))
			var dest := target_pos if target_pos.x >= 0 else _best_blink_tile(m, max_r)
			if dest.x < 0 or dest == player.pos or Grid.chebyshev(player.pos, dest) > max_r or not m.is_visible(dest) or not m.is_walkable(dest) or m.actor_at(dest) != null:
				log_msg("No valid open tile in Veil Step range.", "info")
				return -1
			player.pos = dest
			_remove_status(player, "pinned")
			if player.has_trait("mask_stances"):
				player.mask_risk = maxi(0, player.mask_risk - 1)
				if player.mask == "nyx" or player.mask == Masks.UNION_ID:
					apply_status(player, "veiled")
			update_fov()
			log_msg("You slip through the veil.", "good")
			return COST_WAIT
		"sovereign_vent":
			var risk := player.mask_risk
			var vent_type := "fire" if player.mask == "eris" else ("radiant" if player.mask == "lilith" else "void")
			var base_v := 4 + risk / 2 + will_v + cambion_bonus
			var hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= 3:
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(base_v, a, vent_type)
					apply_damage(a, int(mit["damage"]), player.name, vent_type)
					hits += 1
			if hits == 0:
				return -1
			player.mask_risk = 0
			log_msg("You vent %d Mask risk across %d foe%s (%s)!" % [risk, hits, "" if hits == 1 else "s", vent_type], "combat")
			return COST_ATTACK
		"gaze_of_lilith":
			_remove_status(player, "perception_fog")
			update_fov()
			var base_d := 4 if (player.has_trait("mask_stances") and (player.mask == "lilith" or player.mask == Masks.UNION_ID)) else 2
			var mit := Combat.mitigate(base_d + (will_v * 3) / 4 + cambion_bonus, target, dtype)
			var dmg := int(mit["damage"])
			target.awake = true
			_remember_player(target)
			log_msg("The Eye unblinks at the %s for %d (%s)!" % [target.name, dmg, dtype], "combat")
			apply_damage(target, dmg, player.name, dtype)
			return COST_ATTACK
		"unmake_record":
			var base_u := 6 if String(td.get("id", "")) == "null_litany" else 5
			var mit := Combat.mitigate(base_u + will_v + cambion_bonus, target, dtype)
			var dmg := int(mit["damage"])
			target.awake = true
			_remember_player(target)
			log_msg("You unmake the %s's record for %d (%s)!" % [target.name, dmg, dtype], "combat")
			apply_damage(target, dmg, player.name, dtype)
			if target.is_alive():
				apply_status(target, "sundered")
			return COST_ATTACK
		"siphon_surge":
			var mit := Combat.mitigate(3 + will_v + cambion_bonus, target, dtype)
			var dmg := int(mit["damage"])
			target.awake = true
			_remember_player(target)
			apply_damage(target, dmg, player.name, dtype)
			var heal := maxi(1, dmg / 2)
			player.hp = mini(player.stat("max_hp"), player.hp + heal)
			log_msg("You drain %d from the %s, mending %d." % [dmg, target.name, heal], "good")
			return COST_ATTACK
		"transmute_pain":
			for sid in ["reckoning", "isolation", "dissolution", "exposure", "hexed"]:
				_remove_status(player, sid)
			unbind_curses(true)
			subjugation = maxi(0, subjugation - 3)
			var heal := 6 + will_v
			player.hp = mini(player.stat("max_hp"), player.hp + heal)
			log_msg("You transmute pain into %d health." % heal, "good")
			return COST_WAIT
		"fade_to_ash":
			apply_status(player, "veiled")
			for a in m.actors:
				if not a.is_player and a.is_alive() and Grid.chebyshev(a.pos, player.pos) > 1:
					_forget_player(a)
			log_msg("You slip into ash and vanish from distant eyes.", "good")
			return COST_WAIT
		"shadow_step":
			var spot := _adjacent_free(m, target.pos)
			if spot == target.pos and not Grid.is_adjacent(player.pos, target.pos):
				log_msg("No space beside the %s." % target.name, "info")
				return -1
			var old_pos := player.pos
			if not Grid.is_adjacent(player.pos, target.pos):
				player.pos = spot
			_remove_status(player, "pinned")
			var was_awake := target.awake
			if Grid.chebyshev(old_pos, target.pos) > 1:
				target.awake = false
			_attack(player, target)
			if target.is_alive() and was_awake:
				target.awake = true
			update_fov()
			return COST_ATTACK
		"crippling_shot":
			var max_r := int(td.get("range", 6)) + (1 if player.has_trait("steady_aim") else 0)
			var tr := projectile_trace(player.pos, target.pos, max_r)
			var hit_foe: Actor = tr["hit_actor"]
			if tr["blocked"] and hit_foe == null:
				log_msg("Your line of fire is blocked.", "info")
				return -1
			var foe := hit_foe if hit_foe != null else target
			var w := player.equipped("ranged")
			var wd := w.def(db) if w != null else {}
			var dice := String(wd.get("damage", "1d6"))
			var acc := int(wd.get("accuracy", 2)) + 2 + (w.total_mod(db, "accuracy") if w != null else 0)
			var item_dmg := w.total_mod(db, "damage") if w != null else 0
			var crit_b := int(wd.get("crit", 5))
			var s_dtype := w.effective_damage_type(db) if w != null else "physical"
			var was_awake := foe.awake
			var res := Combat.resolve_ranged(player, foe, Grid.chebyshev(player.pos, foe.pos), dice, acc, crit_b, s_dtype, rng, item_dmg)
			foe.awake = true
			_remember_player(foe)
			if not res["hit"]:
				player_missed_once = true
				log_msg("Your crippling shot misses the %s%s." % [foe.name, _miss_suffix(res)], "combat")
				return COST_ATTACK
			var dmg := int(res["damage"]) + 2
			log_msg("Crippling Shot strikes the %s for %d%s!" % [foe.name, dmg, _combat_note(res)], "combat")
			apply_damage(foe, dmg, player.name, s_dtype)
			if foe.is_alive():
				apply_status(foe, "chilled" if was_awake else "pinned")
				var w_st := w.effective_status(db) if w != null else ""
				if w_st != "" and foe.is_alive():
					apply_status(foe, w_st)
			return COST_ATTACK
		"arterial_cut":
			_attack(player, target)
			if target.is_alive():
				apply_status(target, "bleeding")
				log_msg("The %s bleeds freely." % target.name, "combat")
			return COST_ATTACK
		"coup_de_grace":
			var dice := player.damage_dice()
			var raw := Dice.roll(dice, rng) + Dice.roll(dice, rng) + player.stat("damage_bonus")
			if target.has_status("bleeding") or target.has_status("sundered"):
				raw += 4
			var pierce := 1 if player.has_trait("infernal_blood") else 0
			var c_dtype := player.melee_damage_type()
			var mit := Combat.mitigate(raw, target, c_dtype, pierce)
			var dmg := int(mit["damage"])
			target.awake = true
			_remember_player(target)
			log_msg("Coup de Grace! You strike the %s for %d!" % [target.name, dmg], "combat")
			apply_damage(target, dmg, player.name, c_dtype)
			return COST_ATTACK
		"backstep":
			if player.has_status("pinned"):
				log_msg("You cannot leap while pinned in place.", "danger")
				return -1
			var foe := nearest_visible_hostile(1)
			if foe == null:
				apply_status(player, "veiled")
				for s in player.statuses:
					if s["id"] == "veiled":
						s["turns"] = mini(int(s["turns"]), 2)
				log_msg("You tumble backward into shadow.", "good")
				return COST_WAIT
			var step_dir := Grid.sign_vec(player.pos - foe.pos)
			var moved := false
			for _s in 2:
				var next := player.pos + step_dir
				if m.can_step(player.pos, next) and m.actor_at(next) == null:
					player.pos = next
					moved = true
				else:
					break
			if not moved:
				var best := player.pos
				var best_d := 1
				for d in Grid.DIRS_8:
					var q := player.pos + d
					if m.can_step(player.pos, q) and m.actor_at(q) == null:
						var dist_f := Grid.chebyshev(q, foe.pos)
						if dist_f > best_d:
							best_d = dist_f
							best = q
				player.pos = best
			apply_status(player, "veiled")
			for s in player.statuses:
				if s["id"] == "veiled":
					s["turns"] = mini(int(s["turns"]), 2)
			update_fov()
			log_msg("You vault back out of reach.", "good")
			return COST_WAIT
		"flurry":
			_attack(player, target)
			if target.is_alive():
				_attack(player, target)
			return COST_ATTACK
		"warden_bash":
			var r := Combat.resolve(player, target, rng)
			target.awake = true
			_remember_player(target)
			if r["hit"]:
				var dmg := int(r["damage"]) + 2
				log_msg("Bastion Bash strikes the %s for %d!" % [target.name, dmg], "combat")
				apply_damage(target, dmg, player.name, String(r["type"]))
				if target.is_alive():
					apply_status(target, "sundered")
					var push_to := target.pos + Grid.sign_vec(target.pos - player.pos)
					if m.can_step(target.pos, push_to) and m.actor_at(push_to) == null:
						target.pos = push_to
						_on_actor_enter_tile(target, push_to)
			else:
				player_missed_once = true
				log_msg("Your bash misses the %s%s." % [target.name, _miss_suffix(r)], "combat")
			return COST_ATTACK
		"threshold_hold":
			_remove_status(player, "pinned")
			_remove_status(player, "bleeding")
			apply_status(player, "braced")
			log_msg("You anchor the threshold and shake free of shackles.", "good")
			return COST_WAIT
		"bulwark_slam":
			var dice := player.damage_dice()
			var raw := Dice.roll(dice, rng) + 4 + player.stat("defense") + player.stat("damage_bonus")
			var b_dtype := player.melee_damage_type()
			var mit := Combat.mitigate(raw, target, b_dtype, 1 if player.has_trait("infernal_blood") else 0)
			target.awake = true
			_remember_player(target)
			log_msg("Threshold Slam crushes the %s for %d!" % [target.name, int(mit["damage"])], "combat")
			apply_damage(target, int(mit["damage"]), player.name, b_dtype)
			if target.is_alive():
				apply_status(target, "sundered")
			return COST_ATTACK
		"warden_challenge":
			var pull_to := target.pos + Grid.sign_vec(player.pos - target.pos)
			if m.can_step(target.pos, pull_to) and m.actor_at(pull_to) == null and pull_to != player.pos:
				target.pos = pull_to
				_on_actor_enter_tile(target, pull_to)
			target.awake = true
			_remember_player(target)
			if target.is_alive():
				apply_status(target, "sundered")
			log_msg("You haul the %s forward and break their guard!" % target.name, "combat")
			return COST_ATTACK
		"piercing_bolt", "barbed_quarrel", "beacon_shot", "execution_bolt":
			var max_r := int(td.get("range", 6)) + (1 if player.has_trait("steady_aim") else 0)
			var tr := projectile_trace(player.pos, target.pos, max_r)
			var foe: Actor = tr["hit_actor"] if tr["hit_actor"] != null else target
			if tr["blocked"] and tr["hit_actor"] == null:
				log_msg("Your line of fire is blocked.", "info")
				return -1
			var w := player.equipped("ranged")
			var wd := w.def(db) if w != null else {}
			var dice := String(wd.get("damage", "1d6"))
			var acc := int(wd.get("accuracy", 1)) + 2 + (w.total_mod(db, "accuracy") if w != null else 0)
			var item_dmg := w.total_mod(db, "damage") if w != null else 0
			var crit_b := int(wd.get("crit", 5)) + (100 if eff == "execution_bolt" else 0)
			var s_dtype := dtype if eff == "beacon_shot" else (w.effective_damage_type(db) if w != null else "physical")
			var pierce_b := foe.stat("defense") if eff == "piercing_bolt" else 0
			var res := Combat.resolve_ranged(player, foe, Grid.chebyshev(player.pos, foe.pos), dice, acc, crit_b, s_dtype, rng, item_dmg, pierce_b, eff == "execution_bolt")
			foe.awake = true
			_remember_player(foe)
			if not res["hit"]:
				player_missed_once = true
				log_msg("%s misses the %s%s." % [td["name"], foe.name, _miss_suffix(res)], "combat")
				return COST_ATTACK
			var dmg := int(res["damage"])
			if eff == "barbed_quarrel":
				dmg += 2
			elif eff == "execution_bolt" and (foe.has_status("bleeding") or foe.has_status("sundered") or foe.has_status("chilled")):
				dmg += 4
			log_msg("%s strikes the %s for %d%s!" % [td["name"], foe.name, dmg, _combat_note(res)], "combat")
			apply_damage(foe, dmg, player.name, s_dtype)
			if foe.is_alive():
				var st_map := {"piercing_bolt": "sundered", "barbed_quarrel": "bleeding", "beacon_shot": "exposure"}
				if st_map.has(eff):
					apply_status(foe, String(st_map[eff]))
				var w_st := w.effective_status(db) if w != null else ""
				if w_st != "" and foe.is_alive():
					apply_status(foe, w_st)
			return COST_ATTACK
		"twin_quarrel":
			var w := player.equipped("ranged")
			var wd := w.def(db) if w != null else {}
			var dice := String(wd.get("damage", "1d6"))
			var acc := int(wd.get("accuracy", 1)) + (w.total_mod(db, "accuracy") if w != null else 0)
			var item_dmg := w.total_mod(db, "damage") if w != null else 0
			var s_dtype := w.effective_damage_type(db) if w != null else "physical"
			var w_st := w.effective_status(db) if w != null else ""
			for _shot in 2:
				if not target.is_alive():
					break
				var res := Combat.resolve_ranged(player, target, Grid.chebyshev(player.pos, target.pos), dice, acc, int(wd.get("crit", 0)), s_dtype, rng, item_dmg)
				target.awake = true
				_remember_player(target)
				if res["hit"]:
					var dmg := int(res["damage"])
					log_msg("Twin Quarrel hits the %s for %d%s." % [target.name, dmg, _combat_note(res)], "combat")
					apply_damage(target, dmg, player.name, s_dtype)
					if w_st != "" and target.is_alive():
						apply_status(target, w_st)
				else:
					player_missed_once = true
					log_msg("Twin Quarrel misses the %s%s." % [target.name, _miss_suffix(res)], "combat")
			return COST_ATTACK
		"pinning_volley":
			var hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= int(td.get("range", 5)):
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(Dice.roll("1d6", rng) + maxi(0, player.stat("agility") / 2), a, "physical")
					apply_damage(a, int(mit["damage"]), player.name, "physical")
					if a.is_alive():
						apply_status(a, "chilled")
					hits += 1
			if hits == 0:
				return -1
			log_msg("Suppression Volley strikes %d foe%s!" % [hits, "" if hits == 1 else "s"], "combat")
			return COST_ATTACK
		"hex_sigil", "radiant_rebuke", "chain_shackle":
			var is_solar := String(td.get("id", "")) == "solar_distillate"
			var base_d := (6 if is_solar else (5 if eff == "radiant_rebuke" else (2 if eff == "hex_sigil" else 3))) + (will_v * 3) / 4 + cambion_bonus
			var mit := Combat.mitigate(base_d, target, dtype)
			var dmg := int(mit["damage"])
			target.awake = true
			_remember_player(target)
			log_msg("%s strikes the %s for %d (%s)!" % [td["name"], target.name, dmg, dtype], "combat")
			apply_damage(target, dmg, player.name, dtype)
			if target.is_alive():
				var st_id := "hexed" if (is_solar or eff == "hex_sigil") else ("exposure" if eff == "radiant_rebuke" else "pinned")
				apply_status(target, st_id)
			return COST_ATTACK
		"summon_ward_sigil":
			var existing := m.feature_at(player.pos)
			if not existing.is_empty():
				log_msg("Something already occupies this tile.", "info")
				return -1
			m.features.append({"kind": "ward_sigil", "sub": "ophite", "x": player.pos.x, "y": player.pos.y, "revealed": true, "used": false, "turns": 8})
			log_msg("You inscribe a humming Ophite Ward-Sigil underfoot.", "good")
			return COST_WAIT
		"place_snare":
			var existing := m.feature_at(player.pos)
			if not existing.is_empty():
				log_msg("Something already occupies this tile.", "info")
				return -1
			m.features.append({"kind": "trap", "sub": "snare", "x": player.pos.x, "y": player.pos.y, "revealed": true, "used": false})
			log_msg("You set an unrecorded Ophite snare underfoot.", "good")
			return COST_WAIT
		"unmaking_chorus", "thermal_catalysis":
			var base_a := (5 if eff == "thermal_catalysis" else 4) + will_v + cambion_bonus
			var hits := 0
			for a in visible_hostiles():
				if Grid.chebyshev(player.pos, a.pos) <= int(td.get("range", 3)):
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(base_a, a, dtype)
					apply_damage(a, int(mit["damage"]), player.name, dtype)
					if a.is_alive():
						apply_status(a, "sundered")
					hits += 1
			if hits == 0:
				return -1
			log_msg("%s erupts across %d foe%s!" % [td["name"], hits, "" if hits == 1 else "s"], "combat")
			return COST_ATTACK
		"sanctify_ground":
			if m.get_tile(player.pos) == Tiles.FLOOR:
				m.set_tile(player.pos, Tiles.SANCTUARY_FLOOR)
			var heal := 4 + will_v / 2
			player.hp = mini(player.stat("max_hp"), player.hp + heal)
			log_msg("You consecrate the flagstones and mend %d health." % heal, "good")
			return COST_WAIT
		"alchemical_bomb", "frost_tincture":
			var blast_dtype := "fire" if eff == "alchemical_bomb" else "cold"
			var blast_st := "burning" if eff == "alchemical_bomb" else "chilled"
			var hits := 0
			for a in m.actors:
				if not a.is_player and a.is_alive() and Grid.chebyshev(target.pos, a.pos) <= 1:
					a.awake = true
					_remember_player(a)
					var mit := Combat.mitigate(4 + will_v + cambion_bonus, a, blast_dtype)
					apply_damage(a, int(mit["damage"]), player.name, blast_dtype)
					if a.is_alive():
						apply_status(a, blast_st)
					hits += 1
			log_msg("%s bursts across %d foe%s (%s)!" % [td["name"], hits, "" if hits == 1 else "s", blast_dtype], "combat")
			return COST_ATTACK
		"volatile_salve":
			for sid in ["bleeding", "burning", "chilled"]:
				_remove_status(player, sid)
			var heal := 6 + will_v
			player.hp = mini(player.stat("max_hp"), player.hp + heal)
			log_msg("Compound Salve mends %d health and steadies your humors." % heal, "good")
			return COST_WAIT
		"philosophers_loan":
			apply_status(player, "false_light")
			for s in player.statuses:
				if s["id"] == "false_light":
					s["turns"] = mini(int(s["turns"]), 8)
			log_msg("Measured Gold brightens your hand without waking the Architect's eye.", "good")
			return COST_WAIT
	return -1


func _finish_player_action(cost: int) -> bool:
	_flush_rec()
	# Conduct (T1.5): health restored by the action that just resolved breaks
	# "no healing". The snapshot is refreshed after the natural regen tick in
	# `_begin_player_turn`, so passive mending never counts against it, and a
	# raised maximum health (gear, boons) is not healing either.
	if conduct_no_healing and player.hp > _hp_before_action and player.stat("max_hp") == _maxhp_before_action:
		conduct_no_healing = false
	turns += 1
	if telemetry != null:
		telemetry.on_turn(self)
	player.next_time = time + player.scaled_cost(cost)
	_run_until_player()
	return true


# ---------------------------------------------------------------- turn loop

func _run_until_player() -> void:
	var guard := 0
	while state == State.PLAYING:
		guard += 1
		if guard > 100000:
			push_error("World: scheduler made no progress")
			return
		var actor := _next_actor()
		time = actor.next_time
		if actor == player:
			_begin_player_turn()
			return
		_tick_statuses(actor)
		if not actor.is_alive():
			continue
		var cost := _monster_turn(actor)
		actor.next_time = time + actor.scaled_cost(cost)


func _next_actor() -> Actor:
	var best: Actor = null
	for a in current_floor().actors:
		if not a.is_alive():
			continue
		if best == null or a.next_time < best.next_time or (a.next_time == best.next_time and a.id < best.id):
			best = a
	return best


## T4.4 Post-death "Witness the Labyrinth" autonomous epilogue.
## Clones this dead World and advances the floor silently for `max_turns` turns
## so burning/bleeding survivors, ticking traps/emitters, and wandering foes
## resolve without ever mutating this World, its RNG, Morgue, or Codex.
func witness_epilogue(max_turns: int = 15) -> PackedStringArray:
	var out: PackedStringArray = []
	if state != State.DEAD or max_turns <= 0 or db == null:
		return out
	var errs: PackedStringArray = []
	var ep := World.from_dict(db, to_dict(), errs)
	if ep == null or not errs.is_empty():
		return out
	var m := ep.current_floor()
	if m == null:
		return out
	m.visible.fill(1)
	var msg_start := ep.messages.size()
	for _t in max_turns:
		ep._tick_delayed_traps()
		var living := m.actors.duplicate()
		var any_monster := false
		for a in living:
			if a == null or a.is_player or not a.is_alive():
				continue
			any_monster = true
			ep._tick_statuses(a)
			if not a.is_alive():
				continue
			if a.awake and not a.has_status("pinned"):
				# Settle awake foes back toward patrol around the fallen exile.
				if ep.rng.chance_pct(35):
					var dirs := Grid.DIRS_8.duplicate()
					ep.rng.shuffle(dirs)
					for d in dirs:
						var np: Vector2i = a.pos + d
						if m.in_bounds(np) and m.can_step(a.pos, np) and m.actor_at(np) == null and np != ep.player.pos:
							a.pos = np
							ep._on_actor_enter_tile(a, np)
							break
		if not any_monster:
			break
	for i in range(msg_start, ep.messages.size()):
		var txt := String(ep.messages[i].get("t", "")).strip_edges()
		if txt != "" and (out.is_empty() or out[out.size() - 1] != txt):
			out.append(txt)
		if out.size() >= 6:
			break
	if out.is_empty():
		out.append("Silence settles over %s." % String(ep.current_floor_def().get("name", "the dark")))
	return out


func _begin_player_turn() -> void:
	_tick_cooldowns()
	_tick_statuses(player)
	_tick_mask()
	_natural_regen()
	_passive_detect()
	_tick_subjugation()
	_tick_wards()
	_update_allegiance()
	_tick_threads()
	Cosmology.advance_if_due(self)
	if Rivals.advance_if_due(self) > 0:
		if Rivals.stamp_trace_on_floor(self, current_floor()):
			log_msg("Cold tallow wax catches the light nearby — a rival passed through.", "lore")
	_tick_delayed_traps()
	update_fov()
	_hp_before_action = player.hp
	_maxhp_before_action = player.stat("max_hp")


## T2.3: Advance armed delayed traps and linked emitters. Damages only actors
## actually standing in the blast tile(s) when the countdown reaches zero.
func _tick_delayed_traps() -> void:
	var m := current_floor()
	if m == null:
		return
	for f in m.features:
		var fkind := String(f.get("kind", ""))
		if (fkind != "trap" and fkind != "emitter") or not bool(f.get("is_ticking", false)):
			continue
		var rem := int(f.get("ticks_remaining", 0)) - 1
		f["ticks_remaining"] = rem
		if rem > 0:
			continue
		f["is_ticking"] = false
		f["used"] = true
		f["revealed"] = true
		var tpos := Vector2i(int(f["x"]), int(f["y"]))
		var sub := String(f.get("sub", "spike" if fkind == "trap" else "cinder"))
		var tdef: Dictionary = Ecology.TRAPS.get(sub, Ecology.TRAPS["spike"])
		var ttype := String(f.get("damage_type", tdef["damage_type"]))
		var tdice := String(f.get("damage", tdef["damage"]))
		var tstatus := String(f.get("status", tdef["status"]))
		var tname := String(f.get("name", tdef["name"]))
		var radius := maxi(0, int(f.get("radius", 0))) if fkind == "emitter" else 0
		_emit_event("emitter_trigger" if fkind == "emitter" else "trap_trigger", {"pos": tpos, "trap": sub})
		var hit_any := false
		for a in m.actors.duplicate():
			if a == null or not a.is_alive():
				continue
			if Grid.chebyshev(a.pos, tpos) > radius:
				continue
			hit_any = true
			var mit := Combat.mitigate(Dice.roll(tdice, rng), a, ttype)
			var dmg := int(mit["damage"])
			if a.is_player:
				log_msg("The %s erupts for %d (%s)!" % [tname, dmg, ttype], "danger")
			elif m.is_visible(a.pos):
				log_msg("The %s strikes the %s for %d (%s)!" % [tname, a.name, dmg, ttype], "combat")
			apply_damage(a, dmg, tname, ttype)
			if a.is_alive() and tstatus != "":
				apply_status(a, tstatus)
		if not hit_any and m.is_visible(tpos):
			log_msg("The %s discharges harmlessly." % tname, "info")


func _tick_wards() -> void:
	if turns <= 0 or state != State.PLAYING:
		return
	var m := current_floor()
	var will_v := maxi(0, player.stat("will"))
	for f in m.features:
		if String(f.get("kind", "")) != "ward_sigil" or bool(f.get("used", false)):
			continue
		var wp := Vector2i(int(f["x"]), int(f["y"]))
		var struck := false
		for a in m.actors:
			if not a.is_player and a.is_alive() and Grid.chebyshev(wp, a.pos) <= 1:
				var raw := Dice.roll("1d5", rng) + will_v / 2
				var mit := Combat.mitigate(raw, a, "void")
				log_msg("The Ophite Ward-Sigil strikes the %s for %d (void)!" % [a.name, int(mit["damage"])], "combat")
				apply_damage(a, int(mit["damage"]), "Ophite Ward-Sigil", "void")
				struck = true
				break
		var rem := int(f.get("turns", 1)) - 1
		f["turns"] = rem
		if rem <= 0:
			f["used"] = true
			if not struck:
				log_msg("An Ophite Ward-Sigil fades into chalk.", "info")


func _has_keen_sight() -> bool:
	if player.has_trait("liminal_sight"):
		return true
	var amu := player.equipped("amulet")
	if amu != null and amu.template_id == "eye_of_lilith":
		return true
	if player.has_status("confessors_clarity") or player.has_status("lamp_vigil"):
		return true
	return player.has_trait("mask_stances") and (player.mask == "lilith" or player.mask == Masks.UNION_ID)


func _passive_detect() -> void:
	var m := current_floor()
	var auto := _has_keen_sight()
	var pct := 100 if auto else clampi(20 + player.stat("sight") * 5, 15, 85)
	for f in m.features:
		if bool(f.get("revealed", false)):
			continue
		var fp := Vector2i(int(f["x"]), int(f["y"]))
		if Grid.chebyshev(player.pos, fp) <= 2 and rng.chance_pct(pct):
			f["revealed"] = true
			log_msg("You spot a %s!" % Ecology.label(f), "info")


func chain_limit() -> int:
	return SUBJUGATION_LIMIT + (2 if way_return - way_serpent >= 2 else 0) + (1 if player.has_trait("ledger_forged") else 0) + ItemSets.subjugation_cap_bonus(player, db)


## A chain lands on the player: apply its status, then advance the Subjugation clock.
## Masks, Relics, False Light, Apotheosis and the Two Ways all bend the clock.
func _chain_hit(sid: String) -> void:
	if sid == "perception_fog" and player.has_trait("liminal_sight"):
		log_msg("Your veil-touched sight ignores the narrowing fog.", "good")
		return
	if sid == "perception_fog" and player.has_trait("mask_stances") and (player.mask == "lilith" or player.mask == Masks.UNION_ID):
		log_msg("Lilith's Eye sees through the narrowing litany.", "good")
		return
	if player.has_status("halo_aegis"):
		log_msg("The Broken Halo turns the chain aside.", "good")
		return
	if sid == "false_light" and (player.has_status("false_light") or player.has_status("reckoning")):
		return
	_tel("chain_hit", sid)
	apply_status(player, sid)
	if player.has_trait("penance_vigor"):
		player.resource = mini(player.max_resource(), player.resource + 2)
		player.hp = mini(player.stat("max_hp"), player.hp + 1)
	if player.has_trait("mask_stances") and player.mask == Masks.UNION_ID and sid in ["isolation", "dread", "exposure", "debility", "degradation", "demanded", "pinned", "perception_fog"]:
		fracture_venefica(sid, "bondage: " + sid)
	if player.has_status("entangled"):
		return
	var gain := 1
	if apotheosis >= 4 and apotheosis < APOTHEOSIS_THRESHOLD:
		gain += 1
	if player.has_status("false_light"):
		gain -= 1
	if player.has_status("reckoning"):
		gain += 1
	if player.has_trait("mask_stances") and (player.mask == "nyx" or player.mask == Masks.UNION_ID):
		gain -= 1
	if current_floor().get_tile(player.pos) == Tiles.SANCTUARY_FLOOR:
		gain -= 1
	if gain <= 0:
		return
	subjugation += gain
	_emit_event("subjugation", {"pos": player.pos, "value": subjugation, "limit": chain_limit()})
	if subjugation >= chain_limit():
		_entangle()


func _entangle() -> void:
	subjugation = chain_limit() / 2
	if player.has_status("crown_decree"):
		log_msg("The Severed Crown refuses the chain's last link.", "good")
		return
	_tel("entangled", "depth%d" % depth)
	_emit_event("entangled", {"pos": player.pos, "depth": depth})
	apply_status(player, "entangled")
	log_msg("The chains close: you are Entangled.", "danger")
	if player.has_trait("mask_stances") and player.mask == Masks.UNION_ID:
		fracture_venefica("entangled", "Entanglement")


func _tick_subjugation() -> void:
	if turns <= 0 or subjugation <= 0 or turns % 10 != 0:
		return
	if player.has_trait("mask_stances") and player.mask == "eris":
		return
	subjugation -= 1


## Keeps allegiance, apotheosis and contract statuses in step with the run.
func _update_allegiance() -> void:
	var lean := way_return - way_serpent
	var want := "return_oriented" if lean >= 2 else ("serpents_seam" if lean <= -2 else "")
	for sid in ["return_oriented", "serpents_seam"]:
		if sid != want:
			_remove_status(player, sid)
	if want != "":
		apply_status(player, want)
	if apotheosis >= 4:
		apply_status(player, "sovereign_mark")
	else:
		_remove_status(player, "sovereign_mark")
	if contract != "" and db.has("contracts", contract):
		apply_status(player, String(db.get_def("contracts", contract)["boon_status"]))


func _grant_permanent(mods: Dictionary) -> void:
	for k in mods:
		var key := "bonus_damage" if String(k) == "damage" else String(k)
		player.base[key] = int(player.base.get(key, 0)) + int(mods[k])
	if int(mods.get("max_hp", 0)) > 0:
		player.hp = mini(player.stat("max_hp"), player.hp + int(mods["max_hp"]))


func player_sign_contract(cid: String) -> bool:
	if state != State.PLAYING or not db.has("contracts", cid):
		return false
	if contract != "":
		log_msg("You are already bound by a contract.", "info")
		return false
	if contract_log.has(cid):
		log_msg("That rite has already been decided.", "info")
		return false
	var cd := db.get_def("contracts", cid)
	contract = cid
	contract_progress = 0
	_tel("contract_signed", cid)
	_emit_event("contract_sign", {"contract": cid, "pos": player.pos})
	apotheosis = maxi(0, apotheosis + int(cd.get("apotheosis", 0)))
	log_msg("You sign %s. Oath: %s" % [cd["name"], cd["oath_text"]], "lore")
	if player.has_trait("mask_stances") and player.mask == Masks.UNION_ID:
		fracture_venefica("contract", "binding contract")
	_thread_event("contract", cid)
	_rec_now("sign_contract", [cid])
	return true


func _contract_event(ev: String) -> void:
	if contract == "" or not db.has("contracts", contract):
		return
	var breach := false
	match String(db.get_def("contracts", contract)["oath"]):
		"no_healing_items":
			breach = ev == "heal_item"
		"light_pack":
			breach = ev == "descend" and player.inventory.size() > 6
		"no_return_rites":
			breach = ev == "gate:given_back" or ev == "cleanse"
		"no_by_name":
			breach = ev == "gate:by_name" or ev == "gate:given_back"
	if breach:
		_breach_contract("You break your oath.")
	elif ev == "descend":
		_advance_contract()


func _advance_contract() -> void:
	if contract == "" or not db.has("contracts", contract):
		return
	var signed_cid := contract
	contract_progress += 1
	var cd := db.get_def("contracts", contract)
	if contract_progress >= int(cd["floors"]):
		_grant_permanent(cd["reward_mods"])
		if String(cd["way"]) == "serpent":
			way_serpent += 1
		else:
			way_return += 1
		contract_log[contract] = "fulfilled"
		_tel("contract_fulfilled", contract)
		_remove_status(player, String(cd["boon_status"]))
		log_msg("%s is fulfilled; its reward stays with you." % cd["name"], "lore")
		contract = ""
		contract_progress = 0
	else:
		log_msg("%s: the oath holds (%d/%d)." % [cd["name"], contract_progress, int(cd["floors"])], "info")
	_thread_event("attest_contract", signed_cid)


# ---------------------------------------------------------------- T3.2 covenants, T4.1 echoes & T4.3 desperation

func _sync_player_covenants() -> void:
	if player == null:
		return
	var act: Array = covenants_state.get("active", [])
	if act.is_empty():
		player.flags.erase("covenants")
	else:
		player.flags["covenants"] = act.duplicate()


## T3.2 Swear a conduct-driven patron covenant (one active copy per id).
func player_take_covenant(cid: String) -> bool:
	if state != State.PLAYING or not Covenants.has_def(cid) or cid == "oath_lock":
		return false
	var act: Array = covenants_state["active"]
	var brk: Array = covenants_state["broken"]
	if act.has(cid) or brk.has(cid):
		return false
	act.append(cid)
	_sync_player_covenants()
	log_msg("You swear the %s." % Covenants.label(cid), "lore")
	_rec_now("take_covenant", [cid])
	return true


## T3.2 Opt-in curse-lock bargain: locks an equipped item as cursed in exchange
## for the oath_lock covenant's combat/will bonus.
func player_take_curse_bargain(slot: String) -> bool:
	if state != State.PLAYING or not (slot in Actor.SLOTS):
		return false
	var eq := player.equipped(slot)
	if eq == null:
		return false
	var act: Array = covenants_state["active"]
	if act.has("oath_lock"):
		return false
	eq.buc = "cursed"
	eq.identified = true
	act.append("oath_lock")
	_sync_player_covenants()
	log_msg("You seal a Curse-Lock Bargain onto your %s." % item_name(eq), "lore")
	_rec_now("take_curse_bargain", [slot])
	return true


func _check_covenant_taboos(event: String) -> void:
	var act: Array = covenants_state.get("active", [])
	if act.is_empty():
		return
	var brk: Array = covenants_state["broken"]
	var broken_now: Array[String] = []
	for cid in act:
		if Covenants.taboo_of(String(cid)) == event:
			broken_now.append(String(cid))
	if broken_now.is_empty():
		return
	for cid in broken_now:
		act.erase(cid)
		if not brk.has(cid):
			brk.append(cid)
		subjugation = mini(chain_limit(), subjugation + 1)
		log_msg("Taboo broken: %s collapses (+1 Subjugation)." % Covenants.label(cid), "danger")
	_sync_player_covenants()


## T4.1 Opt-in: spawns a depth-capped echo from a local Morgue string if it
## matches `depth`. Graceful no-op on blank/invalid Morgue text.
func spawn_echo_from_morgue(morgue_text: String) -> Actor:
	var info := Echoes.parse_morgue_text(morgue_text)
	if info.is_empty() or int(info.get("depth", 1)) != depth:
		return null
	var m := current_floor()
	if m == null:
		return null
	var spot := _farthest_safe_spot(m)
	if spot.x < 0:
		return null
	var echo := Echoes.build_echo_actor(db, info, depth, next_entity_id, spot)
	if echo == null:
		return null
	next_entity_id += 1
	m.actors.append(echo)
	return echo


## T4.3 Once-per-run oath-burning desperation escape at low HP (<= 35%).
## Breaks active contract (or inflicts a -2 max-HP scar), blinks to the farthest
## safe tile, grants 3 turns of Veiled, and summons the Auditor-Hunter.
func player_burn_oath() -> bool:
	if state != State.PLAYING or oath_burn_used:
		return false
	if player.hp * 100 > player.stat("max_hp") * 35:
		return false
	_rec_start("burn_oath", [])
	var m := current_floor()
	var dest := _farthest_safe_spot(m)
	if dest.x < 0:
		_rec_cancel()
		return false
	oath_burn_used = true
	if contract != "":
		_breach_contract("You burn your vow to escape!")
	else:
		player.base["max_hp"] = maxi(4, int(player.base["max_hp"]) - 2)
		player.hp = mini(player.hp, player.stat("max_hp"))
		log_msg("You sear your own name from the ledger (-2 Max HP scar)!", "danger")
	player.pos = dest
	apply_status(player, "veiled")
	auditor_active = true
	auditor_slain = false
	_ensure_auditor_on_floor(m)
	update_fov()
	return _finish_player_action(COST_MOVE)


func _farthest_safe_spot(m: FloorMap) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d := -1
	for y in m.height:
		for x in m.width:
			var p := Vector2i(x, y)
			if not m.in_bounds(p) or m.get_tile(p) != Tiles.FLOOR or Tiles.is_hazard(m.get_tile(p)):
				continue
			if p == player.pos or m.actor_at(p) != null or not m.feature_at(p).is_empty():
				continue
			var d := Grid.chebyshev(player.pos, p)
			if d > best_d:
				best_d = d
				best = p
	return best


func _ensure_auditor_on_floor(m: FloorMap) -> Actor:
	if m == null:
		return null
	for a in m.actors:
		if a != null and a.is_alive() and a.tags.has("auditor_hunter"):
			return a
	var spot := _farthest_safe_spot(m)
	if spot.x < 0:
		return null
	var base_mon := "iron_auditor" if db.has("monsters", "iron_auditor") else db.ids("monsters")[0]
	var hunter := Actor.new()
	hunter.id = next_entity_id
	next_entity_id += 1
	hunter.template_id = base_mon
	hunter.is_player = false
	hunter.name = "Auditor-Hunter"
	hunter.glyph = "A"
	hunter.color = "#ff4d6d"
	hunter.pos = spot
	hunter.db = db
	hunter.tags = ["auditor_hunter", "dominion"]
	var hp := 14 + depth * 6
	hunter.base = {
		"max_hp": hp,
		"damage": "1d%d+%d" % [4 + depth / 2, maxi(0, depth / 2)],
		"accuracy": depth + 1,
		"evasion": depth,
		"defense": 1 + depth / 2,
		"speed": 105,
		"perception": 12,
	}
	hunter.hp = hp
	hunter.xp_value = 30 + depth * 12
	hunter.awake = true
	m.actors.append(hunter)
	log_msg("Somewhere on this floor, an Auditor-Hunter takes up your scent.", "danger")
	return hunter


func _breach_contract(reason: String) -> void:
	if contract == "" or not db.has("contracts", contract):
		return
	var cd := db.get_def("contracts", contract)
	_remove_status(player, String(cd["boon_status"]))
	apply_status(player, "forsworn")
	apotheosis += 1
	contract_log[contract] = "broken"
	_tel("contract_broken", contract)
	log_msg("%s %s is void; you are Forsworn." % [reason, cd["name"]], "danger")
	contract = ""
	contract_progress = 0


func player_search() -> bool:
	if state != State.PLAYING:
		return false
	_rec_start("search", [])
	var m := current_floor()
	var found := 0
	var disarmed := 0
	for f in m.features:
		var fp := Vector2i(int(f["x"]), int(f["y"]))
		var dist := Grid.chebyshev(player.pos, fp)
		if dist <= 3 and not bool(f.get("revealed", false)):
			f["revealed"] = true
			found += 1
			log_msg("You uncover a %s!" % Ecology.label(f), "good")
		if f.get("kind", "") == "trap" and bool(f.get("revealed", false)) and not bool(f.get("used", false)) and dist <= 1:
			f["used"] = true
			disarmed += 1
			log_msg("You disarm the %s (+5 XP)." % Ecology.label(f), "good")
			gain_xp(5)
	if found == 0 and disarmed == 0:
		log_msg("You search the stonework and find nothing new.", "info")
	return _finish_player_action(COST_WAIT)


func _open_secret_door(pos: Vector2i) -> void:
	var m := current_floor()
	var f := m.feature_at(pos)
	if f.is_empty():
		return
	f["revealed"] = true
	f["used"] = true
	m.set_tile(pos, Tiles.FLOOR)
	_player_dist_pos = Vector2i(-99999, -99999)
	_emit_event("door_open", {"pos": pos, "kind": "secret_door"})
	update_fov()
	var table: Array = current_floor_def().get("item_table", [])
	if not table.is_empty():
		var loot := _new_item(rng.pick_weighted(table))
		Affixes.roll_equipment(loot, db, depth, rng, true)
		loot.pos = pos
		m.items.append(loot)
		log_msg("The secret stonework slides aside, revealing a %s!" % item_name(loot), "good")
	else:
		log_msg("The secret stonework slides aside.", "good")


func _on_actor_enter_tile(actor: Actor, pos: Vector2i) -> void:
	if not actor.is_alive():
		return
	var m := current_floor()
	var t := m.get_tile(pos)
	if t == Tiles.WATER_SHALLOW and actor.has_status("burning"):
		_remove_status(actor, "burning")
		if actor.is_player:
			log_msg("The shallow water douses the flames.", "good")
		elif m.is_visible(pos):
			log_msg("The shallow water douses the %s's flames." % actor.name, "info")
	elif t == Tiles.IRON_GRATE and actor.is_player:
		var alerted := 0
		for a in m.actors:
			if not a.is_player and a.is_alive() and not a.awake and Grid.chebyshev(pos, a.pos) <= 5:
				a.awake = true
				_remember_player(a)
				alerted += 1
		if alerted > 0:
			log_msg("The iron grate clangs underfoot, alerting nearby foes!", "danger")
	if Tiles.is_hazard(t):
		if t == Tiles.ASH_EMBER and actor.is_player and actor.has_trait("cinder_born"):
			pass
		else:
			var h: Dictionary = Ecology.HAZARDS[t]
			var htype := String(h["damage_type"])
			var mit := Combat.mitigate(2, actor, htype)
			var dmg := int(mit["damage"])
			if actor.is_player:
				log_msg("The %s sears you for %d (%s)." % [h["name"], dmg, htype], "danger")
			elif m.is_visible(pos):
				log_msg("The %s sears the %s for %d (%s)." % [h["name"], actor.name, dmg, htype], "combat")
			apply_damage(actor, dmg, String(h["name"]), htype)
			if actor.is_alive() and rng.chance_pct(45):
				apply_status(actor, String(h["status"]))
	if not actor.is_alive():
		return
	var f := m.feature_at(pos)
	if f.get("kind", "") == "trap" and not bool(f.get("used", false)) and not (actor.is_player and String(f.get("sub", "")) == "snare"):
		var sub := String(f.get("sub", "spike"))
		var tdef: Dictionary = Ecology.TRAPS.get(sub, Ecology.TRAPS["spike"])
		var delayed := int(f.get("delayed_turns", 0))
		f["revealed"] = true
		f["used"] = true
		if delayed > 0:
			# T2.3 pressure-plate / delayed trap: arm countdown and any linked emitters.
			var link_id := String(f.get("link_id", ""))
			if link_id != "":
				for ef in m.features:
					if String(ef.get("kind", "")) == "emitter" and String(ef.get("link_id", "")) == link_id and not bool(ef.get("used", false)):
						var edelay := maxi(1, int(ef.get("delayed_turns", delayed)))
						ef["revealed"] = true
						ef["is_ticking"] = true
						ef["ticks_remaining"] = edelay
						_emit_event("emitter_armed", {"pos": Vector2i(int(ef["x"]), int(ef["y"])), "turns": edelay})
			if link_id == "" or bool(f.get("self_fire", false)):
				f["is_ticking"] = true
				f["ticks_remaining"] = delayed
			_emit_event("trap_set", {"pos": pos, "trap": sub, "turns": delayed})
			if actor.is_player or m.is_visible(pos):
				log_msg("A %s clicks — %d turn(s) until it springs!" % [String(tdef["name"]), delayed], "info")
		else:
			_emit_event("trap_trigger", {"pos": pos, "trap": sub})
			var ttype := String(tdef["damage_type"])
			var mit := Combat.mitigate(Dice.roll(String(tdef["damage"]), rng), actor, ttype)
			var dmg := int(mit["damage"])
			if actor.is_player:
				log_msg("You trigger a %s for %d (%s)!" % [tdef["name"], dmg, ttype], "danger")
			elif m.is_visible(pos):
				log_msg("The %s springs a %s for %d!" % [actor.name, tdef["name"], dmg], "combat")
			apply_damage(actor, dmg, String(tdef["name"]), ttype)
			if actor.is_alive():
				apply_status(actor, String(tdef["status"]))


func player_interact(pos: Vector2i, choice: String = "") -> bool:
	if state != State.PLAYING or Grid.chebyshev(player.pos, pos) > 1:
		return false
	var m := current_floor()
	var f := m.feature_at(pos)
	if f.is_empty() or not bool(f.get("revealed", false)) or not Ecology.is_interactive(f):
		return false
	_rec_start("interact", [pos.x, pos.y, choice] if choice != "" else [pos.x, pos.y])
	var ok_act := _player_interact_inner(pos, f, choice)
	if not ok_act:
		_rec_cancel()
	return ok_act


func _player_interact_inner(pos: Vector2i, f: Dictionary, choice: String) -> bool:
	var m := current_floor()
	var kind := String(f["kind"])
	_tel("interact", kind + ":" + (choice.split(":")[0] if choice != "" else "default"))
	if telemetry != null:
		telemetry.on_action(self, "interact:" + kind)
	match kind:
		"override_lever":
			var link := String(f.get("link_id", ""))
			var toggled := 0
			var blocked := 0
			for pf in m.features:
				if String(pf.get("kind", "")) == "portcullis" and String(pf.get("link_id", "")) == link:
					var gp := Vector2i(int(pf["x"]), int(pf["y"]))
					var is_open := bool(pf.get("open", true))
					if is_open:
						if m.actor_at(gp) != null:
							blocked += 1
							continue
						pf["open"] = false
						m.set_tile(gp, Tiles.WALL)
					else:
						pf["open"] = true
						m.set_tile(gp, Tiles.IRON_GRATE)
					toggled += 1
			if toggled == 0 and blocked > 0:
				log_msg("Something blocks the portcullis from closing!", "danger")
				return false
			f["used"] = not bool(f.get("used", false))
			_player_dist_pos = Vector2i(-99999, -99999)
			update_fov()
			if blocked > 0:
				log_msg("Iron chains grind: %d gate(s) shifted (%d blocked)." % [toggled, blocked], "lore")
			else:
				log_msg("Iron chains grind: %d portcullis gate(s) shifted." % toggled, "lore")
			return _finish_player_action(COST_ITEM)
		"secret_door":
			_open_secret_door(pos)
			return _finish_player_action(COST_ITEM)
		"altar":
			if choice == "tithe":
				if player.hp <= 4:
					log_msg("You lack the blood for the altar's tithe.", "danger")
					return false
				player.hp -= 4
				apotheosis = maxi(0, apotheosis - 1)
				player.base["max_hp"] = int(player.base.get("max_hp", 10)) + 2
				player.hp = mini(player.stat("max_hp"), player.hp + 2)
				player.resource = player.max_resource()
				f["used"] = true
				log_msg("You tithe blood outside the ledger (+2 max HP, full resource, -apotheosis).", "good")
				_trigger_ritual_cadence()
				return _finish_player_action(COST_ITEM)
			else:
				if player.hp <= 3:
					log_msg("You lack the blood to cleanse here.", "danger")
					return false
				player.hp -= 3
				apotheosis = maxi(0, apotheosis - 1)
				way_return += 1
				var n := unbind_curses(false)
				subjugation = maxi(0, subjugation - 3)
				f["used"] = true
				log_msg("The altar snaps iron bonds free (%d cleansed, +Way of Return)." % n, "good")
				_contract_event("cleanse")
				_trigger_ritual_cadence()
				return _finish_player_action(COST_ITEM)
		"shrine":
			if choice == "steal":
				player.base["will"] = int(player.base.get("will", 0)) + 1
				apotheosis += 2
				way_serpent += 1
				f["used"] = true
				log_msg("You claim the Eye's sight as your own (+1 Will, +apotheosis).", "lore")
				_trigger_ritual_cadence()
				return _finish_player_action(COST_ITEM)
			else:
				var nid := identify_pack()
				for ff in m.features:
					ff["revealed"] = true
				apply_status(player, "confessors_clarity")
				f["used"] = true
				update_fov()
				log_msg("The Shrine witnesses the floor (%d identified, all traps & secrets revealed)." % nid, "good")
				_trigger_ritual_cadence()
				return _finish_player_action(COST_ITEM)
		"ritual_circle":
			if choice == "attest":
				if contract == "" or player.hp <= 3:
					log_msg("There is no oath to attest (or too little blood).", "info")
					return false
				player.hp -= 3
				f["used"] = true
				log_msg("You attest your oath before the Geometry.", "lore")
				_advance_contract()
				_trigger_ritual_cadence()
				return _finish_player_action(COST_ITEM)
			if choice == "drain":
				var heal := maxi(4, player.stat("max_hp") / 2)
				player.hp = mini(player.stat("max_hp"), player.hp + heal)
				player.mask_risk = 0
				player.cooldowns.clear()
				f["used"] = true
				log_msg("The circle drinks your strain (+%d HP, cooldowns & Mask risk cleared)." % heal, "good")
				_trigger_ritual_cadence()
				return _finish_player_action(COST_ITEM)
			else:
				if player.hp <= 4:
					log_msg("You lack the blood to inscribe an affix.", "danger")
					return false
				var gear: Item = player.equipped("weapon")
				if gear == null:
					gear = player.equipped("ranged")
				if gear == null:
					gear = player.equipped("armor")
				if gear == null:
					log_msg("Equip a weapon or armor before inscribing.", "info")
					return false
				var gkind := String(gear.def(db)["kind"])
				var pool: Array[String] = []
				for aid in Affixes.PREFIXES:
					if (Affixes.PREFIXES[aid]["slots"] as Array).has(gkind) and not gear.affixes.has(aid):
						pool.append(String(aid))
				if pool.is_empty():
					for aid in Affixes.SUFFIXES:
						if (Affixes.SUFFIXES[aid]["slots"] as Array).has(gkind) and not gear.affixes.has(aid):
							pool.append(String(aid))
				if pool.is_empty():
					log_msg("That gear holds no room for another inscription.", "info")
					return false
				player.hp -= 4
				apotheosis += 1
				var picked := String(rng.pick(pool))
				Affixes.apply_affix(gear, picked)
				if gear.rarity == "common":
					gear.rarity = "uncommon"
				gear.identified = true
				f["used"] = true
				log_msg("You inscribe '%s' upon your %s." % [Affixes.label(picked), item_name(gear)], "lore")
				return _finish_player_action(COST_ITEM)
		"contract_lectern":
			if choice == "forsake":
				if contract == "":
					return false
				_breach_contract("You forsake the contract.")
				return _finish_player_action(COST_WAIT)
			if choice.begins_with("sign:"):
				var prev_lock := _rec_lock
				_rec_lock = true
				var signed_ok := player_sign_contract(choice.substr(5))
				_rec_lock = prev_lock
				if not signed_ok:
					return false
				_trigger_ritual_cadence()
				return _finish_player_action(COST_ITEM)
			return false
		"vault_gate":
			var key_idx := -1
			var has_ophite := false
			for i in player.inventory.size():
				var item_i := player.inventory[i]
				if String(item_i.def(db).get("kind", "")) == "key":
					key_idx = i
					break
				elif item_i.template_id == "ophite_key":
					has_ophite = true
			if choice == "force":
				if player.hp <= 4:
					log_msg("You lack the strength to pry the vault bars.", "danger")
					return false
				player.hp -= 4
				apotheosis += 1
				for a in m.actors:
					if not a.is_player and a.is_alive() and Grid.chebyshev(pos, a.pos) <= 8:
						a.awake = true
						_remember_player(a)
				log_msg("You force the audit bars open with a clang that echoes!", "danger")
			else:
				if key_idx >= 0:
					var k := player.inventory[key_idx]
					k.quantity -= 1
					if k.quantity <= 0:
						player.inventory.remove_at(key_idx)
					log_msg("You unlock the audit vault with a vault key.", "good")
				elif has_ophite:
					log_msg("The Ophite Key turns silently in the vault lock.", "lore")
				else:
					log_msg("Locked: requires a vault key or Ophite Key (or force it).", "info")
					return false
			f["used"] = true
			var table: Array = current_floor_def().get("item_table", [])
			for n_i in 2:
				var loot: Item = null
				if n_i == 0 and depth >= 4:
					loot = _maybe_artifact_drop()
				if loot == null and not table.is_empty():
					loot = _new_item(rng.pick_weighted(table))
					Affixes.roll_equipment(loot, db, depth, rng, true)
				if loot != null:
					loot.pos = pos
					m.items.append(loot)
			return _finish_player_action(COST_ITEM)
		"merchant":
			var parts := choice.split(":")
			if parts.size() < 2 or parts[0] != "buy":
				return false
			var sidx := int(parts[1])
			var stock: Array = f.get("stock", [])
			if sidx < 0 or sidx >= stock.size() or bool(stock[sidx].get("sold", false)):
				return false
			var pay_mode := String(parts[2]) if parts.size() >= 3 else "blood"
			var entry: Dictionary = stock[sidx]
			var price := int(entry.get("price_hp", 5))
			if pay_mode == "barter":
				var b_idx := -1
				for pass_n in 3:
					for i in range(player.inventory.size() - 1, -1, -1):
						var it_b := player.inventory[i]
						var bdef := it_b.def(db)
						var kd := String(bdef["kind"])
						if kd == "key" or kd == "relic":
							continue
						if pass_n == 0 and (it_b.rarity == "artifact" or String(bdef.get("effect", "")) == "heal"):
							continue
						if pass_n == 1 and it_b.rarity == "artifact":
							continue
						b_idx = i
						break
					if b_idx >= 0:
						break
				if b_idx < 0:
					log_msg("You carry nothing the broker will take in trade.", "info")
					return false
				var offered := player.inventory[b_idx]
				offered.quantity -= 1
				if offered.quantity <= 0:
					player.inventory.remove_at(b_idx)
			else:
				if player.hp <= price:
					log_msg("You lack the blood (%d HP) for that price." % price, "danger")
					return false
				player.hp -= price
			entry["sold"] = true
			var bought := _new_item(String(entry["id"]))
			Affixes.roll_equipment(bought, db, depth, rng, false)
			bought.identified = true
			if String(bought.def(db)["kind"]) == "consumable":
				id_known[bought.template_id] = true
			if _can_carry(player, bought):
				_add_to_inventory(player, bought)
			else:
				bought.pos = pos
				m.items.append(bought)
			log_msg("You acquire %s from the Debt-Broker." % item_name(bought), "good")
			return _finish_player_action(COST_ITEM)
		"challenge":
			f["used"] = true
			var fd := current_floor_def()
			var mtable: Array = fd.get("monster_table", [])
			var spawned := 0
			for d8 in Grid.DIRS_8:
				if spawned >= 2:
					break
				var q := pos + d8
				if m.is_walkable(q) and m.actor_at(q) == null and not mtable.is_empty():
					var mon := _new_monster(rng.pick_weighted(mtable), q)
					if spawned == 0:
						_apply_elite(mon, String(rng.pick(["cinder", "rime", "void", "iron"])))
					mon.awake = true
					_remember_player(mon)
					mon.next_time = time + rng.range_i(10, 60)
					m.actors.append(mon)
					spawned += 1
			var itable: Array = fd.get("item_table", [])
			var reward: Item = _maybe_artifact_drop()
			if reward == null and not itable.is_empty():
				reward = _new_item(rng.pick_weighted(itable))
				Affixes.roll_equipment(reward, db, depth + 2, rng, true)
			if reward != null:
				reward.pos = pos
				m.items.append(reward)
			player.stat_points += 1
			log_msg("The Trial Bell tolls! Guards rush out—and you gain +1 attribute point.", "lore")
			return _finish_player_action(COST_WAIT)
		"rune_puzzle":
			f["used"] = true
			if choice == "solve_force":
				subjugation = mini(chain_limit(), subjugation + 1)
				var r_table: Array = current_floor_def().get("item_table", [])
				if not r_table.is_empty():
					var it := _new_item(rng.pick_weighted(r_table))
					Affixes.roll_equipment(it, db, depth + 2, rng, true)
					it.pos = pos
					m.items.append(it)
				log_msg("You snap the rune lock violently! Salvage spills out (+1 Subjugation).", "lore")
			else:
				var nid := identify_pack()
				player.resource = mini(player.max_resource(), player.resource + 3)
				gain_xp(15)
				log_msg("The rings click silently (%d identified, +3 %s, +15 XP)." % [nid, player.resource_label()], "good")
			return _finish_player_action(COST_ITEM)
		"abandoned_rite":
			f["used"] = true
			if choice == "complete":
				player.hp = maxi(1, player.hp - 2)
				apotheosis += 1
				apply_status(player, "apostate_focus")
				log_msg("You close the unfinished circle (-2 HP, Apostate Focus gained).", "lore")
			else:
				subjugation = maxi(0, subjugation - 1)
				player.resource = mini(player.max_resource(), player.resource + 4)
				gain_xp(10)
				log_msg("You sweep the chalk lines clean (-1 Subjugation, +4 %s, +10 XP)." % player.resource_label(), "good")
			return _finish_player_action(COST_WAIT)
		"sanctuary_hearth":
			if choice == "rest_blood":
				var spend_idx := -1
				for i in player.inventory.size():
					if String(player.inventory[i].def(db).get("kind", "")) == "consumable":
						spend_idx = i
						break
				if spend_idx < 0:
					log_msg("The hearth demands a consumable offering to kindle its deeper embers.", "info")
					return false
				f["used"] = true
				var sp := player.inventory[spend_idx]
				sp.quantity -= 1
				if sp.quantity <= 0:
					player.inventory.remove_at(spend_idx)
				var heal := maxi(8, player.stat("max_hp") / 2)
				player.hp = mini(player.stat("max_hp"), player.hp + heal)
				player.resource = player.max_resource()
				for st in ["bleeding", "chilled", "dread"]:
					_remove_status(player, st)
				log_msg("Warm ash-embers restore your vigor (+%d HP, full %s)." % [heal, player.resource_label()], "good")
			else:
				f["used"] = true
				player.hp = mini(player.stat("max_hp"), player.hp + 6)
				subjugation = maxi(0, subjugation - 1)
				log_msg("You catch quiet breath by the hearth (+6 HP, -1 Subjugation).", "good")
			return _finish_player_action(COST_WAIT)
		"echo_cache":
			f["used"] = true
			if choice == "salvage":
				var c_table: Array = current_floor_def().get("item_table", [])
				if not c_table.is_empty():
					var item_c := _new_item(rng.pick_weighted(c_table))
					Affixes.roll_equipment(item_c, db, depth + 1, rng, false)
					item_c.pos = pos
					m.items.append(item_c)
					log_msg("You draw forgotten salvage from the wall hollow.", "good")
			else:
				for feat in m.features:
					feat["revealed"] = true
				for fy in range(maxi(0, pos.y - 10), mini(m.height, pos.y + 11)):
					for fx in range(maxi(0, pos.x - 10), mini(m.width, pos.x + 11)):
						m.set_explored(Vector2i(fx, fy))
				update_fov()
				log_msg("Scraps inside the wall reveal traps, caches, and stairs nearby.", "good")
			return _finish_player_action(COST_ITEM)
		"npc":
			return _interact_npc(pos, f, choice)
		"mythic_shrine":
			var eid := String(f.get("sub", ""))
			if choice == "miracle":
				var mres := Cosmology.invoke_miracle(self, eid)
				if not bool(mres.get("ok", false)):
					log_msg(String(mres.get("msg", "The shrine stays silent.")), "info")
					return false
				f["used"] = true
				return _finish_player_action(COST_WAIT)
			if choice == "investigate":
				var newly := Cosmology.discover_entity(cosmology_state, eid, turns, "shrine")
				var ed := db.get_def("entities", eid)
				var fac := String(ed.get("faction", ""))
				if fac != "":
					Cosmology.discover_faction(cosmology_state, fac)
				for aid in ed.get("artifacts", []):
					Cosmology.discover_artifact(cosmology_state, String(aid), turns, "shrine")
				log_msg("%s (%s): %s" % [String(ed["name"]), String(ed["tradition"]), String(ed["history"])], "lore")
				if newly and not bool(f.get("investigated", false)):
					f["investigated"] = true
					gain_xp(10)
				return _finish_player_action(COST_WAIT)
			var offer := choice if choice in ["prayer", "blood", "consumable", "knowledge"] else "prayer"
			var wres := Cosmology.worship(self, eid, offer)
			if not bool(wres.get("ok", false)):
				log_msg(String(wres.get("msg", "The offering is rejected.")), "info")
				return false
			f["used"] = true
			return _finish_player_action(COST_WAIT)
		"super_mob_trace":
			var smid := String(f.get("sub", ""))
			var mode := choice if choice in ["negotiate", "worship", "bargain", "investigate", "ritual", "retreat", "challenge"] else "investigate"
			if not Cosmology.encounter_super_mob(self, smid, mode, pos, f):
				return false
			return _finish_player_action(COST_WAIT)
	return false


func _interact_npc(pos: Vector2i, f: Dictionary, choice: String) -> bool:
	var nid := String(f.get("sub", ""))
	if not db.has("npcs", nid):
		return false
	var ndef := db.get_def("npcs", nid)
	var fid := String(ndef["faction"])
	var fdef := db.get_def("factions", fid)
	var pole := String(ndef["faction_pole"])
	if not npcs_met.has(nid):
		npcs_met.append(nid)
	if choice.begins_with("thread_accept:"):
		var tid := choice.substr(14)
		if not discover_thread(tid):
			return false
		return _finish_player_action(COST_WAIT)
	if choice.begins_with("thread_resolve:"):
		var parts := choice.split(":")
		if parts.size() >= 3:
			var tid := parts[1]
			var method := parts[2]
			if method == "refuse":
				if not refuse_thread(tid):
					return false
				return _finish_player_action(COST_WAIT)
			if not resolve_thread(tid, method):
				return false
			return _finish_player_action(COST_ITEM)
	if choice == "talk" or choice == "":
		var pole_label := String(fdef["pole_a_label"] if pole == String(fdef["pole_a"]) else fdef["pole_b_label"])
		log_msg("%s: \"%s\" (%s — %s)" % [String(ndef["name"]), String(ndef["greeting"]), String(fdef["name"]), pole_label], "lore")
		if not npc_standing.has(nid):
			npc_standing[nid] = 1 if faction_pole_of(fid) == pole else 0
		_thread_event("npc", nid)
		_thread_event("npc_talk", nid)
		return _finish_player_action(COST_WAIT)
	if choice == "pledge":
		set_faction_pole(fid, pole)
		adjust_npc_standing(nid, 1)
		var rivals: Array[String] = []
		for other_id in db.ids("npcs"):
			if other_id != nid and String(db.get_def("npcs", other_id)["faction"]) == fid:
				if String(db.get_def("npcs", other_id)["faction_pole"]) != pole and npcs_met.has(other_id):
					adjust_npc_standing(other_id, -1)
					rivals.append(String(db.get_def("npcs", other_id)["name"]))
		var pole_label := String(fdef["pole_a_label"] if pole == String(fdef["pole_a"]) else fdef["pole_b_label"])
		var rival_txt := "" if rivals.is_empty() else ", −1 with %s" % ", ".join(rivals)
		log_msg("You align with %s (%s): +1 Standing with %s%s. The house leans your way; later attestations and colleagues follow it." % [String(fdef["name"]), pole_label, String(ndef["name"]), rival_txt], "lore")
		return _finish_player_action(COST_WAIT)
	if choice == "refuse":
		adjust_npc_standing(nid, -1)
		var opp := String(fdef["pole_b"] if pole == String(fdef["pole_a"]) else fdef["pole_a"])
		set_faction_pole(fid, opp)
		var opp_label := String(fdef["pole_a_label"] if opp == String(fdef["pole_a"]) else fdef["pole_b_label"])
		log_msg("You refuse %s's counsel; they close their ledger against you (−1 Standing). %s swings to %s." % [String(ndef["name"]), String(fdef["name"]), opp_label], "info")
		return _finish_player_action(COST_WAIT)
	if choice == "service":
		if npc_standing_of(nid) <= -2:
			log_msg("%s turns away and refuses all assistance." % String(ndef["name"]), "danger")
			return false
		if bool(f.get("used", false)):
			log_msg("%s has already extended their help on this floor." % String(ndef["name"]), "info")
			return false
		var st_bonus := 1 if npc_standing_of(nid) >= 2 else 0
		match String(ndef["service"]):
			"repair_curse":
				var freed := unbind_curses(true)
				if freed == 0:
					log_msg("%s finds your gear uncursed and reinforces a seam (+%d HP healed)." % [String(ndef["name"]), 2 + st_bonus * 2], "good")
					player.hp = mini(player.stat("max_hp"), player.hp + 2 + st_bonus * 2)
				else:
					log_msg("%s strips every iron lock and binding from your gear." % String(ndef["name"]), "good")
			"bless_gear":
				var blessed_any := false
				for slot in Actor.SLOTS:
					var eq_it := player.equipped(slot)
					if eq_it != null and eq_it.buc != "blessed":
						eq_it.buc = "blessed"
						eq_it.identified = true
						log_msg("%s blesses your %s." % [String(ndef["name"]), item_name(eq_it)], "good")
						blessed_any = true
						break
				if not blessed_any:
					player.resource = mini(player.max_resource(), player.resource + 4)
					log_msg("%s oils your kit (+4 %s)." % [String(ndef["name"]), player.resource_label()], "good")
			"identify_rumor":
				var id_n := identify_pack()
				for feat in current_floor().features:
					feat["revealed"] = true
				update_fov()
				log_msg("%s reads the margins (%d item%s identified, floor secrets marked)." % [String(ndef["name"]), id_n, "" if id_n == 1 else "s"], "good")
			"barter_gear":
				var table: Array = current_floor_def().get("item_table", [])
				if not table.is_empty():
					var gift := _new_item(rng.pick_weighted(table))
					Affixes.roll_equipment(gift, db, depth + 1 + st_bonus, rng, true)
					gift.identified = true
					if String(gift.def(db)["kind"]) == "consumable":
						id_known[gift.template_id] = true
					if _can_carry(player, gift):
						_add_to_inventory(player, gift)
					else:
						gift.pos = pos
						current_floor().items.append(gift)
					log_msg("%s trades salvaged stock: %s." % [String(ndef["name"]), item_name(gift)], "good")
			"heal_shelter":
				var heal := maxi(6, player.stat("max_hp") / 2) + st_bonus * 3
				player.hp = mini(player.stat("max_hp"), player.hp + heal)
				for neg in ["bleeding", "burning", "reckoning"]:
					_remove_status(player, neg)
				log_msg("%s tends your wounds under cover (+%d HP)." % [String(ndef["name"]), heal], "good")
			"reduce_chains":
				for cid in ["demanded", "dread", "debility", "degradation", "perception_fog", "entangled"]:
					_remove_status(player, cid)
				subjugation = maxi(0, subjugation - (2 + st_bonus))
				log_msg("%s slips the garrison watch; Subjugation eases." % String(ndef["name"]), "good")
			"contract_aid":
				if contract != "":
					_advance_contract()
					log_msg("%s notches a quiet tally toward your active contract." % String(ndef["name"]), "good")
				else:
					apotheosis = maxi(0, apotheosis - 1)
					log_msg("%s files down a false decree (-1 apotheosis)." % String(ndef["name"]), "good")
			"attest_way":
				if faction_pole_of(fid) == String(fdef["pole_b"]):
					way_serpent += 1 + st_bonus
					log_msg("%s cuts a marginal mark toward the Serpent's Way." % String(ndef["name"]), "lore")
				else:
					way_return += 1 + st_bonus
					log_msg("%s witnesses your stance toward the Way of Return." % String(ndef["name"]), "lore")
		f["used"] = true
		adjust_npc_standing(nid, 1)
		return _finish_player_action(COST_ITEM)
	return false


func active_thread_ids() -> Array[String]:
	var out: Array[String] = []
	for k in threads_state.get("active", {}):
		out.append(String(k))
	out.sort()
	return out


func resolved_thread_count() -> int:
	return (threads_state.get("completed", []) as Array).size()


func discover_thread(tid: String) -> bool:
	if not db.has("threads", tid):
		return false
	if Threads.is_known(threads_state, tid):
		return false
	if not Threads.activate(threads_state, tid, turns):
		return false
	_tel("thread_accepted", tid)
	var tdef := db.get_def("threads", tid)
	log_msg("Thread uncovered — %s: %s" % [String(tdef["name"]), String(tdef["lead_text"])], "lore")
	return true


func resolve_thread(tid: String, method: String = "goal") -> bool:
	if not db.has("threads", tid):
		return false
	if not Threads.is_known(threads_state, tid):
		discover_thread(tid)
	var act: Dictionary = threads_state.get("active", {})
	if not act.has(tid):
		return false
	var tdef := db.get_def("threads", tid)
	if method == "sacrifice":
		var spare_idx := -1
		for i in player.inventory.size():
			var d := player.inventory[i].def(db)
			if String(d.get("kind", "")) == "consumable" and String(d.get("effect", "")) != "heal":
				spare_idx = i
				break
		if spare_idx >= 0 and player.hp <= 4:
			var sp := player.inventory[spare_idx]
			sp.quantity -= 1
			if sp.quantity <= 0:
				player.inventory.remove_at(spare_idx)
			log_msg("You settle '%s' by bartering supplies." % String(tdef["name"]), "lore")
		elif player.hp > 4:
			player.hp -= 4
			log_msg("You settle '%s' in measured blood (-4 HP)." % String(tdef["name"]), "lore")
		else:
			log_msg("You lack vigor or barter goods to settle '%s' right now." % String(tdef["name"]), "danger")
			return false
	act.erase(tid)
	var comp: Array = threads_state.get("completed", [])
	if not comp.has(tid):
		comp.append(tid)
	_tel("thread_settled", tid + ":" + method)
	_grant_thread_reward(tdef)
	return true


func refuse_thread(tid: String) -> bool:
	if not db.has("threads", tid):
		return false
	var comp: Array = threads_state.get("completed", [])
	var ref: Array = threads_state.get("refused", [])
	var fail_l: Array = threads_state.get("failed", [])
	if comp.has(tid) or ref.has(tid) or fail_l.has(tid):
		return false
	var act: Dictionary = threads_state.get("active", {})
	act.erase(tid)
	ref.append(tid)
	_tel("thread_refused", tid)
	var tdef := db.get_def("threads", tid)
	var delay := maxi(4, int(tdef.get("delay_turns", 6)))
	(threads_state["pending"] as Array).append({
		"tid": tid,
		"effect": String(tdef["refusal_effect"]),
		"due_turn": turns + delay,
	})
	log_msg("You turn aside from '%s'. Consequences will catch up below." % String(tdef["name"]), "info")
	return true


func abandon_thread(tid: String) -> bool:
	var act: Dictionary = threads_state.get("active", {})
	if not act.has(tid) or not db.has("threads", tid):
		return false
	act.erase(tid)
	(threads_state["failed"] as Array).append(tid)
	_tel("thread_abandoned", tid)
	var tdef := db.get_def("threads", tid)
	adjust_npc_standing(String(tdef["npc_id"]), -1)
	log_msg("Thread abandoned: %s." % String(tdef["name"]), "info")
	_rec_now("abandon_thread", [tid])
	return true


func _thread_event(ev_kind: String, ev_ref: String) -> void:
	if state != State.PLAYING or threads_state.is_empty():
		return
	var pool: Array = threads_state.get("pool", [])
	for tid_v in pool:
		var tid := String(tid_v)
		if not db.has("threads", tid) or Threads.is_known(threads_state, tid):
			continue
		var tdef := db.get_def("threads", tid)
		if String(tdef["trigger_kind"]) == ev_kind and (String(tdef["trigger_ref"]) == ev_ref or String(tdef["trigger_ref"]) == "any"):
			discover_thread(tid)
	var act_keys := active_thread_ids()
	for tid in act_keys:
		if not db.has("threads", tid):
			continue
		var tdef := db.get_def("threads", tid)
		var gk := String(tdef["goal_kind"])
		var gref := String(tdef["goal_ref"])
		if gk == ev_kind and (gref == ev_ref or gref == "any"):
			resolve_thread(tid, "goal")


func _tick_threads() -> void:
	if turns <= 0 or state != State.PLAYING or threads_state.is_empty():
		return
	var pending: Array = threads_state.get("pending", [])
	var keep: Array = []
	for ev in pending:
		if turns >= int(ev.get("due_turn", 0)):
			_apply_thread_consequence(String(ev.get("effect", "")), String(ev.get("tid", "")))
		else:
			keep.append(ev)
	threads_state["pending"] = keep
	for tid in active_thread_ids():
		var entry: Dictionary = threads_state["active"][tid]
		if turns - int(entry.get("accepted_turn", turns)) > 350 and depth >= 5:
			var prev_lock := _rec_lock
			_rec_lock = true
			abandon_thread(tid)
			_rec_lock = prev_lock


func _grant_thread_reward(tdef: Dictionary) -> void:
	var tname := String(tdef["name"])
	var nid := String(tdef["npc_id"])
	adjust_npc_standing(nid, 1)
	match String(tdef["reward_kind"]):
		"stat_point":
			player.stat_points += 1
			log_msg("Thread settled (%s): +1 attribute point!" % tname, "good")
		"talent_point":
			player.talent_points += 1
			log_msg("Thread settled (%s): +1 talent point!" % tname, "good")
		"heal_vigor":
			var heal := maxi(6, player.stat("max_hp") / 2)
			player.hp = mini(player.stat("max_hp"), player.hp + heal)
			player.resource = mini(player.max_resource(), player.resource + 6)
			log_msg("Thread settled (%s): +%d HP and +6 %s!" % [tname, heal, player.resource_label()], "good")
		"loot_magic":
			var table: Array = current_floor_def().get("item_table", [])
			var reward: Item = _maybe_artifact_drop()
			if reward == null and not table.is_empty():
				reward = _new_item(rng.pick_weighted(table))
				Affixes.roll_equipment(reward, db, depth + 2, rng, true)
			if reward != null:
				reward.identified = true
				if _can_carry(player, reward):
					_add_to_inventory(player, reward)
				else:
					reward.pos = player.pos
					current_floor().items.append(reward)
				log_msg("Thread settled (%s): received %s!" % [tname, item_name(reward)], "good")
		"reduce_chains":
			subjugation = maxi(0, subjugation - 2)
			for cid in ["demanded", "dread", "debility", "degradation", "perception_fog", "entangled"]:
				_remove_status(player, cid)
			log_msg("Thread settled (%s): Subjugation eases (-2) and chains loosen." % tname, "good")
		"way_return":
			way_return += 1
			log_msg("Thread settled (%s): your step turns toward the Way of Return." % tname, "lore")
		"way_serpent":
			way_serpent += 1
			log_msg("Thread settled (%s): you cut a mark toward the Serpent's Way." % tname, "lore")
		"faction_pole":
			var fid := String(tdef["faction"])
			var pole := String(db.get_def("npcs", nid)["faction_pole"])
			set_faction_pole(fid, pole)
			log_msg("Thread settled (%s): institution alignment shifted." % tname, "lore")


func _apply_thread_consequence(eff: String, tid: String) -> void:
	if not db.has("threads", tid):
		return
	var tdef := db.get_def("threads", tid)
	var nid := String(tdef["npc_id"])
	match eff:
		"standing_drop":
			adjust_npc_standing(nid, -1)
			log_msg("Word of your refusal over '%s' reaches %s (-standing)." % [String(tdef["name"]), String(db.get_def("npcs", nid)["name"])], "danger")
		"subjugation_spike":
			subjugation = mini(chain_limit(), subjugation + 2)
			log_msg("An unkept thread (%s) tightens the Dominion's audit (+2 Subjugation)!" % String(tdef["name"]), "danger")
		"faction_shift":
			var fid := String(tdef["faction"])
			var fdef := db.get_def("factions", fid)
			var npc_pole := String(db.get_def("npcs", nid)["faction_pole"])
			var opp := String(fdef["pole_b"] if npc_pole == String(fdef["pole_a"]) else fdef["pole_a"])
			set_faction_pole(fid, opp)
			log_msg("Your refusal tilts %s toward %s." % [String(fdef["name"]), String(fdef["pole_b_label"] if opp == String(fdef["pole_b"]) else fdef["pole_a_label"])], "lore")
		"ambush_alert":
			var alerted := 0
			for a in current_floor().actors:
				if not a.is_player and a.is_alive() and not a.awake and Grid.chebyshev(player.pos, a.pos) <= 10:
					a.awake = true
					_remember_player(a)
					alerted += 1
			log_msg("Whispers over '%s' draw nearby eyes (%d alerted)!" % [String(tdef["name"]), alerted], "danger")
		"curse_mark":
			_chain_hit("dread")
			log_msg("Refusal over '%s' leaves a bitter dread on your trail." % String(tdef["name"]), "danger")


func _tick_cooldowns() -> void:
	if turns <= 0:
		return
	if not player.cooldowns.is_empty():
		var done: Array[String] = []
		for tid in player.cooldowns:
			var rem := int(player.cooldowns[tid]) - 1
			if rem <= 0:
				done.append(String(tid))
			else:
				player.cooldowns[tid] = rem
		for tid in done:
			player.cooldowns.erase(tid)
	var rk := player.resource_kind()
	if player.has_status("demanded"):
		return
	if rk == "poise" and turns % 2 == 0:
		player.resource = mini(player.max_resource(), player.resource + 1)
	elif rk != "" and turns % 3 == 0:
		player.resource = mini(player.max_resource(), player.resource + 1)


func _tick_mask() -> void:
	if turns <= 0 or not player.has_trait("mask_stances"):
		return
	if player.mask_seized_turns() > 0:
		player.set_mask_seized_turns(player.mask_seized_turns() - 1)
	if player.mask == "bare_face":
		var cool := 2 + player.talent_rank("quick_shift")
		player.mask_risk = maxi(0, player.mask_risk - cool)
		return
	if player.mask == Masks.UNION_ID:
		player.mask_risk = maxi(0, player.mask_risk - 1)
		return
	player.mask_risk += 1
	var risk_max := MASK_RISK_MAX + 2 * player.talent_rank("crowned_frequency") + ItemSets.mask_risk_bonus(player, db)
	if player.mask_risk >= risk_max:
		var old_mask := player.mask
		var sid := Masks.seizure_status(old_mask)
		player.mask = "bare_face"
		player.mask_risk = 0
		if sid != "":
			apply_status(player, sid)
		log_msg("%s seizes and tears away!" % Masks.label(old_mask), "danger")


func _natural_regen() -> void:
	if turns <= 0 or player.hp >= player.stat("max_hp"):
		return
	if (player.has_trait("mask_stances") and player.mask == "eris") or player.has_status("isolation"):
		return
	var mult := float(db.get_def("species", player.species_id).get("heal_mult", 1.0))
	var interval := maxi(1, int(roundf(REGEN_TURNS / maxf(mult, 0.1))))
	if current_floor().get_tile(player.pos) == Tiles.SANCTUARY_FLOOR:
		interval = maxi(1, interval / 2)
	if turns % interval == 0:
		player.hp += 1


## True when resting is safe: no hostile in view, not isolated, and health or resource not full.
func can_rest() -> bool:
	if state != State.PLAYING or player.has_status("isolation"):
		return false
	var need := player.hp < player.stat("max_hp") or player.resource < player.max_resource()
	return visible_hostiles().is_empty() and need


## Waits repeatedly until health is full, a hostile comes into view, or
## `max_turns` pass. Returns the number of turns rested.
func player_rest(max_turns: int = 200) -> int:
	var n := 0
	if not can_rest():
		log_msg("You cannot rest now." if state == State.PLAYING and player.hp < player.stat("max_hp") else "You are already whole.")
		return 0
	while n < max_turns and can_rest():
		player_wait()
		n += 1
	log_msg("You rest for %d turns." % n)
	return n


func update_fov() -> void:
	Fov.compute(current_floor(), player.pos, player.stat("sight"))


func _tick_statuses(a: Actor) -> void:
	if a.statuses.is_empty():
		return
	var expired: Array[String] = []
	for s in a.statuses:
		var sid := String(s["id"])
		var sd := db.get_def("statuses", sid)
		var regen := int(sd.get("regen", 0))
		if regen > 0:
			a.hp = clampi(a.hp + regen, 1, a.stat("max_hp"))
		elif regen < 0:
			if sid == "burning" and a.is_player and a.has_trait("cinder_born"):
				a.hp = clampi(a.hp + 1, 1, a.stat("max_hp"))
			else:
				var tick_dmg := -regen
				if sid == "burning" and a.is_player and a.has_trait("infernal_blood"):
					tick_dmg = maxi(1, tick_dmg / 2)
				var dtype := String(sd.get("damage_type", "physical"))
				apply_damage(a, tick_dmg, String(sd["name"]).to_lower(), dtype)
				if not a.is_alive():
					return
		s["turns"] = int(s["turns"]) - 1
		if int(s["turns"]) <= 0:
			expired.append(sid)
	for sid in expired:
		_remove_status(a, sid)
		var sd := db.get_def("statuses", sid)
		if a.is_player:
			log_msg("%s fades." % sd["name"], "info")
		if sd.has("on_expire"):
			apply_status(a, String(sd["on_expire"]))
	a.hp = mini(a.hp, a.stat("max_hp"))


func apply_status(a: Actor, sid: String) -> void:
	if sid == "bleeding" and a.is_player and a.has_trait("deathless"):
		log_msg("Your dead veins do not bleed.", "info")
		return
	if sid == "pinned" and a.is_player and a.has_trait("ledger_forged"):
		log_msg("Your iron vows refuse the shackle.", "info")
		return
	if sid == "burning" and a.has_status("chilled"):
		_remove_status(a, "chilled")
		log_msg("Thermal shock shatters the frost on %s!" % ("you" if a.is_player else "the " + a.name), "combat")
		apply_damage(a, 4, "thermal shock", "fire")
		if a.is_alive():
			apply_status(a, "sundered")
		return
	if sid == "chilled" and a.has_status("burning"):
		_remove_status(a, "burning")
		log_msg("Scalding steam erupts around %s!" % ("you" if a.is_player else "the " + a.name), "combat")
		apply_damage(a, 3, "scalding steam", "cold")
		if a.is_alive():
			apply_status(a, "perception_fog")
		return
	if sid == "bleeding" and a.has_status("sundered") and not a.has_status("bleeding"):
		log_msg("Hemorrhage tears through %s's sundered guard!" % ("your" if a.is_player else "the " + a.name + "'s"), "combat")
		apply_damage(a, 3, "hemorrhage", "physical")
		if not a.is_alive():
			return
	var sd := db.get_def("statuses", sid)
	var dur := int(sd["duration"])
	if a.is_player:
		if sid == "perception_fog" and a.talent_rank("clear_witness") > 0:
			dur = maxi(2, dur / 2)
		elif sid == "reckoning":
			if a.talent_rank("alchemical_restraint") > 0:
				dur = maxi(8, dur - 8 * a.talent_rank("alchemical_restraint"))
			if a.has_trait("alchemical_potency"):
				dur = maxi(8, dur - 4)
	for s in a.statuses:
		if s["id"] == sid:
			s["turns"] = maxi(int(s["turns"]), dur)
			return
	a.statuses.append({"id": sid, "turns": dur})
	if telemetry != null:
		telemetry.on_status(self, a, sid)
	_emit_event("status_apply", {"pos": a.pos, "status": sid, "is_player": a.is_player})
	if a.is_player:
		log_msg("%s: %s" % [sd["name"], sd["description"]], "danger" if sid in ["reckoning", "bleeding", "isolation", "perception_fog", "sundered", "burning", "chilled", "pinned", "hexed"] else "good")
		if sid == "false_light" and a.mask == Masks.UNION_ID:
			fracture_venefica("false_light", "the False Light")


func _remove_status(a: Actor, sid: String) -> void:
	for i in range(a.statuses.size() - 1, -1, -1):
		if a.statuses[i]["id"] == sid:
			a.statuses.remove_at(i)
	if a.is_player:
		a.resource = mini(a.resource, a.max_resource())


# ---------------------------------------------------------------- monsters

func _monster_sees_player(m: FloorMap, mon: Actor) -> bool:
	return m.is_visible(mon.pos) and Grid.chebyshev(mon.pos, player.pos) <= mon.stat("sight")


func _remember_player(mon: Actor) -> void:
	mon.flags["seen_x"] = player.pos.x
	mon.flags["seen_y"] = player.pos.y


func _forget_player(mon: Actor) -> void:
	mon.awake = false
	mon.flags.erase("seen_x")
	mon.flags.erase("seen_y")


func _monster_turn(mon: Actor) -> int:
	var m := current_floor()
	if not mon.awake:
		var dist := Grid.chebyshev(mon.pos, player.pos)
		var perc := mon.stat("perception")
		var notice_pct := NOTICE_PCT
		if player.has_trait("mask_stances"):
			if player.mask == "lilith":
				perc += 2
			elif player.mask == "nyx" or player.mask == Masks.UNION_ID:
				notice_pct = NOTICE_PCT / 2
		var ue := player.talent_rank("unseen_edge")
		if ue > 0:
			notice_pct = maxi(10, notice_pct - 15 * ue)
		if player.has_trait("unfiled"):
			notice_pct = maxi(10, notice_pct - 20)
		if _monster_sees_player(m, mon) and dist <= perc and rng.chance_pct(notice_pct):
			mon.awake = true
			_remember_player(mon)
			log_msg("The %s notices you." % mon.name, "danger")
		return COST_WAIT
	var sees := _monster_sees_player(m, mon)
	if sees:
		_remember_player(mon)
	# Boss phase 2 (difficulty pass): depth >= 3 only, so the D2 Vault
	# Enumerator spike (see balance/CHANGES.md) is not amplified.
	# Each boss triggers a distinct mechanical shift rather than a flat buff.
	if mon.unique and depth >= 3 and mon.hp * 2 <= mon.stat("max_hp") and not mon.flags.has("phase2"):
		var had_telegraph := mon.flags.has("telegraph_x")
		_trigger_boss_phase2(m, mon, sees)
		if not had_telegraph and mon.flags.has("telegraph_x"):
			return COST_WAIT
	if mon.flags.has("telegraph_x") and mon.flags.has("telegraph_y"):
		var tpos := Vector2i(int(mon.flags["telegraph_x"]), int(mon.flags["telegraph_y"]))
		mon.flags.erase("telegraph_x")
		mon.flags.erase("telegraph_y")
		if Grid.chebyshev(player.pos, tpos) <= 1 and Grid.chebyshev(mon.pos, player.pos) <= 2:
			var raw := Dice.roll(mon.damage_dice(), rng) + Dice.roll(mon.damage_dice(), rng) + mon.stat("damage_bonus")
			var dtype := mon.melee_damage_type()
			var mit := Combat.mitigate(raw, player, dtype)
			var dmg := int(mit["damage"])
			log_msg("The %s's telegraphed blow crushes you for %d (%s)!" % [mon.name, dmg, dtype], "danger")
			apply_damage(player, dmg, mon.name, dtype, true)
			if player.is_alive():
				apply_status(player, "sundered")
		else:
			log_msg("You evade the %s's telegraphed blow!" % mon.name, "good")
		return COST_ATTACK
	var fog_cd := int(mon.flags.get("fog_cd", 0))
	if fog_cd > 0:
		mon.flags["fog_cd"] = fog_cd - 1
	var spec_cd := int(mon.flags.get("spec_cd", 0))
	if spec_cd > 0:
		mon.flags["spec_cd"] = spec_cd - 1
	if mon.tags.has("chain_fog") and sees and fog_cd <= 0 and not player.has_status("perception_fog") and Grid.chebyshev(mon.pos, player.pos) <= 5 and rng.chance_pct(50):
		mon.flags["fog_cd"] = 8
		_chain_hit("perception_fog")
		update_fov()
		log_msg("The %s recites a narrowing litany; the dark closes in." % mon.name, "danger")
		return COST_WAIT
	if sees and spec_cd <= 0 and not mon.specials.is_empty():
		var spec_cost := _try_monster_special(m, mon)
		if spec_cost > 0:
			return spec_cost
	if mon.specials.has("kite_ranged") and sees and not mon.has_status("pinned") and Grid.chebyshev(mon.pos, player.pos) <= 2 and rng.chance_pct(80):
		var r_max := int(mon.base.get("ranged_range", 5))
		var best_retreat := mon.pos
		var best_score := -1
		for d in Grid.DIRS_8:
			var q := mon.pos + d
			if m.can_step(mon.pos, q) and m.actor_at(q) == null:
				var qd := Grid.chebyshev(q, player.pos)
				if qd > Grid.chebyshev(mon.pos, player.pos):
					var has_los: bool = projectile_trace(q, player.pos, r_max)["hit_actor"] == player
					var sc := qd * 10 + (30 if has_los else 0)
					if sc > best_score:
						best_score = sc
						best_retreat = q
		if best_retreat != mon.pos:
			mon.pos = best_retreat
			_on_actor_enter_tile(mon, best_retreat)
			return COST_MOVE
	if sees and not mon.has_status("pinned") and spec_cd <= 0 and _has_ranged_special(mon):
		var r_max := int(mon.base.get("ranged_range", 5))
		var dist_now := Grid.chebyshev(mon.pos, player.pos)
		if dist_now > 2 and dist_now <= r_max and projectile_trace(mon.pos, player.pos, r_max)["hit_actor"] != player:
			for d in Grid.DIRS_8:
				var q := mon.pos + d
				if m.can_step(mon.pos, q) and m.actor_at(q) == null:
					var qd := Grid.chebyshev(q, player.pos)
					if qd >= 2 and qd <= r_max and projectile_trace(q, player.pos, r_max)["hit_actor"] == player:
						mon.pos = q
						_on_actor_enter_tile(mon, q)
						return COST_MOVE
	# T2.1 goal diversity: a wounded foe breaks contact, a pack spreads, a
	# guardian steps back to an injured ally and a ranged foe holds its band
	# instead of everyone walking straight at the player. Every branch falls
	# through to the original attack/chase logic below when it has no useful
	# step, so a tactical goal can never stall a monster.
	var goal := _monster_ai_goal(mon, sees)
	var goal_step := _ai_goal_step(mon, goal, m, sees)
	# Only a legal single step counts; anything else falls through to the
	# original attack/chase logic, so a tactical goal can never teleport or
	# stall a monster.
	if goal_step != mon.pos and Grid.chebyshev(mon.pos, goal_step) == 1 \
			and m.can_step(mon.pos, goal_step) and m.actor_at(goal_step) == null:
		mon.pos = goal_step
		_on_actor_enter_tile(mon, goal_step)
		return COST_MOVE
	if Grid.is_adjacent(mon.pos, player.pos) and m.can_step(mon.pos, player.pos):
		_remember_player(mon)
		_attack(mon, player)
		return COST_ATTACK
	if mon.has_status("pinned"):
		return COST_WAIT
	var target := player.pos
	if mon.flags.has("seen_x") and mon.flags.has("seen_y"):
		target = Vector2i(int(mon.flags["seen_x"]), int(mon.flags["seen_y"]))
	else:
		_remember_player(mon)
	if mon.pos == target and not sees:
		_forget_player(mon)
		return COST_WAIT
	var dmap := player_distance_map() if target == player.pos else Pathing.distance_map(m, target)
	var blocked := func(p: Vector2i) -> bool: return m.actor_at(p) != null
	var step := Pathing.step_down(m, dmap, mon.pos, blocked)
	# Flanking (difficulty pass): fast/pouncing/ambushing foes that can see
	# the player break distance ties towards the tile farthest from their
	# allies, so packs spread around the player instead of queueing behind
	# the first downhill tile. Only equal-best-distance steps are swapped.
	if sees and target == player.pos and (mon.specials.has("warren_pounce") or mon.specials.has("ambusher") or int(mon.base.get("speed", 100)) >= 115):
		var cur_d := dmap[m.idx(mon.pos)]
		if cur_d > 0 and step != mon.pos:
			var step_d := dmap[m.idx(step)]
			var best := step
			var best_spread := 99
			for a in m.actors:
				if a == mon or a.is_player or not a.is_alive():
					continue
				best_spread = mini(best_spread, Grid.chebyshev(step, a.pos))
			for d in Grid.DIRS_8:
				var q := mon.pos + d
				if not m.in_bounds(q) or dmap[m.idx(q)] != step_d or not m.can_step(mon.pos, q) or m.actor_at(q) != null:
					continue
				var spread := 99
				for a in m.actors:
					if a == mon or a.is_player or not a.is_alive():
						continue
					spread = mini(spread, Grid.chebyshev(q, a.pos))
				if spread > best_spread:
					best_spread = spread
					best = q
			step = best
	if step != mon.pos:
		mon.pos = step
		_on_actor_enter_tile(mon, step)
		if mon.pos == target and not _monster_sees_player(m, mon):
			_forget_player(mon)
		return COST_MOVE
	return COST_WAIT


func _player_is_vulnerable() -> bool:
	return player.has_status("pinned") or player.has_status("sundered") or player.has_status("exposure") or player.has_status("dread") or player.has_status("entangled") or player.hp * 2 <= player.stat("max_hp")


## True on the monster phase right after the player waited. player_wait()
## stamps wait_turn = turns + 1 before _finish_player_action() increments
## turns, so the stamp equals the current `turns` while monsters act.
func _player_is_turtling() -> bool:
	return player.has_status("braced") or int(player.flags.get("wait_turn", -1)) == turns


func _has_ranged_special(mon: Actor) -> bool:
	for sp in ["drain_resource", "iron_shackle", "cinder_bolt", "grave_chill", "void_bolt", "solar_bolt", "ranged_shot"]:
		if mon.specials.has(sp):
			return true
	return false


## T2.1 goal diversity. Weighted score over five goals; ties keep the lowest
## index, so `attack` stays the default and the choice is deterministic.
## Everything here reads only the current state: no RNG, no mutation.
func _monster_ai_goal(mon: Actor, sees: bool) -> int:
	var m := current_floor()
	var dist := Grid.chebyshev(mon.pos, player.pos)
	var hp_pct := float(mon.hp) / float(maxi(1, mon.stat("max_hp")))
	var pinned := mon.has_status("pinned")
	var scores: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
	# Attack: only counted when a strike is actually possible this turn.
	if sees and not pinned and Grid.is_adjacent(mon.pos, player.pos) and m.can_step(mon.pos, player.pos):
		scores[GOAL_ATTACK] = AI_WEIGHT_ATTACK
	# Flee: a wounded foe breaks contact. The score scales with how close to
	# death the monster is, so a near-dead guardian outranks protecting an ally.
	if not pinned and not mon.unique and not mon.tags.has("boss") and hp_pct < AI_FLEE_HP_PCT:
		scores[GOAL_FLEE] = AI_WEIGHT_FLEE * (1.0 - hp_pct)
	# Protect: support monsters shield an injured ally within reach.
	var is_support := mon.specials.has("protect_ally") or mon.specials.has("support_ward") or mon.specials.has("support_rally")
	if sees and not pinned and is_support and _ai_injured_ally(mon, m) != null:
		scores[GOAL_PROTECT] = AI_WEIGHT_PROTECT
	# Kite: a ranged foe holds its band instead of closing.
	if sees and not pinned and mon.specials.has("kite_ranged"):
		var r_max := int(mon.base.get("ranged_range", 5))
		if dist > 2 and dist <= r_max:
			scores[GOAL_KITE] = AI_WEIGHT_KITE
	# Flank: only the monster that is *not* the closest to the player circles;
	# the closest keeps closing, so a pack can never stall in a ring.
	if sees and not pinned and dist <= 6:
		var closest := 99
		var allies := 0
		for a in m.actors:
			if a == mon or a.is_player or not a.is_alive():
				continue
			var ad := Grid.chebyshev(a.pos, player.pos)
			if ad <= 6:
				allies += 1
				closest = mini(closest, ad)
		if allies > 0 and dist > closest:
			scores[GOAL_FLANK] = AI_WEIGHT_FLANK * float(allies)
	var best := GOAL_ATTACK
	for i in range(1, scores.size()):
		if scores[i] > scores[best]:
			best = i
	return best


## The tile `mon` should step to for `goal`, or `mon.pos` when the goal has
## no useful step (the caller then falls through to normal behaviour).
func _ai_goal_step(mon: Actor, goal: int, m: FloorMap, sees: bool) -> Vector2i:
	if mon.has_status("pinned"):
		return mon.pos
	var blocked := func(p: Vector2i) -> bool: return m.actor_at(p) != null
	match goal:
		GOAL_FLEE:
			return _ai_flee_step(mon, m)
		GOAL_PROTECT:
			var ally := _ai_injured_ally(mon, m)
			if ally == null:
				return mon.pos
			var dmap := Pathing.distance_map(m, ally.pos)
			return _ai_hazard_avoiding_step(mon, m, dmap, ally.pos, blocked)
		GOAL_KITE:
			return _ai_kite_step(mon, m, sees)
		GOAL_FLANK:
			return _ai_flank_step(mon, m)
	return mon.pos


## Nearest living ally of `mon` below half health and within 6 tiles. Uses
## only what the monster itself can perceive (its own radius, not the
## player's field of view), so the AI never acts on hidden information.
func _ai_injured_ally(mon: Actor, m: FloorMap) -> Actor:
	var best: Actor = null
	var best_d := 99
	for a in m.actors:
		if a == mon or a.is_player or not a.is_alive():
			continue
		if a.hp * 2 >= a.stat("max_hp"):
			continue
		var d := Grid.chebyshev(mon.pos, a.pos)
		if d <= 6 and d < best_d:
			best_d = d
			best = a
	return best


## Weighted escape step (T2.1). A bounded hazard-aware Dijkstra from the
## monster scores every tile within `AI_FLEE_RADIUS` as
## `4 * distance_from_player - escape_cost`, so a vulnerable foe walks around
## a lethal tile when a detour exists, and an immune one cuts straight
## through (its penalty is 0). The first step of the winning route is taken,
## which is what makes cornering and detours look deliberate rather than
## greedy.
func _ai_flee_step(mon: Actor, m: FloorMap) -> Vector2i:
	var away := player_distance_map()
	var occ := {}
	for a in m.actors:
		if a != mon and a.is_alive():
			occ[a.pos] = true
	var parents: Dictionary = {}
	var cost_fn := func(p: Vector2i) -> int:
		if occ.has(p):
			return -1
		return _ai_hazard_penalty(m, mon, p)
	var esc := Pathing.local_weighted_distance_map(m, mon.pos, AI_FLEE_RADIUS, cost_fn, parents)
	var side := AI_FLEE_RADIUS * 2 + 1
	var ox := mon.pos.x - AI_FLEE_RADIUS
	var oy := mon.pos.y - AI_FLEE_RADIUS
	var best := mon.pos
	var best_score := 0
	var found := false
	for ly in side:
		var wy := oy + ly
		if wy < 0 or wy >= m.height:
			continue
		for lx in side:
			var wx := ox + lx
			if wx < 0 or wx >= m.width:
				continue
			var d := esc[ly * side + lx]
			if d <= 0:
				continue
			var away_d := away[wy * m.width + wx]
			if away_d < 0:
				away_d = AI_FLEE_RADIUS * 2
			var score := away_d * 4 - d
			if not found or score > best_score:
				found = true
				best_score = score
				best = Vector2i(wx, wy)
	if not found or best == mon.pos:
		return mon.pos
	# Walk the parent chain back to the monster to get the first step; if the
	# chain does not lead home the search was truncated, so take no step.
	var step := best
	var guard := 0
	var reached := false
	while parents.has(step) and guard < AI_FLEE_RADIUS * AI_FLEE_RADIUS * 4 + 16:
		var prev: Vector2i = parents[step]
		if prev == mon.pos:
			reached = true
			break
		step = prev
		guard += 1
	if not reached or step == mon.pos or Grid.chebyshev(mon.pos, step) != 1:
		return mon.pos
	return step


## Ranged retreat that keeps line of fire on the player (T2.1).
func _ai_kite_step(mon: Actor, m: FloorMap, sees: bool) -> Vector2i:
	if not sees:
		return mon.pos
	var r_max := int(mon.base.get("ranged_range", 5))
	var dist_now := Grid.chebyshev(mon.pos, player.pos)
	var best := mon.pos
	var best_d := dist_now
	for d in Grid.DIRS_8:
		var q := mon.pos + d
		if not m.in_bounds(q) or not m.can_step(mon.pos, q) or m.actor_at(q) != null:
			continue
		var qd := Grid.chebyshev(q, player.pos)
		if qd <= best_d or qd > r_max:
			continue
		if projectile_trace(q, player.pos, r_max)["hit_actor"] != player:
			continue
		best = q
		best_d = qd
	return best


## Lateral step that spreads the pack without giving ground or closing (T2.1).
func _ai_flank_step(mon: Actor, m: FloorMap) -> Vector2i:
	var dist := Grid.chebyshev(mon.pos, player.pos)
	var best := mon.pos
	var best_spread := -1
	for d in Grid.DIRS_8:
		var q := mon.pos + d
		if not m.in_bounds(q) or not m.can_step(mon.pos, q) or m.actor_at(q) != null:
			continue
		var qd := Grid.chebyshev(q, player.pos)
		if qd > dist:
			continue
		var spread := 99
		for a in m.actors:
			if a == mon or a.is_player or not a.is_alive():
				continue
			spread = mini(spread, Grid.chebyshev(q, a.pos))
		if spread > best_spread:
			best_spread = spread
			best = q
	return best


## Extra cost of entering `p` for `mon`: 0 when the tile is harmless to it
## (no hazard, or full immunity), a positive penalty otherwise. Pure; never
## consumes RNG.
func _ai_hazard_penalty(m: FloorMap, mon: Actor, p: Vector2i) -> int:
	var t := m.get_tile(p)
	if not Tiles.is_hazard(t):
		return 0
	if t == Tiles.ASH_EMBER and mon.has_trait("cinder_born"):
		return 0
	var h: Dictionary = Ecology.HAZARDS[t]
	if int(Combat.mitigate(2, mon, String(h["damage_type"]))["damage"]) <= 0:
		return 0
	return AI_HAZARD_PENALTY


## Re-run the step through a hazard-weighted map when the plain downhill
## step lands on a tile that hurts this monster. Falls back to the original
## step when the detour offers nothing cheaper.
func _ai_hazard_avoiding_step(mon: Actor, m: FloorMap, dmap: PackedInt32Array, goal: Vector2i, blocked: Callable) -> Vector2i:
	var plain := Pathing.step_down(m, dmap, mon.pos, blocked)
	if plain == mon.pos or _ai_hazard_penalty(m, mon, plain) == 0:
		return plain
	var occ := {}
	for a in m.actors:
		if a.is_alive():
			occ[a.pos] = true
	var cost_fn := func(p: Vector2i) -> int:
		if occ.has(p):
			return -1
		return _ai_hazard_penalty(m, mon, p)
	var weighted := Pathing.weighted_distance_map(m, goal, cost_fn)
	if weighted[m.idx(plain)] == Pathing.UNREACHED:
		return plain
	var alt := Pathing.step_down(m, weighted, mon.pos, blocked)
	if alt != mon.pos and weighted[m.idx(alt)] < weighted[m.idx(plain)]:
		return alt
	return plain


func _try_monster_special(m: FloorMap, mon: Actor) -> int:
	var dist := Grid.chebyshev(mon.pos, player.pos)
	var adj := Grid.is_adjacent(mon.pos, player.pos)
	var vuln := _player_is_vulnerable()
	var turtling := _player_is_turtling()
	var cd_red := 1 if mon.flags.has("phase2") else 0
	if mon.specials.has("telegraph_slam") and dist <= 2 and rng.chance_pct(65 if turtling else 40):
		mon.flags["spec_cd"] = maxi(2, 5 - cd_red)
		mon.flags["telegraph_x"] = player.pos.x
		mon.flags["telegraph_y"] = player.pos.y
		_emit_event("telegraph", {"pos": mon.pos, "target": player.pos, "actor_name": mon.name})
		log_msg("The %s winds back a heavy blow toward (%d, %d)!" % [mon.name, player.pos.x, player.pos.y], "danger")
		return COST_WAIT
	if mon.specials.has("support_ward") and rng.chance_pct(70):
		var ally: Actor = null
		var best_score := -1
		for a in m.actors:
			if not a.is_player and a != mon and a.is_alive() and Grid.chebyshev(mon.pos, a.pos) <= 5:
				var need := (a.hp < a.stat("max_hp")) or not a.has_status("braced") or a.has_status("bleeding") or a.has_status("burning") or a.has_status("chilled") or a.has_status("sundered")
				if not need:
					continue
				var sc := (100 if a.unique else (50 if a.is_elite else 10)) + (a.stat("max_hp") - a.hp) * 2
				if sc > best_score:
					best_score = sc
					ally = a
		if ally != null:
			mon.flags["spec_cd"] = maxi(2, 5 - cd_red)
			apply_status(ally, "braced")
			ally.hp = mini(ally.stat("max_hp"), ally.hp + 3 + depth / 2)
			for neg in ["bleeding", "burning", "chilled", "sundered"]:
				if ally.has_status(neg):
					_remove_status(ally, neg)
					break
			log_msg("The %s wards and mends the %s." % [mon.name, ally.name], "danger")
			return COST_WAIT
	if mon.specials.has("support_rally") and rng.chance_pct(65):
		var rallied := 0
		for a in m.actors:
			if not a.is_player and a != mon and a.is_alive() and Grid.chebyshev(mon.pos, a.pos) <= 5:
				a.awake = true
				_remember_player(a)
				apply_status(a, "apostate_focus")
				if a.hp < a.stat("max_hp"):
					a.hp = mini(a.stat("max_hp"), a.hp + 2)
				rallied += 1
		if rallied > 0:
			mon.flags["spec_cd"] = maxi(2, 6 - cd_red)
			log_msg("The %s rallies %d nearby companion%s!" % [mon.name, rallied, "" if rallied == 1 else "s"], "danger")
			return COST_WAIT
	if mon.specials.has("lay_hazard") and dist <= 4 and rng.chance_pct(45):
		var step := Grid.sign_vec(player.pos - mon.pos)
		var hp_tile := mon.pos + step
		if m.get_tile(hp_tile) == Tiles.FLOOR and hp_tile != player.pos and m.portal_at(hp_tile).is_empty():
			mon.flags["spec_cd"] = maxi(2, 5 - cd_red)
			var dtype := mon.melee_damage_type()
			var htile := Tiles.ASH_EMBER if dtype == "fire" else (Tiles.RIME_ICE if dtype == "cold" else (Tiles.SOLAR_GLARE if dtype == "radiant" else Tiles.MIASMA))
			m.set_tile(hp_tile, htile)
			log_msg("The %s scatters %s across the flagstones!" % [mon.name, Tiles.NAMES[htile]], "danger")
			return COST_WAIT
	if mon.specials.has("judgment_nova") and dist <= 2 and rng.chance_pct(60 if (vuln or turtling) else 45):
		mon.flags["spec_cd"] = maxi(2, 7 - cd_red)
		var raw := Dice.roll("1d6", rng) + maxi(1, depth / 2)
		var mit := Combat.mitigate(raw, player, "radiant")
		log_msg("The %s calls down a Judgment Nova for %d (radiant)!" % [mon.name, int(mit["damage"])], "danger")
		apply_damage(player, int(mit["damage"]), mon.name, "radiant", true)
		if player.is_alive():
			apply_status(player, "exposure")
		return COST_WAIT
	if adj:
		return -1
	if mon.specials.has("pull_chain") and not player.has_status("pinned") and dist >= 2 and dist <= 4 and rng.chance_pct(75 if (vuln or turtling) else 45):
		var tr_pull := projectile_trace(mon.pos, player.pos, 4)
		if tr_pull["hit_actor"] == player:
			var pull_dir := Grid.sign_vec(mon.pos - player.pos)
			var dest := player.pos + pull_dir
			if m.can_step(player.pos, dest) and m.actor_at(dest) == null:
				mon.flags["spec_cd"] = maxi(2, 5 - cd_red)
				player.pos = dest
				_on_actor_enter_tile(player, dest)
				if player.is_alive():
					apply_status(player, "pinned")
				update_fov()
				log_msg("The %s yanks a chain and drags you closer!" % mon.name, "danger")
				return COST_ATTACK
	if mon.specials.has("warren_pounce") and not mon.has_status("pinned") and dist >= 2 and dist <= 3 and rng.chance_pct(85 if vuln else 55):
		var step := Grid.sign_vec(player.pos - mon.pos)
		var dest := mon.pos
		for _s in 2:
			var q := dest + step
			if q == player.pos or not m.can_step(dest, q) or m.actor_at(q) != null:
				break
			dest = q
		if Grid.is_adjacent(dest, player.pos) and m.can_step(dest, player.pos):
			mon.pos = dest
			mon.flags["spec_cd"] = maxi(2, 6 - cd_red)
			log_msg("The %s pounces across the stone!" % mon.name, "danger")
			_attack(mon, player)
			return COST_ATTACK
	var r_max := int(mon.base.get("ranged_range", 5))
	if dist > r_max:
		return -1
	var tr := projectile_trace(mon.pos, player.pos, r_max)
	if tr["hit_actor"] != player:
		return -1
	var rdice := String(mon.base.get("ranged_damage", mon.damage_dice()))
	var dtype := ""
	var sid := ""
	var cd := 4
	var label := "strikes"
	var drain_res := false
	var combo_prio := false
	if mon.specials.has("cinder_bolt") and player.has_status("chilled"):
		dtype = "fire"; sid = "burning"; cd = 4; label = "casts a cinder bolt at"; combo_prio = true
	elif mon.specials.has("grave_chill") and player.has_status("burning"):
		dtype = "cold"; sid = "chilled"; cd = 4; label = "breathes grave-frost at"; combo_prio = true
	elif mon.specials.has("drain_resource"):
		dtype = "void"; sid = "demanded"; cd = 5; label = "drains your resolve with a void bolt at"; drain_res = true
	elif mon.specials.has("iron_shackle"):
		dtype = "physical"; sid = "pinned"; cd = 6; label = "hurls an iron shackle at"
	elif mon.specials.has("cinder_bolt"):
		dtype = "fire"; sid = "burning"; cd = 4; label = "casts a cinder bolt at"
	elif mon.specials.has("grave_chill"):
		dtype = "cold"; sid = "chilled"; cd = 4; label = "breathes grave-frost at"
	elif mon.specials.has("void_bolt"):
		dtype = "void"; sid = "hexed"; cd = 4; label = "casts a void spike at"
	elif mon.specials.has("solar_bolt"):
		dtype = "radiant"; cd = 4; label = "looses a false-sun bolt at"
	elif mon.specials.has("ranged_shot"):
		dtype = "physical"; cd = 2; label = "fires a bolt at"
	else:
		return -1
	var fire_pct := 90 if combo_prio else (80 if vuln else (70 if turtling else 65))
	if not rng.chance_pct(fire_pct):
		return -1
	mon.flags["spec_cd"] = maxi(2, cd - cd_red)
	var res := Combat.resolve_ranged(mon, player, dist, rdice, 0, 0, dtype, rng)
	if not res["hit"]:
		log_msg("The %s %s you and misses%s." % [mon.name, label, _miss_suffix(res, true)], "combat")
		return COST_ATTACK
	var dmg := int(res["damage"])
	log_msg("The %s %s you for %d%s!" % [mon.name, label, dmg, _combat_note(res)], "danger")
	if drain_res and player.resource > 0:
		player.resource = maxi(0, player.resource - 2)
		log_msg("Your %s drains by 2!" % player.resource_label().to_lower(), "danger")
	apply_damage(player, dmg, mon.name, dtype, true)
	if player.is_alive() and sid != "" and rng.chance_pct(70):
		apply_status(player, sid)
	return COST_ATTACK


func player_distance_map() -> PackedInt32Array:
	if _player_dist_pos != player.pos:
		_player_dist = Pathing.distance_map(current_floor(), player.pos)
		_player_dist_pos = player.pos
	return _player_dist


# ---------------------------------------------------------------- combat

func _attack(attacker: Actor, defender: Actor) -> void:
	defender.awake = true
	if attacker.is_player and not defender.is_player:
		_remember_player(defender)
	var r := Combat.resolve(attacker, defender, rng)
	var who := "You" if attacker.is_player else "The %s" % attacker.name
	var whom := "you" if defender.is_player else "the %s" % defender.name
	if not r["hit"]:
		_emit_event("melee_miss", {"actor_id": attacker.id, "from": attacker.pos, "to": defender.pos, "is_player": attacker.is_player})
		if attacker.is_player:
			player_missed_once = true
		log_msg("%s miss%s %s%s." % [who, "" if attacker.is_player else "es", whom, _miss_suffix(r, defender.is_player)], "combat")
		return
	var verb := "hit" if attacker.is_player else "hits"
	if r["sneak"]:
		verb = "strike unseen at" if attacker.is_player else "strikes unseen at"
	var dtype := String(r.get("type", "physical"))
	var hit_dmg := int(r["damage"])
	_emit_event("melee_hit", {"actor_id": attacker.id, "from": attacker.pos, "to": defender.pos, "amount": hit_dmg, "dmg_type": dtype, "crit": bool(r["crit"]), "is_player": attacker.is_player})
	var note := _combat_note(r)
	if hit_dmg > 0 and not attacker.is_player and attacker.specials.has("ambusher") and not attacker.flags.has("ambush_spent"):
		attacker.flags["ambush_spent"] = 1
		hit_dmg += 3
		log_msg("%s strikes from concealment!" % who, "danger")
		if defender.is_alive():
			apply_status(defender, "bleeding")
	if hit_dmg > 0 and not attacker.is_player and (defender.has_status("sundered") or defender.has_status("exposure") or defender.has_status("pinned") or defender.has_status("entangled")):
		if attacker.specials.has("exploit_status"):
			hit_dmg += 3
			log_msg("%s exploits your exposed guard!" % who, "danger")
		elif attacker.is_elite or attacker.unique or int(attacker.base.get("speed", 100)) >= 115:
			hit_dmg += 1
	log_msg("%s %s %s for %d%s." % [who, verb, whom, hit_dmg, note], "danger" if defender.is_player else "combat")
	if attacker.is_player and attacker.resource_kind() == "poise" and (bool(r["crit"]) or bool(r["sneak"])):
		attacker.resource = mini(attacker.max_resource(), attacker.resource + 1)
	apply_damage(defender, hit_dmg, attacker.name, dtype)
	if hit_dmg > 0 and attacker.is_player and defender.is_alive():
		var w := attacker.equipped("weapon")
		if w != null:
			var st := w.effective_status(db)
			if st != "":
				apply_status(defender, st)
	if not attacker.is_player and defender.is_player and defender.is_alive():
		for ctag in CHAIN_TAGS:
			if attacker.tags.has(ctag):
				var csid := String(CHAIN_TAGS[ctag]["status"])
				if not defender.has_status(csid) and rng.chance_pct(int(CHAIN_TAGS[ctag]["pct"])):
					_chain_hit(csid)
		if attacker.specials.has("leech_bite") and rng.chance_pct(35):
			attacker.hp = mini(attacker.stat("max_hp"), attacker.hp + 2)
			apply_status(defender, "bleeding")


func _trigger_boss_phase2(m: FloorMap, mon: Actor, sees: bool) -> void:
	mon.flags["phase2"] = 1
	mon.flags["spec_cd"] = 0
	for clr in ["sundered", "bleeding", "chilled"]:
		_remove_status(mon, clr)
	mon.base["speed"] = int(mon.base.get("speed", 100)) + 10
	mon.base["bonus_damage"] = int(mon.base.get("bonus_damage", 0)) + 1
	_emit_event("boss_phase2", {"pos": mon.pos, "actor_name": mon.name})
	var bid := mon.template_id
	match bid:
		"choir_cantor_prime", "cantor_helios_prime":
			# Blinding Choir: floods adjacent tiles with solar glare & narrows sight if exposed.
			for d in Grid.DIRS_8:
				var q := mon.pos + d
				if m.in_bounds(q) and m.get_tile(q) == Tiles.FLOOR:
					m.set_tile(q, Tiles.SOLAR_GLARE)
			if sees:
				apply_status(player, "exposure")
				_chain_hit("perception_fog")
				update_fov()
			log_msg("The %s unleashes a Blinding Choir — step out of the glare!" % mon.name, "danger")
		"master_smelter_prosay", "forge_warden_cyrus":
			# Slag Breach: ignites floor around the boss and immediately telegraphs a crushing slam.
			for d in Grid.DIRS_8:
				var q := mon.pos + d
				if m.in_bounds(q) and m.get_tile(q) == Tiles.FLOOR:
					m.set_tile(q, Tiles.ASH_EMBER)
			if sees:
				mon.flags["telegraph_x"] = player.pos.x
				mon.flags["telegraph_y"] = player.pos.y
				_emit_event("telegraph", {"pos": player.pos, "target": player.pos, "actor_name": mon.name})
			log_msg("The %s ruptures the floor in molten slag and winds up a crushing blow!" % mon.name, "danger")
		"iron_auditor", "commander_voss", "marshal_krell":
			# Audit Lockdown: shackles the player's footing and rallies defensive posture.
			if sees:
				apply_status(player, "pinned")
				apply_status(player, "sundered")
			apply_status(mon, "braced")
			log_msg("The %s declares Audit Lockdown — your footing is pinned and your guard sundered!" % mon.name, "danger")
		"binder_malakor", "chapel_penitent_warden":
			# Unwritten Seam: spreads miasma and siphons class resource.
			for d in Grid.DIRS_8:
				var q := mon.pos + d
				if m.in_bounds(q) and m.get_tile(q) == Tiles.FLOOR:
					m.set_tile(q, Tiles.MIASMA)
			if sees and player.resource > 0:
				player.resource = maxi(0, player.resource - 3)
			log_msg("The %s tears open an Unwritten Seam — miasma floods the room and drains your focus!" % mon.name, "danger")
		"decreer_octavius":
			# False Decree: surges Subjugation and wards the boss behind golden decree.
			subjugation = mini(chain_limit(), subjugation + 2)
			apply_status(mon, "iron_skin")
			_emit_event("subjugation", {"pos": player.pos, "value": subjugation, "limit": chain_limit()})
			log_msg("The %s stamps a False Decree — Subjugation surges and iron skin locks into place!" % mon.name, "danger")
		"preliator_sentinel":
			# The Final Audit: glare cross, narrowing fog, and an immediate telegraphed blow.
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
				var q: Vector2i = mon.pos + d
				if m.in_bounds(q) and m.get_tile(q) == Tiles.FLOOR:
					m.set_tile(q, Tiles.SOLAR_GLARE)
			if sees:
				_chain_hit("perception_fog")
				update_fov()
				mon.flags["telegraph_x"] = player.pos.x
				mon.flags["telegraph_y"] = player.pos.y
				_emit_event("telegraph", {"pos": player.pos, "target": player.pos, "actor_name": mon.name})
			log_msg("The Preliator Sentinel opens THE FINAL AUDIT — evade the marked strike!", "danger")
		"jailer_of_the_seventh":
			# Rime Lockdown: freezes nearby floor into brittle ice and chills you.
			for d in Grid.DIRS_8:
				var q := mon.pos + d
				if m.in_bounds(q) and m.get_tile(q) == Tiles.FLOOR:
					m.set_tile(q, Tiles.RIME_ICE)
			if sees:
				apply_status(player, "chilled")
			log_msg("The %s frosts the floor in bitter rime — watch your step!" % mon.name, "danger")
		_:
			log_msg("The %s drops all restraint and surges into a desperate fury!" % mon.name, "danger")


func _apply_damage_combos(target: Actor, amount: int, dmg_type: String) -> int:
	var m := current_floor()
	var tile := m.get_tile(target.pos) if m != null and m.in_bounds(target.pos) else Tiles.FLOOR
	var combo_tag := ""
	# Status + Element combos
	if dmg_type == "fire" and target.has_status("chilled"):
		_remove_status(target, "chilled")
		amount += 4
		apply_status(target, "sundered")
		combo_tag = "thermal_shock"
		log_msg("Thermal shock shatters the frost on %s!" % ("you" if target.is_player else "the " + target.name), "combat")
	elif dmg_type == "cold" and target.has_status("burning"):
		_remove_status(target, "burning")
		amount += 3
		apply_status(target, "perception_fog")
		combo_tag = "steam_burst"
		log_msg("Scalding steam erupts around %s!" % ("you" if target.is_player else "the " + target.name), "combat")
	elif dmg_type == "fire" and target.has_status("bleeding"):
		_remove_status(target, "bleeding")
		amount += 2
		combo_tag = "cauterize"
		log_msg("Fire cauterizes %s wounds!" % ("your" if target.is_player else "the " + target.name + "'s"), "combat")
	elif dmg_type == "void" and target.has_status("false_light"):
		amount += 3
		for s in target.statuses:
			if s["id"] == "false_light":
				s["turns"] = int(s["turns"]) - 3
				if int(s["turns"]) <= 0:
					_remove_status(target, "false_light")
					apply_status(target, "reckoning")
				break
		combo_tag = "fracture_light"
		log_msg("Void fractures the False Light!", "danger" if target.is_player else "combat")
	elif dmg_type == "radiant" and target.has_status("hexed"):
		_remove_status(target, "hexed")
		amount += 4
		combo_tag = "seal_break"
		log_msg("Counterfeit light shatters the hex on %s!" % ("you" if target.is_player else "the " + target.name), "combat")
	elif dmg_type == "void" and target.has_status("exposure"):
		amount += 4
		combo_tag = "void_eclipse"
		log_msg("Void bites deep into exposed flesh!", "danger" if target.is_player else "combat")
	# Tile + Element reactions (NetHack / DCSS systemic discovery)
	if m != null and m.in_bounds(target.pos):
		if dmg_type == "fire" and tile == Tiles.MIASMA:
			m.set_tile(target.pos, Tiles.ASH_EMBER)
			amount += 5
			combo_tag = "miasma_ignition"
			log_msg("Fire ignites the miasma cloud in a roaring flash!", "danger" if target.is_player else "combat")
		elif dmg_type == "cold" and tile == Tiles.ASH_EMBER:
			m.set_tile(target.pos, Tiles.FLOOR)
			apply_status(target, "perception_fog")
			combo_tag = "quench_steam"
			log_msg("Cold quenches the embers in blinding steam!", "combat")
		elif dmg_type == "physical" and tile == Tiles.RIME_ICE and amount > 1:
			m.set_tile(target.pos, Tiles.WATER_SHALLOW)
			amount += 3
			combo_tag = "ice_shatter"
			log_msg("The blow shatters the brittle ice beneath %s!" % ("you" if target.is_player else "the " + target.name), "combat")
		elif dmg_type == "radiant" and tile == Tiles.WATER_SHALLOW:
			apply_status(target, "exposure")
			combo_tag = "water_glare"
			log_msg("Radiant glare bounces sharply off the cistern water!", "combat")
	if combo_tag != "":
		_emit_event("combo", {"pos": target.pos, "combo": combo_tag, "dmg_type": dmg_type})
	return amount


func apply_damage(target: Actor, amount: int, source: String, dmg_type: String = "physical", is_ranged_or_special: bool = false) -> void:
	if amount <= 0 and dmg_type != "physical":
		log_msg("%s resists completely." % ("You" if target.is_player else "The " + target.name), "info")
		return
	if not target.is_player and dmg_type == "physical" and amount > 1:
		for a in current_floor().actors:
			if not a.is_player and a != target and a.is_alive() and a.specials.has("protect_ally") and Grid.is_adjacent(a.pos, target.pos):
				amount = maxi(1, amount - 2)
				log_msg("The %s shields the %s!" % [a.name, target.name], "info")
				break
	if dmg_type == "cold" and amount > 0 and current_floor().get_tile(target.pos) == Tiles.WATER_SHALLOW:
		amount = maxi(1, int(roundf(float(amount) * 1.25)))
	if is_ranged_or_special and target.is_player and target.has_trait("bulwark_stance") and amount > 1 and (target.has_status("braced") or int(target.flags.get("wait_turn", -1)) == turns):
		amount = maxi(1, amount * 3 / 4)
	amount = _apply_damage_combos(target, amount, dmg_type)
	if telemetry != null:
		telemetry.on_damage(self, target, amount, source, dmg_type)
	# Conduct (T1.5): any health the player actually loses ends "no damage".
	if target.is_player and amount > 0:
		conduct_no_damage = false
	_emit_event("damage", {"pos": target.pos, "amount": amount, "dmg_type": dmg_type, "is_player": target.is_player})
	target.hp -= amount
	if target.hp > 0:
		# Adaptive ward (difficulty pass): named bosses at depth >= 3 only.
		# Three consecutive hits of one damage type raise that resist by
		# 25% (cap 75); the log names it, and switching type resets the
		# streak, so single-type builds (e.g. void Serpent's Recurver)
		# must adapt tactics rather than being flatly immunised.
		if not target.is_player and amount > 0 and depth >= 3 and target.unique:
			var last_dt := String(target.flags.get("last_dmg_type", ""))
			var streak := int(target.flags.get("same_dmg_streak", 0)) + 1 if last_dt == dmg_type else 1
			target.flags["last_dmg_type"] = dmg_type
			if streak >= 3:
				target.flags["same_dmg_streak"] = 0
				var cur_r := int(target.resists.get(dmg_type, 0))
				var adaptations := int(target.flags.get("ward_adaptations", 0))
				if cur_r < 75 and adaptations < 2:
					target.flags["ward_adaptations"] = adaptations + 1
					target.flags["adapted_type"] = dmg_type
					target.resists[dmg_type] = mini(75, cur_r + 25)
					_emit_event("combo", {"pos": target.pos, "combo": "ward_adapt", "dmg_type": dmg_type})
					log_msg("The %s adapts its ward against %s!" % [target.name, dmg_type], "danger")
			else:
				target.flags["same_dmg_streak"] = streak
		if target.is_player and target.resource_kind() == "stamina":
			target.resource = mini(target.max_resource(), target.resource + 1)
		return
	if target.is_player:
		if target.has_trait("deathless") and not _deathless_spent(target):
			target.flags["deathless_" + str(depth)] = 1
			target.hp = 1
			for sid in ["bleeding", "isolation", "perception_fog"]:
				_remove_status(target, sid)
			target.statuses.append({"id": "braced", "turns": 3})
			log_msg("Death reaches for you and finds you already filed. You stand back up.", "good")
			return
		target.hp = 0
		state = State.DEAD
		death_cause = source
		if telemetry != null:
			telemetry.on_death(self)
		_emit_event("death", {"pos": target.pos, "cause": source})
		log_msg("You die. The record closes over you.", "danger")
		return
	_kill_monster(target)


func _deathless_spent(a: Actor) -> bool:
	return a.flags.has("deathless_" + str(depth))


func _kill_monster(mon: Actor) -> void:
	var m := current_floor()
	m.actors.erase(mon)
	log_msg("The %s is destroyed." % mon.name, "good")
	if mon.tags.has("boss") or mon.tags.has("guardian"):
		_record_equipped_bio("Slew %s in Sphere %d" % [mon.name, depth])
	if mon.tags.has("auditor_hunter"):
		auditor_slain = true
		auditor_active = false
		log_msg("The Auditor-Hunter dissolves; your burned oath will trouble you no more.", "lore")
	_tel("boss_kill" if mon.tags.has("boss") else ("elite_kill" if mon.is_elite else "kill"), mon.template_id)
	var sp := db.get_def("species", player.species_id)
	gain_xp(int(roundf(mon.xp_value * float(sp.get("xp_mult", 1.0)))))
	_thread_event("boss", mon.template_id)
	_thread_event("kill_monster", mon.template_id)
	if mon.flags.has("super_mob_artifact"):
		var sart := String(mon.flags["super_mob_artifact"])
		if Cosmology.claim_artifact(self, sart, "aspect_defeated"):
			log_msg("The defeated aspect drops a relic tied to its legend!", "lore")
	if player.has_trait("soul_siphon") and not player.has_status("isolation"):
		var heal := 1 + maxi(0, player.stat("will") / 2) + player.talent_rank("alchemical_restraint")
		player.hp = mini(player.stat("max_hp"), player.hp + heal)
	if player.resource_kind() == "resonance":
		player.resource = mini(player.max_resource(), player.resource + 2)
	if mon.is_elite or mon.tags.has("boss"):
		var fd := current_floor_def()
		var table: Array = fd.get("item_table", [])
		var drop: Item = null
		if mon.tags.has("boss") and rng.chance_pct(30):
			drop = _maybe_artifact_drop()
		if drop == null and not table.is_empty():
			drop = _new_item(rng.pick_weighted(table))
			Affixes.roll_equipment(drop, db, depth, rng, true)
		if drop != null:
			drop.pos = mon.pos
			m.items.append(drop)
			log_msg("The %s drops a %s." % [mon.name, item_name(drop)], "good")
	if mon.tags.has("guardian") and m.exit_pos.x >= 0 and m.get_tile(m.exit_pos) == Tiles.DOOR_SEALED:
		m.set_tile(m.exit_pos, Tiles.DOOR_OPEN)
		_player_dist_pos = Vector2i(-99999, -99999)
		_emit_event("seal_break", {"pos": m.exit_pos, "method": "unwritten_door"})
		log_msg("The Sentinel falls. Somewhere a seal that was never written down gives way.", "lore")
		log_msg("The Unwritten Door stands open.", "good")


# ---------------------------------------------------------------- progression

static func xp_for_level(lvl: int) -> int:
	# Total XP needed to reach `lvl`: 16 x the triangular number of (lvl - 1).
	# Was 15. Part of the progression pacing pass (even-level talent points,
	# tier 2 at level 3, tier 3 at level 6): the whole sweep was measured on
	# the `talentdev` dev salt (256 runs each, same seeds) — see
	# balance/CHANGES.md — and 16 keeps both levers while landing bot wins at
	# 29.3% against the 48.8% baseline (15 -> 35.2%, 17 -> 26.2%, 18 -> 25.4%,
	# 25 -> 15.6%, which overshot).
	var n := lvl - 1
	return 16 * n * (n + 1) / 2


func gain_xp(amount: int) -> void:
	if amount <= 0:
		return
	if apotheosis >= APOTHEOSIS_THRESHOLD:
		if not player.flags.has("apotheosis_warned"):
			player.flags["apotheosis_warned"] = 1
			log_msg("The record no longer measures you; you have begun to write it.", "lore")
		return
	player.xp += amount
	while player.xp >= xp_for_level(player.level + 1):
		player.level += 1
		var sp := db.get_def("species", player.species_id)
		var cl := db.get_def("classes", player.class_id)
		var gain := int(cl["hp_per_level"]) + int(sp["hp_per_level"])
		player.base["max_hp"] = int(player.base["max_hp"]) + gain
		if player.level % 2 == 1:
			player.base["accuracy"] = int(player.base["accuracy"]) + 1
		player.stat_points += 1
		# Talent points arrive on 2 of every 3 levels (2, 3, 5, 6, 8, 9, 11, 12)
		# so players actually reach Tier 2-3 actives across a 7-sphere run.
		var talent_gain := 1 if player.level % 3 != 1 else 0
		if player.has_trait("adaptable") and (player.level == 4 or player.level == 7):
			talent_gain += 1
		player.talent_points += talent_gain
		player.resource = mini(player.max_resource(), player.resource + maxi(2, player.max_resource() / 2))
		player.hp = mini(player.stat("max_hp"), player.hp + gain)
		_emit_event("level_up", {"level": player.level, "pos": player.pos})
		var gains: Array[String] = ["+%d max health" % gain, "+1 stat"]
		if player.level % 2 == 1:
			gains.append("+1 accuracy")
		if talent_gain > 0:
			gains.append("+1 talent" if talent_gain == 1 else "+%d talents" % talent_gain)
		log_msg("You reach level %d. (%s)" % [player.level, ", ".join(gains)], "good")


# ---------------------------------------------------------------- items

func _can_carry(a: Actor, it: Item) -> bool:
	if bool(it.def(db).get("stackable", false)):
		for own in a.inventory:
			if own.template_id == it.template_id:
				return true
	return a.inventory.size() < Actor.INVENTORY_LIMIT


func _add_to_inventory(a: Actor, it: Item) -> void:
	if bool(it.def(db).get("stackable", false)):
		for own in a.inventory:
			if own.template_id == it.template_id:
				own.quantity += it.quantity
				return
	a.inventory.append(it)


func _consume(a: Actor, it: Item, index: int) -> void:
	var d := it.def(db)
	match String(d["effect"]):
		"heal":
			var sp := db.get_def("species", a.species_id) if a.is_player else {}
			var alch_mult := 1.10 if (a.is_player and a.has_trait("alchemical_potency")) else 1.0
			var amount := maxi(1, int(roundf(Dice.roll(String(d["heal"]), rng) * float(sp.get("heal_mult", 1.0)) * alch_mult)))
			var before := a.hp
			a.hp = mini(a.stat("max_hp"), a.hp + amount)
			log_msg("You use the %s and recover %d health." % [d["name"], a.hp - before], "good")
			if a.is_player:
				_contract_event("heal_item")
				_check_covenant_taboos("heal_item")
		"status":
			log_msg("You drink the %s." % d["name"], "info")
			if String(d["status"]) == "false_light":
				apotheosis += 2
				if a.is_player:
					_check_covenant_taboos("false_light")
			apply_status(a, String(d["status"]))
			if a.is_player and it.template_id == "almoners_ration":
				_contract_event("heal_item")
	it.quantity -= 1
	if it.quantity <= 0:
		a.inventory.remove_at(index)


# ---------------------------------------------------------------- queries for UI and tools

func visible_hostiles() -> Array[Actor]:
	var out: Array[Actor] = []
	var m := current_floor()
	for a in m.actors:
		if not a.is_player and a.is_alive() and m.is_visible(a.pos):
			out.append(a)
	return out


func describe_at(p: Vector2i) -> String:
	var m := current_floor()
	if not m.is_explored(p):
		return "You have not seen that place."
	if m.is_visible(p):
		var a := m.actor_at(p)
		if a == player:
			return "You: %s %s, level %d. %d/%d health." % [db.get_def("species", player.species_id)["name"], db.get_def("classes", player.class_id)["name"], player.level, player.hp, player.stat("max_hp")]
		if a != null:
			var d := db.get_def("monsters", a.template_id)
			var hurt := float(a.hp) / float(a.stat("max_hp"))
			var cond := "unhurt" if hurt >= 1.0 else ("wounded" if hurt > 0.5 else ("badly wounded" if hurt > 0.2 else "near death"))
			var aware := "" if a.awake else " It has not noticed you."
			var rank_tag := " [Boss]" if a.tags.has("boss") else (" [Elite]" if a.is_elite else "")
			var r_notes: PackedStringArray = []
			for dt in ContentSchema.DAMAGE_TYPES:
				var rv := a.resist(dt)
				if rv != 0:
					r_notes.append("%s %+d%%" % [dt.capitalize(), rv])
			var r_str := (" Resists: %s." % ", ".join(r_notes)) if not r_notes.is_empty() else ""
			return "%s%s (%s, %d%% to hit). %s%s%s" % [a.name.capitalize(), rank_tag, cond, Combat.hit_chance(player, a), d["description"], r_str, aware]
		var its := m.items_at(p)
		if not its.is_empty():
			var desc := String(its[0].def(db)["description"]) if is_item_identified(its[0]) else "Unidentified; pick up, equip, or read a scroll of witness."
			return "%s: %s" % [item_name(its[0]).capitalize(), desc]
		var feat := m.revealed_feature_at(p)
		if not feat.is_empty():
			return "%s: %s" % [Ecology.label(feat), Ecology.description(feat)]
	var feat_mem := m.revealed_feature_at(p)
	if not feat_mem.is_empty():
		return "%s." % Ecology.label(feat_mem)
	var pt := m.portal_at(p)
	if not pt.is_empty():
		return "Passage to %s." % String(pt.get("label", pt.get("target", "")))
	return "%s." % String(Tiles.NAMES.get(m.get_tile(p), "unknown")).capitalize()


func _describe_floor_here() -> void:
	var m := current_floor()
	var t := m.get_tile(player.pos)
	var feat := m.revealed_feature_at(player.pos)
	if not feat.is_empty() and Ecology.is_interactive(feat):
		log_msg("Here stands: %s (use or tap to interact)." % Ecology.label(feat), "lore")
	var its := m.items_at(player.pos)
	if its.size() == 1:
		log_msg("You see here: %s." % item_name(its[0]))
	elif its.size() > 1:
		log_msg("Several things lie here.")
	var pt := m.portal_at(player.pos)
	if not pt.is_empty():
		log_msg("Passage to %s (press Enter or tap to cross)." % String(pt.get("label", pt.get("target", ""))), "lore")
		return
	match t:
		Tiles.STAIRS_DOWN:
			log_msg("Stairs lead down.")
		Tiles.STAIRS_UP:
			if depth > 1:
				log_msg("Stairs lead up.")


func _win() -> void:
	turns += 1
	state = State.WON
	var vic := victory_kind()
	_tel("victory", String(vic["id"]))
	_emit_event("victory", {"pos": player.pos, "ending": String(vic["id"])})
	if String(vic["id"]) == "by_decree":
		log_msg("The Unwritten Door opens and accepts your seal. You won. That is the problem.", "lore")
	else:
		log_msg("You step through the Unwritten Door, into a dark the Architect never mapped.", "lore")


func victory_kind() -> Dictionary:
	if apotheosis >= APOTHEOSIS_THRESHOLD:
		return {
			"id": "by_decree",
			"title": "Victory: By Decree",
			"epitaph": "You won. That's the problem. The Unwritten Door opens and accepts your seal; a smaller Rex Mundi wears your face.",
		}
	if way_serpent > way_return:
		return {
			"id": "serpent",
			"title": "Victory: The Serpent's Way",
			"epitaph": "You leave by the Serpent's seam—carrying the stolen key, uncounted and unanswered.",
		}
	if way_return > way_serpent:
		return {
			"id": "return",
			"title": "Victory: The Way of Return",
			"epitaph": "You leave by the Way of Return—empty-handed, oriented, and outside the ledger.",
		}
	return {
		"id": "unwritten",
		"title": "You passed through the Unwritten Door.",
		"epitaph": "The Sentinel is unmade and the door the Architect never wrote down stands behind you. Beyond it is a dark that is yours.",
	}


func named_loss() -> Dictionary:
	if player.has_status("false_light") or player.has_status("reckoning"):
		return {
			"id": "gilded",
			"title": "Gilded",
			"epitaph": "The False Light collected in full. Your name is entered in gold ink.",
		}
	if player.has_status("dissolution") or player.has_status("isolation") or player.has_status("exposure") or player.has_status("perception_fog"):
		return {
			"id": "fluent",
			"title": "Fluent",
			"epitaph": "You learned the Dominion's grammar too well; its chains closed before you could step free.",
		}
	return {
		"id": "catalogued",
		"title": "Catalogued",
		"epitaph": "The record closes over you. Another tithe number filed beneath Terra Tenebrae.",
	}


# ---------------------------------------------------------------- persistence

func to_dict() -> Dictionary:
	var fl := {}
	for fid in floors:
		fl[String(fid)] = (floors[fid] as FloorMap).to_dict()
	return {
		"save_version": SAVE_VERSION,
		"content": db.fingerprint(),
		"seed": str(run_seed),
		"difficulty": difficulty,
		"depth": depth, "floor_id": floor_id,
		"atlas": atlas.duplicate(true),
		"visited_floors": visited_floors.duplicate(),
		"max_sphere_reached": max_sphere_reached,
		"time": time, "turns": turns,
		"state": int(state), "cause": death_cause,
		"apotheosis": apotheosis, "way_serpent": way_serpent, "way_return": way_return,
		"next_id": next_entity_id,
		"id_known": id_known.duplicate(true),
		"subjugation": subjugation, "contract": contract,
		"contract_progress": contract_progress, "contract_log": contract_log.duplicate(true),
		"id_aliases": id_aliases.duplicate(true),
		"uniques": spawned_uniques.duplicate(),
		"npc_standing": npc_standing.duplicate(true),
		"faction_flags": faction_flags.duplicate(true),
		"npcs_met": npcs_met.duplicate(),
		"threads_state": threads_state.duplicate(true),
		"cosmology_state": cosmology_state.duplicate(true) if not cosmology_state.is_empty() else Cosmology.empty_state(run_seed),
		"covenants_state": covenants_state.duplicate(true),
		"rivals_state": rivals_state.duplicate(true) if not rivals_state.is_empty() else Rivals.empty_state(run_seed),
		"desperation": {
			"burned": oath_burn_used,
			"auditor_active": auditor_active,
			"auditor_slain": auditor_slain,
		},
		"rng": rng.get_state_string(),
		"player": player.to_dict(),
		"conduct": {
			"no_damage": conduct_no_damage,
			"no_healing": conduct_no_healing,
			"melee_only": conduct_melee_only,
		},
		"floors": fl,
		"log": messages.duplicate(true),
	}


const _LEGACY_SPINE_IDS := {
	"1": "ossuary_warrens",
	"2": "tithe_vaults",
	"3": "gilded_choir",
	"4": "false_solar_court",
	"5": "iron_scriptorium",
	"6": "chamber_of_decrees",
	"7": "sealed_stair",
}


static func _migrate(d: Dictionary) -> Dictionary:
	var out := d.duplicate(true)
	var ver := int(out.get("save_version", -1))
	if ver == 1:
		out["save_version"] = 2
		if typeof(out.get("player")) == TYPE_DICTIONARY:
			out["player"]["mask"] = out["player"].get("mask", "bare_face")
			out["player"]["mask_risk"] = int(out["player"].get("mask_risk", 0))
			if String(out["player"].get("class", "")) == "occultist" and typeof(out["player"].get("traits")) == TYPE_ARRAY:
				if not out["player"]["traits"].has("mask_stances"):
					out["player"]["traits"].append("mask_stances")
		if typeof(out.get("floors")) == TYPE_DICTIONARY:
			for k in out["floors"]:
				var fl: Variant = out["floors"][k]
				if typeof(fl) == TYPE_DICTIONARY and typeof(fl.get("actors")) == TYPE_ARRAY:
					for a in fl["actors"]:
						if typeof(a) == TYPE_DICTIONARY:
							a["mask"] = a.get("mask", "bare_face")
							a["mask_risk"] = int(a.get("mask_risk", 0))
		ver = 2
	if ver == 2:
		out["save_version"] = 3
		out["apotheosis"] = int(out.get("apotheosis", 0))
		out["way_serpent"] = int(out.get("way_serpent", 0))
		out["way_return"] = int(out.get("way_return", 0))
		ver = 3
	if ver == 3:
		out["save_version"] = 4
		if typeof(out.get("player")) == TYPE_DICTIONARY:
			var p: Dictionary = out["player"]
			p["stat_points"] = int(p.get("stat_points", 0))
			p["talent_points"] = int(p.get("talent_points", 1))
			p["resource"] = int(p.get("resource", 10))
			p["talents"] = p.get("talents", {})
			p["cooldowns"] = p.get("cooldowns", {})
			if String(p.get("species", "")) == "human" and typeof(p.get("traits")) == TYPE_ARRAY:
				if not p["traits"].has("adaptable"):
					p["traits"].append("adaptable")
		if typeof(out.get("floors")) == TYPE_DICTIONARY:
			for k in out["floors"]:
				var fl: Variant = out["floors"][k]
				if typeof(fl) == TYPE_DICTIONARY and typeof(fl.get("actors")) == TYPE_ARRAY:
					for a in fl["actors"]:
						if typeof(a) == TYPE_DICTIONARY:
							a["stat_points"] = int(a.get("stat_points", 0))
							a["talent_points"] = int(a.get("talent_points", 0))
							a["resource"] = int(a.get("resource", 0))
							a["talents"] = a.get("talents", {})
							a["cooldowns"] = a.get("cooldowns", {})
		ver = 4
	if ver == 4:
		out["save_version"] = 5
		if typeof(out.get("player")) == TYPE_DICTIONARY:
			var p: Dictionary = out["player"]
			p["resists"] = p.get("resists", {})
			p["specials"] = p.get("specials", [])
			p["elite"] = bool(p.get("elite", false))
		if typeof(out.get("floors")) == TYPE_DICTIONARY:
			for k in out["floors"]:
				var fl: Variant = out["floors"][k]
				if typeof(fl) == TYPE_DICTIONARY and typeof(fl.get("actors")) == TYPE_ARRAY:
					for a in fl["actors"]:
						if typeof(a) == TYPE_DICTIONARY:
							a["resists"] = a.get("resists", {})
							a["specials"] = a.get("specials", [])
							a["elite"] = bool(a.get("elite", false))
		ver = 5
	if ver == 5:
		out["save_version"] = 6
		out["id_known"] = out.get("id_known", {})
		out["id_aliases"] = out.get("id_aliases", {})
		out["uniques"] = out.get("uniques", [])
		if typeof(out.get("player")) == TYPE_DICTIONARY:
			_migrate_actor_items_v6(out["player"])
		if typeof(out.get("floors")) == TYPE_DICTIONARY:
			for k in out["floors"]:
				var fl: Variant = out["floors"][k]
				if typeof(fl) == TYPE_DICTIONARY:
					if typeof(fl.get("items")) == TYPE_ARRAY:
						for it in fl["items"]:
							_migrate_item_v6(it)
					if typeof(fl.get("actors")) == TYPE_ARRAY:
						for a in fl["actors"]:
							_migrate_actor_items_v6(a)
		ver = 6
	if ver == 6:
		out["save_version"] = 7
		if typeof(out.get("floors")) == TYPE_DICTIONARY:
			for k in out["floors"]:
				var fl: Variant = out["floors"][k]
				if typeof(fl) == TYPE_DICTIONARY and not fl.has("features"):
					fl["features"] = []
		ver = 7
	if ver == 7:
		out["save_version"] = 8
		out["subjugation"] = int(out.get("subjugation", 0))
		out["contract"] = String(out.get("contract", ""))
		out["contract_progress"] = int(out.get("contract_progress", 0))
		out["contract_log"] = out.get("contract_log", {})
		ver = 8
	if ver == 8:
		out["save_version"] = 9
		var d_str := str(int(out.get("depth", 1)))
		var cur_fid := String(_LEGACY_SPINE_IDS.get(d_str, "ossuary_warrens"))
		out["floor_id"] = String(out.get("floor_id", cur_fid))
		out["atlas"] = out.get("atlas", {})
		out["max_sphere_reached"] = int(out.get("max_sphere_reached", int(out.get("depth", 1))))
		var visited := []
		if typeof(out.get("floors")) == TYPE_DICTIONARY:
			var new_floors := {}
			for k in out["floors"]:
				var fl: Variant = out["floors"][k]
				var fid := String(_LEGACY_SPINE_IDS.get(String(k), String(k)))
				if typeof(fl) == TYPE_DICTIONARY:
					fl["floor_id"] = String(fl.get("floor_id", fid))
					if not fl.has("portals"):
						fl["portals"] = []
				new_floors[fid] = fl
				visited.append(fid)
			visited.sort()
			out["floors"] = new_floors
		if not out.has("visited_floors"):
			out["visited_floors"] = visited if not visited.is_empty() else [out["floor_id"]]
		ver = 9
	if ver == 9:
		out["save_version"] = 10
		out["npc_standing"] = out.get("npc_standing", {})
		out["faction_flags"] = out.get("faction_flags", {})
		out["npcs_met"] = out.get("npcs_met", [])
		ver = 10
	if ver == 10:
		out["save_version"] = 11
		if not out.has("threads_state"):
			out["threads_state"] = {"pool": [], "active": {}, "completed": [], "refused": [], "failed": [], "pending": []}
		ver = 11
	if ver == 11:
		out["save_version"] = 12
		out["difficulty"] = String(out.get("difficulty", "exile"))
		ver = 12
	if ver == 12:
		out["save_version"] = 13
		if not out.has("cosmology_state") or not Cosmology.is_valid_state(out.get("cosmology_state")):
			out["cosmology_state"] = Cosmology.empty_state(String(out.get("seed", "0")).to_int())
		ver = 13
	if ver == 13:
		out["save_version"] = 14
		# Conduct (T1.5) was not recorded before v14, so a legacy run is
		# untracked: every flag loads false rather than claiming a conduct
		# the player may already have broken.
		out["conduct"] = {"no_damage": false, "no_healing": false, "melee_only": false}
		ver = 14
	if ver == 14:
		out["save_version"] = 15
		out["covenants_state"] = out.get("covenants_state", Covenants.empty_state())
		out["rivals_state"] = out.get("rivals_state", Rivals.empty_state(String(out.get("seed", "0")).to_int()))
		out["desperation"] = out.get("desperation", {"burned": false, "auditor_active": false, "auditor_slain": false})
	return out


static func _migrate_item_v6(it: Variant) -> void:
	if typeof(it) != TYPE_DICTIONARY:
		return
	it["rar"] = it.get("rar", "common")
	it["aff"] = it.get("aff", [])
	it["buc"] = it.get("buc", "uncursed")
	it["idn"] = bool(it.get("idn", true))
	it["mods"] = it.get("mods", {})
	it["res"] = it.get("res", {})
	it["dt"] = String(it.get("dt", ""))
	it["st"] = String(it.get("st", ""))


static func _migrate_actor_items_v6(a: Variant) -> void:
	if typeof(a) != TYPE_DICTIONARY:
		return
	if typeof(a.get("inv")) == TYPE_ARRAY:
		for it in a["inv"]:
			_migrate_item_v6(it)
	if typeof(a.get("eq")) == TYPE_DICTIONARY:
		for slot in a["eq"]:
			_migrate_item_v6(a["eq"][slot])


## Rebuilds a run from to_dict() output. Returns null and fills `errors`
## if the data cannot be used; never returns a half-built world.
static func from_dict(content: ContentDB, d: Dictionary, errors: PackedStringArray) -> World:
	if typeof(d) != TYPE_DICTIONARY:
		errors.append("save is not an object")
		return null
	var sv: Variant = d.get("save_version")
	if not (typeof(sv) in [TYPE_INT, TYPE_FLOAT]) or not is_equal_approx(float(sv), roundf(float(sv))):
		errors.append("save version %s is not supported (expected %d)" % [str(Actor._ints(sv)), SAVE_VERSION])
		return null
	var raw_ver := int(sv)
	if raw_ver < 1 or raw_ver > SAVE_VERSION:
		errors.append("save version %s is not supported (expected %d)" % [str(Actor._ints(sv)), SAVE_VERSION])
		return null
	d = _migrate(d)
	for key in ["seed", "depth", "time", "turns", "state", "next_id", "rng", "player", "floors", "log"]:
		if not d.has(key):
			errors.append("save is missing '%s'" % key)
	if not errors.is_empty():
		return null
	errors.append_array(SaveCheck.problems(d, content))
	if not errors.is_empty():
		return null
	var w := World.new()
	w.db = content
	w.run_seed = String(d["seed"]).to_int()
	w.difficulty = String(d.get("difficulty", "exile"))
	if not content.has("difficulty", w.difficulty):
		errors.append("save has unknown difficulty '%s'" % w.difficulty)
		return null
	w.depth = int(d["depth"])
	if w.depth < 1 or w.depth > content.max_depth():
		errors.append("save has out-of-range depth %d" % w.depth)
		return null
	w.floor_id = String(d.get("floor_id", content.spine_floor_id(w.depth)))
	if not content.has("floors", w.floor_id):
		errors.append("save has unknown floor_id '%s'" % w.floor_id)
		return null
	w.atlas = Actor._ints(d.get("atlas", {}))
	for vf in d.get("visited_floors", []):
		w.visited_floors.append(String(vf))
	w.max_sphere_reached = maxi(w.depth, int(d.get("max_sphere_reached", w.depth)))
	w.time = int(d["time"])
	w.turns = int(d["turns"])
	w.state = int(d["state"]) as State
	w.death_cause = String(d.get("cause", ""))
	w.apotheosis = int(d.get("apotheosis", 0))
	w.way_serpent = int(d.get("way_serpent", 0))
	w.way_return = int(d.get("way_return", 0))
	w.next_entity_id = int(d["next_id"])
	var cond: Variant = d.get("conduct", {})
	if typeof(cond) == TYPE_DICTIONARY:
		var cd: Dictionary = cond
		w.conduct_no_damage = bool(cd.get("no_damage", false))
		w.conduct_no_healing = bool(cd.get("no_healing", false))
		w.conduct_melee_only = bool(cd.get("melee_only", false))
	w.id_known = d.get("id_known", {}).duplicate(true)
	w.id_aliases = d.get("id_aliases", {}).duplicate(true)
	w.subjugation = int(d.get("subjugation", 0))
	w.contract = String(d.get("contract", ""))
	w.contract_progress = int(d.get("contract_progress", 0))
	w.contract_log = d.get("contract_log", {}).duplicate(true)
	if w.contract != "" and not content.has("contracts", w.contract):
		w.contract = ""
	for u in d.get("uniques", []):
		w.spawned_uniques.append(String(u))
	w.npc_standing = Actor._ints(d.get("npc_standing", {}))
	w.faction_flags = d.get("faction_flags", {}).duplicate(true)
	for mid in d.get("npcs_met", []):
		w.npcs_met.append(String(mid))
	w.threads_state = Actor._ints(d.get("threads_state", {"pool": [], "active": {}, "completed": [], "refused": [], "failed": [], "pending": []}))
	w.cosmology_state = Actor._ints(d.get("cosmology_state", Cosmology.empty_state(w.run_seed)))
	if (w.cosmology_state.get("entities", {}) as Dictionary).is_empty() \
			or (w.cosmology_state.get("super_mobs", {}) as Dictionary).is_empty() \
			or (w.cosmology_state.get("factions", {}) as Dictionary).is_empty() \
			or (w.cosmology_state.get("artifacts", {}) as Dictionary).is_empty():
		w.cosmology_state = Cosmology.init_state(content, w.run_seed)
	var cov_raw: Variant = d.get("covenants_state", Covenants.empty_state())
	w.covenants_state = cov_raw.duplicate(true) if typeof(cov_raw) == TYPE_DICTIONARY else Covenants.empty_state()
	var riv_raw: Variant = d.get("rivals_state", Rivals.empty_state(w.run_seed))
	w.rivals_state = Actor._ints(riv_raw) if typeof(riv_raw) == TYPE_DICTIONARY else Rivals.empty_state(w.run_seed)
	var desp_raw: Variant = d.get("desperation", {})
	if typeof(desp_raw) == TYPE_DICTIONARY:
		var dd: Dictionary = desp_raw
		w.oath_burn_used = bool(dd.get("burned", false))
		w.auditor_active = bool(dd.get("auditor_active", false))
		w.auditor_slain = bool(dd.get("auditor_slain", false))
	w.rng = Rng.new(0)
	w.rng.set_state_string(String(d["rng"]))
	w.player = Actor.from_dict(d["player"], content)
	w._sync_player_covenants()
	w._hp_before_action = w.player.hp
	w._maxhp_before_action = w.player.stat("max_hp")
	for key in d["floors"]:
		var fm := FloorMap.from_dict(d["floors"][key], content)
		if fm.floor_id == "":
			fm.floor_id = String(key)
		w.floors[String(key)] = fm
	if not w.floors.has(w.floor_id):
		errors.append("save has no data for current floor '%s'" % w.floor_id)
		return null
	for msg in d["log"]:
		w.messages.append({"t": String(msg["t"]), "k": String(msg["k"]), "n": int(msg["n"])})
	w.current_floor().actors.insert(0, w.player)
	w._rebuild_affix_memory()
	w.update_fov()
	if String(d.get("content", "")) != content.fingerprint():
		w.log_msg("(This run was saved with different content; it may behave differently.)", "info")
	return w
