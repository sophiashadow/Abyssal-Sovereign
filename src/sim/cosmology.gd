class_name Cosmology
extends RefCounted
## Living Mythology, Cosmological Hierarchy, Super-Mob Ecology, Divine Favor/Conflict,
## Legendary Artifact Provenance, and Autonomous World-Event Simulation.
##
## Strictly Node-free, typed GDScript, and deterministic via a dedicated saved Rng state
## inside `World.cosmology_state` so dungeon generation and combat RNG never drift.

const EPOCH_INTERVAL := 50
const MAX_HISTORY := 80
const MAX_DISCOVERED := 256

const CATEGORIES: Array[String] = [
	"primordial", "god", "archon", "demigod", "titan", "legendary", "civilization",
]


static func empty_state(run_seed: int = 0) -> Dictionary:
	var crng := Rng.new(Rng.derive(run_seed, "cosmology"))
	return {
		"epoch": 0,
		"next_tick_turn": EPOCH_INTERVAL,
		"rng_state": crng.get_state_string(),
		"entities": {},
		"super_mobs": {},
		"factions": {},
		"artifacts": {},
		"history": [],
		"discovered_entities": {},
		"discovered_smobs": {},
		"discovered_artifacts": {},
		"discovered_factions": {},
		"active_threats": {},
		"mortal_apotheosis": false,
	}


static func init_state(db: ContentDB, run_seed: int) -> Dictionary:
	var cs := empty_state(run_seed)
	if db == null:
		return cs
	var ents := {}
	for eid in db.ids("entities"):
		var ed := db.get_def("entities", eid)
		ents[eid] = {
			"status": String(ed.get("status", "active")),
			"location": String(ed.get("location", "")),
			"power": _initial_power(String(ed.get("category", "god"))),
			"imprisoned_by": "",
			"awakened": String(ed.get("status", "")) in ["active", "wandering"],
			"favor": 0,
			"disfavor": 0,
			"divine_state": String(ed.get("status", "active")),
		}
	cs["entities"] = ents

	var smobs := {}
	for sid in db.ids("super_mobs"):
		var sd := db.get_def("super_mobs", sid)
		var spheres: Array = sd.get("spheres", [1])
		var start_sp := int(spheres[0]) if not spheres.is_empty() else 1
		var start_fid := db.spine_floor_id(clampi(start_sp, 1, db.max_depth()))
		smobs[sid] = {
			"state": String(sd.get("initial_state", "dormant")),
			"sphere": start_sp,
			"floor_id": start_fid,
			"hp_pct": 100,
			"goal": String(sd.get("goal", "")),
			"rival_id": String(sd.get("rival_id", "")),
			"offspring_count": 0,
			"last_action_turn": 0,
			"defeated": false,
			"allied": false,
			"pacified": false,
		}
	cs["super_mobs"] = smobs

	var facs := {}
	for fid in db.ids("divine_factions"):
		var fd := db.get_def("divine_factions", fid)
		facs[fid] = {
			"influence": 50,
			"stance": "watchful",
			"active_war_with": "",
			"temples_lost": 0,
			"deity_count": (fd.get("deity_ids", []) as Array).size(),
		}
	cs["factions"] = facs

	var arts := {}
	for aid in db.ids("legendary_artifacts"):
		var ad := db.get_def("legendary_artifacts", aid)
		var spheres_a: Array = ad.get("spheres", [1])
		var asp := int(spheres_a[0]) if not spheres_a.is_empty() else 1
		var st := String(ad.get("initial_status", "lost"))
		arts[aid] = {
			"status": st,
			"holder_id": String(ad.get("entity_id", "")) if st == "held_entity" else "",
			"sphere": asp,
			"history": [String(ad.get("history", ""))],
		}
	cs["artifacts"] = arts

	# Seed 2 ancient pre-run historical events so the world feels inhabited on turn 0.
	var crng := _load_rng(cs)
	_run_event_step(db, cs, crng, 0, true)
	_run_event_step(db, cs, crng, 0, true)
	cs["rng_state"] = crng.get_state_string()
	return cs


static func _initial_power(category: String) -> int:
	match category:
		"primordial": return 10
		"titan": return 9
		"god": return 8
		"archon": return 7
		"legendary": return 6
		"civilization": return 6
		"demigod": return 5
	return 5


static func _load_rng(cs: Dictionary) -> Rng:
	var r := Rng.new(0)
	var st := String(cs.get("rng_state", ""))
	if st.is_valid_int():
		r.set_state_string(st)
	return r


static func is_valid_state(v: Variant) -> bool:
	if typeof(v) != TYPE_DICTIONARY:
		return false
	for k in ["epoch", "next_tick_turn", "rng_state", "entities", "super_mobs", "factions", "artifacts", "history", "discovered_entities", "discovered_smobs", "discovered_artifacts", "discovered_factions", "active_threats"]:
		if not v.has(k):
			return false
	if typeof(v["entities"]) != TYPE_DICTIONARY or typeof(v["super_mobs"]) != TYPE_DICTIONARY or typeof(v["factions"]) != TYPE_DICTIONARY or typeof(v["artifacts"]) != TYPE_DICTIONARY:
		return false
	if typeof(v["history"]) != TYPE_ARRAY or typeof(v["active_threats"]) != TYPE_DICTIONARY:
		return false
	return typeof(v["rng_state"]) == TYPE_STRING and String(v["rng_state"]).is_valid_int()


