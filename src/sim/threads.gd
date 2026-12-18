class_name Threads
extends RefCounted
## M6.6 Organic world threads: per-run seeded subset selection, multi-stage progression,
## delayed aftermath ticks, refusal/abandonment consequences, and non-spoiler summaries.


static func _collect_floor_monsters(db: ContentDB, fid: String, out: Dictionary) -> void:
	if not db.has("floors", fid):
		return
	var fdef := db.get_def("floors", fid)
	for entry in fdef.get("monster_table", []):
		if entry is Dictionary and entry.has("id"):
			out[String(entry["id"])] = true
	for k in ["boss", "guardian"]:
		var b := String(fdef.get(k, ""))
		if b != "":
			out[b] = true


static func init_state(db: ContentDB, atlas: Dictionary, run_seed: int) -> Dictionary:
	var trng := Rng.new(Rng.derive(run_seed, "threads"))
	var preferred: Array[String] = []
	var fallback: Array[String] = []
	var active_floors := {}
	var active_monsters := {}
	for fid in atlas:
		var sfid := String(fid)
		active_floors[sfid] = true
		_collect_floor_monsters(db, sfid, active_monsters)
		for pt in atlas[fid]:
			var tfid := String(pt.get("target", ""))
			active_floors[tfid] = true
			_collect_floor_monsters(db, tfid, active_monsters)
	var active_npcs := {}
	for nid in db.ids("npcs"):
		for nf in db.get_def("npcs", nid).get("floors", []):
			if active_floors.has(String(nf)):
				active_npcs[String(nid)] = true
				break
	for tid in db.ids("threads"):
		var tdef := db.get_def("threads", tid)
		var tk := String(tdef["trigger_kind"])
		var gk := String(tdef["goal_kind"])
		var tref := String(tdef["trigger_ref"])
		var gref := String(tdef["goal_ref"])
		var npc_id := String(tdef.get("npc_id", ""))
		var fits := true
		if tk == "floor" and not active_floors.has(tref):
			fits = false
		if gk == "visit_floor" and not active_floors.has(gref):
			fits = false
		if tk == "boss" and not active_monsters.has(tref):
			fits = false
		if gk == "kill_monster" and not active_monsters.has(gref):
			fits = false
		if tk == "npc" and not active_npcs.has(tref):
			fits = false
		if gk == "npc_talk" and not active_npcs.has(gref):
			fits = false
		if npc_id != "" and not active_npcs.has(npc_id):
			fits = false
		if fits:
			preferred.append(String(tid))
		else:
			fallback.append(String(tid))
	preferred.sort()
	fallback.sort()
	var pool: Array[String] = []
	var target_count := mini(8, db.ids("threads").size())
	while pool.size() < target_count and not preferred.is_empty():
		var idx := trng.range_i(0, preferred.size() - 1)
		pool.append(preferred[idx])
		preferred.remove_at(idx)
	while pool.size() < target_count and not fallback.is_empty():
		var idx := trng.range_i(0, fallback.size() - 1)
		pool.append(fallback[idx])
		fallback.remove_at(idx)
	return {
		"pool": pool,
		"active": {},
		"completed": [],
		"refused": [],
		"failed": [],
		"pending": [],
	}


static func is_known(state: Dictionary, tid: String) -> bool:
	return state.get("active", {}).has(tid) or (state.get("completed", []) as Array).has(tid) or (state.get("refused", []) as Array).has(tid) or (state.get("failed", []) as Array).has(tid)


static func activate(state: Dictionary, tid: String, turn: int) -> bool:
	if is_known(state, tid):
		return false
	var active: Dictionary = state.get("active", {})
	active[tid] = {"accepted_turn": turn, "progress": 0}
	state["active"] = active
	return true


static func matching_threads_for_npc(state: Dictionary, db: ContentDB, npc_id: String, active_only: bool = false) -> Array[String]:
	var out: Array[String] = []
	var candidate_ids: Array = []
	if active_only:
		candidate_ids = state.get("active", {}).keys()
	else:
		var seen := {}
		for tid in state.get("pool", []):
			seen[String(tid)] = true
			candidate_ids.append(String(tid))
		for tid in state.get("active", {}):
			if not seen.has(String(tid)):
				candidate_ids.append(String(tid))
	candidate_ids.sort()
	for tid in candidate_ids:
		if not db.has("threads", String(tid)):
			continue
		var tdef := db.get_def("threads", String(tid))
		var is_active: bool = state.get("active", {}).has(String(tid))
		if not active_only and not is_active and String(tdef["trigger_kind"]) != "npc":
			continue
		if (String(tdef["npc_id"]) == npc_id or (String(tdef["goal_kind"]) == "npc_talk" and String(tdef["goal_ref"]) == npc_id)):
			if not (state.get("completed", []) as Array).has(tid) and not (state.get("refused", []) as Array).has(tid) and not (state.get("failed", []) as Array).has(tid):
				out.append(String(tid))
	return out
