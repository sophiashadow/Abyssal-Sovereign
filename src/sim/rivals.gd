class_name Rivals
extends RefCounted
## T3.3 Coarse-tick autonomous rival delvers leaving readable footprints.
## Uses its own dedicated RNG state inside `World.rivals_state` so dungeon
## generation, combat, and Replay determinism never drift.

const RIVAL_INTERVAL := 25
const MAX_TRACES := 24


static func empty_state(run_seed: int = 0) -> Dictionary:
	var rrng := Rng.new(Rng.derive(run_seed, "rivals"))
	return {
		"next_tick_turn": RIVAL_INTERVAL,
		"rng_state": rrng.get_state_string(),
		"rivals": [],
		"traces": {}, # floor_id -> Array[String rival_name]
	}


static func init_state(atlas: Dictionary, run_seed: int) -> Dictionary:
	var st := empty_state(run_seed)
	var floor_ids: Array[String] = []
	for fid in atlas:
		var fs := String(fid)
		if fs != "sealed_stair":
			floor_ids.append(fs)
	floor_ids.sort()
	if floor_ids.is_empty():
		return st
	var rrng := Rng.new(0)
	rrng.set_state_string(String(st["rng_state"]))
	var rivals: Array = []
	for spec in [
		{"id": "malen", "name": "Brother Malen"},
		{"id": "vespera", "name": "Vespera of the Salt"},
	]:
		var start_fid := floor_ids[rrng.range_i(0, floor_ids.size() - 1)]
		rivals.append({
			"id": spec["id"],
			"name": spec["name"],
			"floor_id": start_fid,
			"steps": 0,
		})
	st["rivals"] = rivals
	st["rng_state"] = rrng.get_state_string()
	return st


static func is_valid_state(v: Variant) -> bool:
	if typeof(v) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = v
	return (
		d.has("next_tick_turn") and d.has("rng_state")
		and d.has("rivals") and d.has("traces")
		and typeof(d["rivals"]) == TYPE_ARRAY
		and typeof(d["traces"]) == TYPE_DICTIONARY
		and String(d["rng_state"]).is_valid_int()
	)


static func advance_if_due(w: World) -> int:
	if w == null or w.state != World.State.PLAYING:
		return 0
	if not is_valid_state(w.rivals_state):
		return 0
	var st: Dictionary = w.rivals_state
	var next_t := int(st.get("next_tick_turn", RIVAL_INTERVAL))
	if w.turns < next_t:
		return 0
	st["next_tick_turn"] = w.turns + RIVAL_INTERVAL
	var rrng := Rng.new(0)
	rrng.set_state_string(String(st["rng_state"]))
	var traces: Dictionary = st["traces"]
	var moved := 0
	for rv in st["rivals"]:
		if typeof(rv) != TYPE_DICTIONARY:
			continue
		var cur_fid := String(rv.get("floor_id", ""))
		var links: Array = w.atlas.get(cur_fid, [])
		var choices: Array[String] = []
		for lk in links:
			var tgt := String(lk.get("target", ""))
			if tgt != "" and tgt != "sealed_stair":
				choices.append(tgt)
		if choices.is_empty():
			for fid in w.atlas:
				var fs := String(fid)
				if fs != "sealed_stair" and fs != cur_fid:
					choices.append(fs)
			choices.sort()
		if choices.is_empty():
			continue
		var next_fid := choices[rrng.range_i(0, choices.size() - 1)]
		rv["floor_id"] = next_fid
		rv["steps"] = int(rv.get("steps", 0)) + 1
		var rname := String(rv.get("name", "An exile"))
		var flist: Array = traces.get(next_fid, [])
		if not flist.has(rname):
			flist.append(rname)
			traces[next_fid] = flist
		moved += 1
	# Bound stored traces deterministically.
	while traces.size() > MAX_TRACES:
		var keys: Array[String] = []
		for k in traces:
			keys.append(String(k))
		keys.sort()
		traces.erase(keys[0])
	st["rng_state"] = rrng.get_state_string()
	return moved


## Places a single readable footprint marker if a rival passed through `m.floor_id`.
static func stamp_trace_on_floor(w: World, m: FloorMap) -> bool:
	if w == null or m == null or not is_valid_state(w.rivals_state):
		return false
	var traces: Dictionary = w.rivals_state["traces"]
	if not traces.has(m.floor_id):
		return false
	for f in m.features:
		if String(f.get("kind", "")) == "rival_trace":
			return false
	var names: Array = traces[m.floor_id]
	if names.is_empty():
		return false
	var spot := Vector2i(-1, -1)
	for r in m.rooms:
		var c := Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
		if m.in_bounds(c) and m.get_tile(c) == Tiles.FLOOR and m.feature_at(c).is_empty():
			spot = c
			break
	if spot.x < 0:
		for y in m.height:
			for x in m.width:
				var c := Vector2i(x, y)
				if m.get_tile(c) == Tiles.FLOOR and m.feature_at(c).is_empty():
					spot = c
					break
			if spot.x >= 0:
				break
	if spot.x < 0:
		return false
	m.features.append({
		"kind": "rival_trace",
		"sub": String(names[0]),
		"x": spot.x, "y": spot.y,
		"revealed": true, "used": false,
	})
	return true