# ------------------------------------------------------------ discovery helpers

static func discover_entity(cs: Dictionary, entity_id: String, turn: int, via: String = "omen") -> bool:
	if entity_id == "":
		return false
	var d: Dictionary = cs["discovered_entities"]
	if d.has(entity_id):
		return false
	d[entity_id] = {"first_seen_turn": turn, "via": via}
	return true


static func discover_smob(cs: Dictionary, smob_id: String, turn: int, via: String = "trace") -> bool:
	if smob_id == "":
		return false
	var d: Dictionary = cs["discovered_smobs"]
	if d.has(smob_id):
		return false
	d[smob_id] = {"first_seen_turn": turn, "via": via}
	return true


static func discover_artifact(cs: Dictionary, art_id: String, turn: int, via: String = "rumor") -> bool:
	if art_id == "":
		return false
	var d: Dictionary = cs["discovered_artifacts"]
	if d.has(art_id):
		return false
	d[art_id] = {"first_seen_turn": turn, "via": via}
	return true


static func discover_faction(cs: Dictionary, dfac_id: String) -> bool:
	if dfac_id == "":
		return false
	var d: Dictionary = cs["discovered_factions"]
	if d.has(dfac_id):
		return false
	d[dfac_id] = true
	return true


static func push_history(cs: Dictionary, epoch: int, turn: int, kind: String, actor_id: String, target_id: String, floor_id: String, summary: String, discovered: bool = false) -> Dictionary:
	var ev := {
		"epoch": epoch,
		"turn": turn,
		"kind": kind,
		"actor_id": actor_id,
		"target_id": target_id,
		"floor_id": floor_id,
		"summary": summary,
		"discovered": discovered,
	}
	var hist: Array = cs["history"]
	hist.append(ev)
	while hist.size() > MAX_HISTORY:
		hist.pop_front()
	return ev


# ------------------------------------------------------------ autonomous simulation

## Called from World._begin_player_turn(). O(1) unless an epoch boundary is reached.
static func advance_if_due(w: World) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if w == null or w.db == null or w.cosmology_state.is_empty():
		return out
	var cs := w.cosmology_state
	if (cs.get("entities", {}) as Dictionary).is_empty() or (cs.get("super_mobs", {}) as Dictionary).is_empty():
		w.cosmology_state = init_state(w.db, w.run_seed)
		cs = w.cosmology_state
	if w.turns < int(cs.get("next_tick_turn", EPOCH_INTERVAL)):
		return out
	cs["next_tick_turn"] = w.turns + EPOCH_INTERVAL
	cs["epoch"] = int(cs.get("epoch", 0)) + 1
	var crng := _load_rng(cs)
	var ev := _run_event_step(w.db, cs, crng, w.turns, false)
	cs["rng_state"] = crng.get_state_string()
	if not ev.is_empty():
		out.append(ev)
		if String(ev.get("floor_id", "")) == w.floor_id or bool(ev.get("discovered", false)):
			ev["discovered"] = true
			w.log_msg("Omen: %s" % String(ev["summary"]), "lore")
			w._emit_event("world_event", {"pos": w.player.pos, "summary": String(ev["summary"]), "kind": String(ev["kind"])})
	if check_mortal_apotheosis(w):
		out.append(cs["history"][cs["history"].size() - 1])
	return out


## Deterministic multi-epoch driver for long-run stability and performance tests.
static func simulate_epochs(db: ContentDB, cs: Dictionary, epochs: int, start_turn: int = 0) -> int:
	var crng := _load_rng(cs)
	var count := 0
	for i in epochs:
		cs["epoch"] = int(cs.get("epoch", 0)) + 1
		var t := start_turn + (i + 1) * EPOCH_INTERVAL
		var ev := _run_event_step(db, cs, crng, t, false)
		if not ev.is_empty():
			count += 1
	cs["rng_state"] = crng.get_state_string()
	return count


static func _run_event_step(db: ContentDB, cs: Dictionary, crng: Rng, turn: int, is_ancient: bool) -> Dictionary:
	var epoch := int(cs.get("epoch", 0))
	var eids := db.ids("entities")
	var sids := db.ids("super_mobs")
	var fids := db.ids("divine_factions")
	var aids := db.ids("legendary_artifacts")
	if eids.is_empty() or sids.is_empty() or fids.is_empty():
		return {}
	var roll := crng.range_i(0, 11)
	match roll:
		0:
			# Primordial or Titan stirs, leaving an active threat omen on a Sphere.
			var pool: Array[String] = []
			for eid in eids:
				var cat := String(db.get_def("entities", eid).get("category", ""))
				if cat in ["primordial", "titan"]:
					pool.append(eid)
			if pool.is_empty():
				return {}
			var eid := String(pool[crng.range_i(0, pool.size() - 1)])
			var ed := db.get_def("entities", eid)
			var est: Dictionary = cs["entities"][eid]
			est["status"] = "active"
			est["awakened"] = true
			est["power"] = mini(12, int(est["power"]) + 1)
			var sp_list: Array = ed.get("spheres", [5])
			var sp := clampi(int(sp_list[crng.range_i(0, sp_list.size() - 1)]), 1, db.max_depth())
			var fid := db.spine_floor_id(sp)
			(cs["active_threats"] as Dictionary)[fid] = {
				"kind": "primordial_stirring",
				"source_id": eid,
				"hazard": "miasma" if String(ed.get("category", "")) == "primordial" else "ash_ember",
				"expires_turn": turn + EPOCH_INTERVAL * 3,
			}
			return push_history(cs, epoch, turn, "primordial_stirs", eid, "", fid,
				"%s stirs beneath Sphere %d; tremors echo through %s." % [String(ed["name"]), sp, String(db.floor_def(fid).get("name", fid))],
				false)
		1:
			# God / divine faction loses a major temple.
			var fid_d := String(fids[crng.range_i(0, fids.size() - 1)])
			var fd := db.get_def("divine_factions", fid_d)
			var fst: Dictionary = cs["factions"][fid_d]
			fst["influence"] = maxi(5, int(fst["influence"]) - 8)
			fst["temples_lost"] = int(fst["temples_lost"]) + 1
			var rivals: Array = fd.get("rival_factions", [])
			var victor := String(rivals[crng.range_i(0, rivals.size() - 1)]) if not rivals.is_empty() else ""
			if victor != "" and (cs["factions"] as Dictionary).has(victor):
				(cs["factions"][victor] as Dictionary)["influence"] = mini(100, int(cs["factions"][victor]["influence"]) + 6)
			var sp_list: Array = fd.get("temple_spheres", [3])
			var sp := clampi(int(sp_list[0]), 1, db.max_depth())
			var fl_id := db.spine_floor_id(sp)
			return push_history(cs, epoch, turn, "temple_lost", fid_d, victor, fl_id,
				"A shrine of %s fell quiet in Sphere %d%s." % [String(fd["name"]), sp,
					(" under pressure from %s" % String(db.get_def("divine_factions", victor)["name"])) if victor != "" else ""],
				false)
		2:
			# Super-mob migrates into a new territory/floor.
			var sid := String(sids[crng.range_i(0, sids.size() - 1)])
			var sd := db.get_def("super_mobs", sid)
			var sst: Dictionary = cs["super_mobs"][sid]
			if bool(sst.get("defeated", false)):
				return {}
			var sp_list: Array = sd.get("spheres", [3])
			var sp := clampi(int(sp_list[crng.range_i(0, sp_list.size() - 1)]), 1, db.max_depth())
			var fl_id := db.spine_floor_id(sp)
			sst["sphere"] = sp
			sst["floor_id"] = fl_id
			sst["state"] = "roaming"
			sst["last_action_turn"] = turn
			var hz := String(sd.get("aura_hazard", "none"))
			if hz != "none":
				(cs["active_threats"] as Dictionary)[fl_id] = {
					"kind": "super_mob_territory",
					"source_id": sid,
					"hazard": hz,
					"expires_turn": turn + EPOCH_INTERVAL * 3,
				}
			return push_history(cs, epoch, turn, "super_mob_migrates", sid, "", fl_id,
				"%s migrated into Sphere %d (%s)." % [String(sd["name"]), sp, String(db.floor_def(fl_id).get("name", fl_id))],
				false)
		3:
			# Lich or subterranean civilization expands/rebuilds.
			var pool: Array[String] = []
			for sid in sids:
				var cat := String(db.get_def("super_mobs", sid).get("category", ""))
				if cat in ["lich_sovereign", "civilization", "machine", "fungal_intelligence"]:
					pool.append(sid)
			if pool.is_empty():
				return {}
			var sid := String(pool[crng.range_i(0, pool.size() - 1)])
			var sd := db.get_def("super_mobs", sid)
			var sst: Dictionary = cs["super_mobs"][sid]
			if bool(sst.get("defeated", false)):
				return {}
			sst["state"] = "building"
			sst["offspring_count"] = int(sst["offspring_count"]) + 1
			sst["last_action_turn"] = turn
			return push_history(cs, epoch, turn, "empire_rebuilds", sid, "", String(sst["floor_id"]),
				"%s expanded its subterranean domain (cohort %d)." % [String(sd["name"]), int(sst["offspring_count"])],
				false)
		4:
			# Two rival divine factions enter open conflict or call a truce.
			var fid_a := String(fids[crng.range_i(0, fids.size() - 1)])
			var fda := db.get_def("divine_factions", fid_a)
			var rivals: Array = fda.get("rival_factions", [])
			if rivals.is_empty():
				return {}
			var fid_b := String(rivals[crng.range_i(0, rivals.size() - 1)])
			var fa: Dictionary = cs["factions"][fid_a]
			var fb: Dictionary = cs["factions"][fid_b]
			if String(fa["active_war_with"]) == fid_b:
				fa["active_war_with"] = ""
				fb["active_war_with"] = ""
				fa["stance"] = "truce"
				fb["stance"] = "truce"
				return push_history(cs, epoch, turn, "faction_truce", fid_a, fid_b, "",
					"%s and %s struck a fragile subterranean truce." % [String(fda["name"]), String(db.get_def("divine_factions", fid_b)["name"])],
					false)
			fa["active_war_with"] = fid_b
			fb["active_war_with"] = fid_a
			fa["stance"] = "war"
			fb["stance"] = "war"
			return push_history(cs, epoch, turn, "faction_war", fid_a, fid_b, "",
				"Open proxy conflict erupted between %s and %s." % [String(fda["name"]), String(db.get_def("divine_factions", fid_b)["name"])],
				false)
		5:
			# Civilization discovers/unearths a sealed entity.
			var sealed: Array[String] = []
			for eid in eids:
				if String(cs["entities"][eid]["status"]) in ["sealed", "dormant"]:
					sealed.append(eid)
			if sealed.is_empty():
				return {}
			var eid := String(sealed[crng.range_i(0, sealed.size() - 1)])
			var ed := db.get_def("entities", eid)
			cs["entities"][eid]["status"] = "wandering"
			cs["entities"][eid]["awakened"] = true
			return push_history(cs, epoch, turn, "sealed_unearthed", eid, "", "",
				"Delvers breached an old seal associated with %s; rumors spread upward." % String(ed["name"]),
				false)
		6:
			# Archon imprisons a demigod or rival entity.
			var archons: Array[String] = []
			var targets: Array[String] = []
			for eid in eids:
				var cat := String(db.get_def("entities", eid).get("category", ""))
				if cat == "archon":
					archons.append(eid)
				elif cat in ["demigod", "legendary"] and String(cs["entities"][eid]["status"]) != "imprisoned":
					targets.append(eid)
			if archons.is_empty() or targets.is_empty():
				return {}
			var aid := String(archons[crng.range_i(0, archons.size() - 1)])
			var tid := String(targets[crng.range_i(0, targets.size() - 1)])
			cs["entities"][tid]["status"] = "imprisoned"
			cs["entities"][tid]["imprisoned_by"] = aid
			return push_history(cs, epoch, turn, "archon_imprisons", aid, tid, "",
				"%s bound %s within an archonic vault." % [String(db.get_def("entities", aid)["name"]), String(db.get_def("entities", tid)["name"])],
				false)
		7:
			# Cult summons its patron's manifestation.
			var fid_c := String(fids[crng.range_i(0, fids.size() - 1)])
			var fdc := db.get_def("divine_factions", fid_c)
			var deities: Array = fdc.get("deity_ids", [])
			if deities.is_empty():
				return {}
			var eid := String(deities[crng.range_i(0, deities.size() - 1)])
			var ed := db.get_def("entities", eid)
			cs["entities"][eid]["power"] = mini(12, int(cs["entities"][eid]["power"]) + 1)
			var sp_list: Array = fdc.get("temple_spheres", [3])
			var sp := clampi(int(sp_list[crng.range_i(0, sp_list.size() - 1)]), 1, db.max_depth())
			return push_history(cs, epoch, turn, "cult_summons", fid_c, eid, db.spine_floor_id(sp),
				"%s summoned a brief manifestation of %s in Sphere %d." % [String(fdc["name"]), String(ed["name"]), sp],
				false)
		8:
			# Two super-mobs clash! One can be wounded or even slain by another.
			var sid := String(sids[crng.range_i(0, sids.size() - 1)])
			var sst: Dictionary = cs["super_mobs"][sid]
			var rid := String(sst.get("rival_id", ""))
			if rid == "" or bool(sst.get("defeated", false)) or not (cs["super_mobs"] as Dictionary).has(rid):
				return {}
			var rst: Dictionary = cs["super_mobs"][rid]
			if bool(rst.get("defeated", false)):
				return {}
			var loser_id := rid if crng.chance_pct(50) else sid
			var winner_id := sid if loser_id == rid else rid
			var lst: Dictionary = cs["super_mobs"][loser_id]
			lst["hp_pct"] = maxi(0, int(lst["hp_pct"]) - (15 if is_ancient else 35))
			lst["state"] = "feuding"
			cs["super_mobs"][winner_id]["state"] = "hunting"
			var summary := "%s clashed with %s beneath the Spheres." % [
				String(db.get_def("super_mobs", winner_id)["name"]),
				String(db.get_def("super_mobs", loser_id)["name"]),
			]
			if int(lst["hp_pct"]) <= 0 and not is_ancient:
				lst["defeated"] = true
				lst["state"] = "dormant"
				summary = "%s slew %s in a cataclysmic territorial clash!" % [
					String(db.get_def("super_mobs", winner_id)["name"]),
					String(db.get_def("super_mobs", loser_id)["name"]),
				]
				# Free any artifact carried by the slain super-mob.
				var drop_art := String(db.get_def("super_mobs", loser_id).get("artifact_id", ""))
				if drop_art != "" and (cs["artifacts"] as Dictionary).has(drop_art):
					var ast: Dictionary = cs["artifacts"][drop_art]
					if String(ast["status"]) != "held_player":
						ast["status"] = "lost"
						ast["holder_id"] = ""
						(ast["history"] as Array).append("Lost in epoch %d when %s fell." % [epoch, String(db.get_def("super_mobs", loser_id)["name"])])
			return push_history(cs, epoch, turn, "super_mob_clash", winner_id, loser_id, String(sst["floor_id"]), summary, false)
		9:
			# Wandering god or entity shifts stance / allegiance.
			var eid := String(eids[crng.range_i(0, eids.size() - 1)])
			var ed := db.get_def("entities", eid)
			var est: Dictionary = cs["entities"][eid]
			var new_status := "wandering" if String(est["status"]) == "active" else "active"
			if String(est["status"]) == "imprisoned":
				est["status"] = "wandering"
				est["imprisoned_by"] = ""
				return push_history(cs, epoch, turn, "allegiance_shift", eid, "", "",
					"%s slipped free of its archonic bonds and changed course." % String(ed["name"]), false)
			est["status"] = new_status
			return push_history(cs, epoch, turn, "allegiance_shift", eid, "", "",
				"%s shifted from active vigil to wandering observation." % String(ed["name"]) if new_status == "wandering" else "%s resumed active watch over its domain." % String(ed["name"]),
				false)
		10:
			# Legendary artifact is rediscovered / moves into circulation.
			if aids.is_empty():
				return {}
			var aid := String(aids[crng.range_i(0, aids.size() - 1)])
			var ast: Dictionary = cs["artifacts"][aid]
			if String(ast["status"]) == "held_player":
				return {}
			var ad := db.get_def("legendary_artifacts", aid)
			var sp_list: Array = ad.get("spheres", [3])
			var new_sp := clampi(int(sp_list[crng.range_i(0, sp_list.size() - 1)]), 1, db.max_depth())
			ast["sphere"] = new_sp
			ast["status"] = "rumored" if String(ast["status"]) == "sealed" else "lost"
			(ast["history"] as Array).append("Epoch %d: sightings reported near Sphere %d." % [epoch, new_sp])
			return push_history(cs, epoch, turn, "artifact_rediscovered", aid, String(ad.get("entity_id", "")), db.spine_floor_id(new_sp),
				"Sightings of %s surfaced near Sphere %d." % [String(ad["name"]), new_sp],
				false)
		11:
			# Divine waning / eclipse if an entity has lost power.
			var eid := String(eids[crng.range_i(0, eids.size() - 1)])
			var ed := db.get_def("entities", eid)
			var est: Dictionary = cs["entities"][eid]
			if String(ed.get("category", "")) == "primordial":
				return {}
			est["power"] = maxi(0, int(est["power"]) - 1)
			if int(est["power"]) == 0 and String(est["status"]) != "slain":
				est["status"] = "slain"
				est["divine_state"] = "dead"
				var fac := String(ed.get("faction", ""))
				if fac != "" and (cs["factions"] as Dictionary).has(fac):
					cs["factions"][fac]["influence"] = maxi(5, int(cs["factions"][fac]["influence"]) - 15)
				return push_history(cs, epoch, turn, "divine_death", eid, fac, "",
					"Silence struck the shrines of %s; its presence has faded from the Spheres." % String(ed["name"]),
					false)
			return push_history(cs, epoch, turn, "divine_waning", eid, "", "",
				"Worshippers whisper that %s's influence waned during epoch %d." % [String(ed["name"]), epoch],
				false)
	return {}


# ------------------------------------------------------------ divine favor & miracles

static func favor_of(cs: Dictionary, entity_id: String) -> int:
	return int((cs.get("entities", {}) as Dictionary).get(entity_id, {}).get("favor", 0))


static func disfavor_of(cs: Dictionary, entity_id: String) -> int:
	return int((cs.get("entities", {}) as Dictionary).get(entity_id, {}).get("disfavor", 0))


static func worship(w: World, entity_id: String, offering: String = "prayer") -> Dictionary:
	if w == null or w.db == null or not w.db.has("entities", entity_id):
		return {"ok": false, "msg": "Unknown entity."}
	var cs := w.cosmology_state
	var entities: Dictionary = cs.get("entities", {})
	if not entities.has(entity_id):
		return {"ok": false, "msg": "Unknown entity."}
	var ed := w.db.get_def("entities", entity_id)
	var est: Dictionary = entities[entity_id]
	discover_entity(cs, entity_id, w.turns, "worship")
	var fac := String(ed.get("faction", ""))
	if fac != "":
		discover_faction(cs, fac)
	var gain := 1
	match offering:
		"blood":
			if w.player.hp <= 4:
				return {"ok": false, "msg": "You lack the blood for this offering."}
			w.player.hp -= 4
			gain = 2
		"consumable":
			var idx := -1
			for i in w.player.inventory.size():
				if String(w.player.inventory[i].def(w.db).get("kind", "")) == "consumable":
					idx = i
					break
			if idx < 0:
				return {"ok": false, "msg": "You carry no consumable to offer."}
			var it := w.player.inventory[idx]
			it.quantity -= 1
			if it.quantity <= 0:
				w.player.inventory.remove_at(idx)
			gain = 2
		"knowledge":
			if w.player.resource < 2:
				return {"ok": false, "msg": "You lack the %s for this offering." % w.player.resource_label().to_lower()}
			w.player.resource -= 2
			gain = 2
		_:
			gain = 1
	est["favor"] = int(est["favor"]) + gain
	est["power"] = mini(12, int(est["power"]) + 1)
	if fac != "" and (cs["factions"] as Dictionary).has(fac):
		cs["factions"][fac]["influence"] = mini(100, int(cs["factions"][fac]["influence"]) + 3 * gain)
	# Rival deities notice and grow displeased!
	var angered: PackedStringArray = []
	for rel in ed.get("relationships", []):
		var rs := String(rel)
		if rs.begins_with("rival:"):
			var rid := rs.substr(6)
			if (cs["entities"] as Dictionary).has(rid):
				var rst: Dictionary = cs["entities"][rid]
				rst["disfavor"] = int(rst["disfavor"]) + 1
				angered.append(rid)
				if int(rst["disfavor"]) >= 3:
					var rdef := w.db.get_def("entities", rid)
					var curse := String(rdef.get("curse_status", "dread"))
					if w.db.has("statuses", curse):
						w.apply_status(w.player, curse)
						discover_entity(cs, rid, w.turns, "disfavor")
						w.log_msg("%s answers your rival's devotion with a curse!" % String(rdef["name"]), "danger")
	# Grant patron's blessing at favor >= 2.
	var boon := String(ed.get("boon_status", ""))
	var blessed := false
	if int(est["favor"]) >= 2 and boon != "" and w.db.has("statuses", boon):
		w.apply_status(w.player, boon)
		blessed = true
	var msg := "You offer %s to %s (+%d favor%s)." % [offering, String(ed["name"]), gain, ", blessed" if blessed else ""]
	w.log_msg(msg, "good" if blessed else "lore")
	push_history(cs, int(cs.get("epoch", 0)), w.turns, "worship", "player", entity_id, w.floor_id,
		"A mortal offered %s to %s." % [offering, String(ed["name"])], true)
	return {"ok": true, "msg": msg, "favor": int(est["favor"]), "blessed": blessed, "angered": angered}


static func invoke_miracle(w: World, entity_id: String) -> Dictionary:
	if w == null or w.db == null or not w.db.has("entities", entity_id):
		return {"ok": false, "msg": "Unknown entity."}
	var cs := w.cosmology_state
	var entities: Dictionary = cs.get("entities", {})
	if not entities.has(entity_id):
		return {"ok": false, "msg": "Unknown entity."}
	var est: Dictionary = entities[entity_id]
	if int(est["favor"]) < 3:
		return {"ok": false, "msg": "Requires at least 3 favor (current: %d)." % int(est["favor"])}
	est["favor"] = int(est["favor"]) - 3
	var ed := w.db.get_def("entities", entity_id)
	var dom := String(ed.get("domain", "")).to_lower()
	var m := w.current_floor()
	var effect := "ward"
	if dom.contains("wisdom") or dom.contains("writing") or dom.contains("geometry") or dom.contains("knowledge") or dom.contains("truth"):
		for f in m.features:
			f["revealed"] = true
		for fy in m.height:
			for fx in m.width:
				m.set_explored(Vector2i(fx, fy))
		w.update_fov()
		w.identify_pack()
		effect = "reveal"
	elif dom.contains("heal") or dom.contains("abundance") or dom.contains("renewal") or dom.contains("water"):
		var heal := maxi(8, w.player.stat("max_hp") / 2)
		w.player.hp = mini(w.player.stat("max_hp"), w.player.hp + heal)
		w.player.resource = w.player.max_resource()
		w.unbind_curses(false)
		effect = "restore"
	elif dom.contains("death") or dom.contains("underworld") or dom.contains("oath") or dom.contains("night"):
		w.subjugation = maxi(0, w.subjugation - 3)
		w.apply_status(w.player, String(ed.get("boon_status", "quiet_shroud")))
		effect = "unbind"
	else:
		(cs["active_threats"] as Dictionary).erase(w.floor_id)
		var boon := String(ed.get("boon_status", "iron_skin"))
		if w.db.has("statuses", boon):
			w.apply_status(w.player, boon)
		effect = "banish_threat"
	push_history(cs, int(cs.get("epoch", 0)), w.turns, "miracle", entity_id, "player", w.floor_id,
		"%s answered a desperate prayer with a miracle (%s)." % [String(ed["name"]), effect], true)
	w.log_msg("MIRACLE: %s answers your plea (%s)!" % [String(ed["name"]), effect.replace("_", " ")], "lore")
	w._emit_event("boss_phase2", {"pos": w.player.pos, "actor_name": String(ed["name"])})
	return {"ok": true, "effect": effect}


static func claim_artifact(w: World, art_id: String, via: String = "discovered") -> bool:
	if w == null or w.db == null or not w.db.has("legendary_artifacts", art_id):
		return false
	var cs := w.cosmology_state
	var artifacts: Dictionary = cs.get("artifacts", {})
	if not artifacts.has(art_id):
		return false
	var ast: Dictionary = artifacts[art_id]
	if bool(w.db.get_def("legendary_artifacts", art_id).get("unique_in_world", true)) and String(ast["status"]) == "held_player":
		return false
	var ad := w.db.get_def("legendary_artifacts", art_id)
	ast["status"] = "held_player"
	ast["holder_id"] = "player"
	(ast["history"] as Array).append("Turn %d: claimed by %s (%s)." % [w.turns, w.player.name, via])
	discover_artifact(cs, art_id, w.turns, via)
	var eid := String(ad.get("entity_id", ""))
	if eid != "" and (cs["entities"] as Dictionary).has(eid):
		discover_entity(cs, eid, w.turns, "artifact")
		cs["entities"][eid]["favor"] = int(cs["entities"][eid]["favor"]) + int(ad.get("favor_delta", 0))
	var fsh := String(ad.get("faction_shift", ""))
	if fsh != "" and (cs["factions"] as Dictionary).has(fsh):
		discover_faction(cs, fsh)
		cs["factions"][fsh]["influence"] = mini(100, int(cs["factions"][fsh]["influence"]) + 8)
	var tpl := String(ad.get("item_template", ""))
	if tpl != "" and w.db.has("items", tpl):
		var it := w._new_item(tpl)
		it.identified = true
		it.rarity = "artifact"
		var mods: Dictionary = ad.get("mods", {})
		for mk in mods:
			it.mods[String(mk)] = int(it.mods.get(String(mk), 0)) + int(mods[mk])
		if w._can_carry(w.player, it):
			w._add_to_inventory(w.player, it)
		else:
			it.pos = w.player.pos
			w.current_floor().items.append(it)
	w.log_msg("LEGENDARY ARTIFACT: You claim %s!" % String(ad["name"]), "lore")
	push_history(cs, int(cs.get("epoch", 0)), w.turns, "artifact_claimed", "player", art_id, w.floor_id,
		"%s claimed %s." % [w.player.name, String(ad["name"])], true)
	return true


static func check_mortal_apotheosis(w: World) -> bool:
	if w == null or w.cosmology_state.is_empty():
		return false
	var cs := w.cosmology_state
	if bool(cs.get("mortal_apotheosis", false)) or w.apotheosis < World.APOTHEOSIS_THRESHOLD:
		return false
	cs["mortal_apotheosis"] = true
	push_history(cs, int(cs.get("epoch", 0)), w.turns, "mortal_apotheosis", "player", "", w.floor_id,
		"The Spheres shudder: %s approaches mortal apotheosis." % w.player.name, true)
	w.log_msg("The pantheon notices your ascending decree—you have crossed the threshold of Apotheosis.", "lore")
	return true


# ------------------------------------------------------------ floor omens & encounters

static func entity_for_sphere(db: ContentDB, sphere: int, nrng: Rng) -> String:
	var pool: Array[String] = []
	for eid in db.ids("entities"):
		var sps: Array = db.get_def("entities", eid).get("spheres", [])
		if sps.has(sphere):
			pool.append(eid)
	if pool.is_empty():
		return ""
	return String(pool[nrng.range_i(0, pool.size() - 1)])


static func smob_for_sphere(db: ContentDB, sphere: int, nrng: Rng) -> String:
	var pool: Array[String] = []
	for sid in db.ids("super_mobs"):
		var sps: Array = db.get_def("super_mobs", sid).get("spheres", [])
		if sps.has(sphere):
			pool.append(sid)
	if pool.is_empty():
		return ""
	return String(pool[nrng.range_i(0, pool.size() - 1)])


static func encounter_super_mob(w: World, smob_id: String, mode: String, pos: Vector2i, feat: Dictionary) -> bool:
	if w == null or w.db == null or not w.db.has("super_mobs", smob_id):
		return false
	var cs := w.cosmology_state
	var smobs: Dictionary = cs.get("super_mobs", {})
	if not smobs.has(smob_id):
		return false
	var sd := w.db.get_def("super_mobs", smob_id)
	var sst: Dictionary = smobs[smob_id]
	discover_smob(cs, smob_id, w.turns, mode)
	var art_id := String(sd.get("artifact_id", ""))
	match mode:
		"investigate":
			feat["used"] = true
			if art_id != "":
				discover_artifact(cs, art_id, w.turns, "investigation")
			w.gain_xp(20)
			w.player.resource = mini(w.player.max_resource(), w.player.resource + 3)
			w.log_msg("You study traces of %s (+20 XP, +3 %s)." % [String(sd["name"]), w.player.resource_label()], "good")
			push_history(cs, int(cs.get("epoch", 0)), w.turns, "investigated_smob", "player", smob_id, w.floor_id,
				"Traces of %s were catalogued carefully." % String(sd["name"]), true)
			return true
		"negotiate":
			feat["used"] = true
			if w.player.stat("will") >= 1 or w.rng.chance_pct(60):
				sst["allied"] = true
				sst["state"] = "dormant"
				w.subjugation = maxi(0, w.subjugation - 2)
				w.apply_status(w.player, "sanctuary_ward")
				w.log_msg("You negotiate safe passage with %s (truce sealed, -2 Subjugation)." % String(sd["name"]), "good")
			else:
				w.apply_status(w.player, "dread")
				w.log_msg("%s scorns your terms and lets a warning rumble through the stone." % String(sd["name"]), "danger")
			return true
		"worship":
			feat["used"] = true
			w.apply_status(w.player, "sanctuary_ward")
			(cs["active_threats"] as Dictionary).erase(w.floor_id)
			w.log_msg("You bow before %s's domain; its presence quiets around you." % String(sd["name"]), "lore")
			return true
		"bargain":
			if w.player.hp <= 5:
				w.log_msg("You lack the vitality to seal a bargain with %s." % String(sd["name"]), "danger")
				return false
			feat["used"] = true
			w.player.hp -= 5
			if art_id != "" and String((cs["artifacts"][art_id] as Dictionary)["status"]) != "held_player":
				claim_artifact(w, art_id, "bargain")
			else:
				w.player.stat_points += 1
				w.log_msg("%s accepts your tribute and imparts ancient clarity (+1 attribute point)." % String(sd["name"]), "lore")
			return true
		"ritual":
			feat["used"] = true
			sst["pacified"] = true
			sst["state"] = "sealed"
			(cs["active_threats"] as Dictionary).erase(w.floor_id)
			w.subjugation = maxi(0, w.subjugation - 2)
			w.gain_xp(30)
			w.log_msg("Your ritual quiets %s's territory (+30 XP, regional threat dispelled)." % String(sd["name"]), "good")
			return true
		"retreat":
			feat["used"] = true
			w.apply_status(w.player, "veiled")
			w.log_msg("You withdraw silently from %s's presence before it turns its full gaze on you." % String(sd["name"]), "info")
			return true
		"challenge":
			feat["used"] = true
			var m := w.current_floor()
			var avatar := String(sd.get("avatar_monster", ""))
			if avatar != "" and w.db.has("monsters", avatar):
				for d8 in Grid.DIRS_8:
					var q := pos + d8
					if m.is_walkable(q) and m.actor_at(q) == null:
						var mon := w._new_monster(avatar, q)
						w._apply_elite(mon, "void")
						mon.name = "Aspect of %s" % String(sd["name"]).split(",")[0]
						mon.unique = true
						if not mon.tags.has("boss"):
							mon.tags.append("boss")
						var bonus_hp := maxi(6, int(mon.base["max_hp"]) * 4 / 10)
						mon.base["max_hp"] = int(mon.base["max_hp"]) + bonus_hp
						mon.hp = int(mon.base["max_hp"])
						mon.base["accuracy"] = int(mon.base.get("accuracy", 0)) + 1
						mon.xp_value = int(mon.xp_value * 2)
						if art_id != "":
							mon.flags["super_mob_artifact"] = art_id
						mon.awake = true
						w._remember_player(mon)
						mon.next_time = w.time + 50
						m.actors.append(mon)
						break
			w.log_msg("You challenge %s—a terrifying aspect manifests!" % String(sd["name"]), "danger")
			return true
	return false


## Applies active living-world threat mutations when the player enters a floor.
## Uses derived RNG so existing floor generation & combat rolls never drift.
static func apply_floor_threat(w: World, fid: String) -> bool:
	if w == null or w.cosmology_state.is_empty():
		return false
	var threats: Dictionary = w.cosmology_state.get("active_threats", {})
	if not threats.has(fid):
		return false
	var th: Dictionary = threats[fid]
	if w.turns > int(th.get("expires_turn", 0)):
		threats.erase(fid)
		return false
	var m := w.current_floor()
	if m == null:
		return false
	var src_id := String(th.get("source_id", ""))
	if w.db.has("entities", src_id):
		discover_entity(w.cosmology_state, src_id, w.turns, "regional_threat")
	elif w.db.has("super_mobs", src_id):
		discover_smob(w.cosmology_state, src_id, w.turns, "regional_threat")
	var hname := String(th.get("hazard", "none"))
	var htile := Ecology.hazard_tile_from_name(hname)
	if htile >= 0:
		var trng := Rng.new(Rng.derive(w.run_seed, "threat:" + fid + ":" + str(th.get("expires_turn", 0))))
		var placed := 0
		for _try in 40:
			if placed >= 4:
				break
			var p := Vector2i(trng.range_i(1, m.width - 2), trng.range_i(1, m.height - 2))
			if m.get_tile(p) == Tiles.FLOOR and p != w.player.pos and m.actor_at(p) == null and m.feature_at(p).is_empty():
				m.set_tile(p, htile)
				placed += 1
	var src_name := src_id.replace("_", " ").capitalize()
	if w.db.has("entities", src_id):
		src_name = String(w.db.get_def("entities", src_id)["name"])
	elif w.db.has("super_mobs", src_id):
		src_name = String(w.db.get_def("super_mobs", src_id)["name"])
	w.log_msg("The air here bends under %s (%s spreads across the floor)." % [src_name, hname.replace("_", " ")], "danger")
	return true


static func discovered_history(cs: Dictionary, limit: int = 20) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var hist: Array = cs.get("history", [])
	for i in range(hist.size() - 1, -1, -1):
		var ev: Dictionary = hist[i]
		if bool(ev.get("discovered", false)) or (cs["discovered_entities"] as Dictionary).has(String(ev.get("actor_id", ""))) or (cs["discovered_smobs"] as Dictionary).has(String(ev.get("actor_id", ""))):
			out.append(ev)
			if out.size() >= limit:
				break
	return out
