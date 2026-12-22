class_name SaveCheck
extends RefCounted
## Structural check of a parsed save before any object is built from it.
## A corrupt or hand-edited save must produce a readable error, never a
## crash or a half-built world. World.from_dict calls this first.

const ACTOR_KEYS := ["id", "t", "name", "glyph", "color", "player", "x", "y", "hp", "base",
	"level", "xp", "xpv", "next", "statuses", "inv", "eq", "traits", "tags", "awake",
	"unique", "species", "class", "mask", "mask_risk",
	"stat_points", "talent_points", "resource", "talents", "cooldowns",
	"resists", "specials", "elite", "flags"]
const ITEM_KEYS := ["id", "t", "q", "x", "y", "rar", "aff", "buc", "idn", "mods", "res", "dt", "st"]
# Optional item keys are allowed and absent in older saves: "drp" (the player
# dropped this item on purpose; automation leaves it alone) is read with a
# default of false by Item.from_dict, so it must never be required here.
const FLOOR_KEYS := ["floor_id", "depth", "w", "h", "tiles", "explored", "up", "down", "exit", "actors", "items", "features", "portals"]


static func problems(d: Dictionary, db: ContentDB) -> PackedStringArray:
	var out: PackedStringArray = []
	var st_val := int(d.get("state", -1))
	if st_val < 0 or st_val > 2:
		out.append("state is invalid")
	if typeof(d.get("player")) != TYPE_DICTIONARY:
		out.append("player record is missing or not an object")
	else:
		_actor(d["player"], db, "player", out)
		if st_val == 0 and int(d["player"].get("hp", 0)) <= 0:
			out.append("living player must have positive hp")
	if typeof(d.get("floors")) != TYPE_DICTIONARY or d["floors"].is_empty():
		out.append("floors are missing")
	else:
		for key in d["floors"]:
			_floor(d["floors"][key], db, "floor %s" % key, out)
	if typeof(d.get("log")) != TYPE_ARRAY:
		out.append("log is not a list")
	else:
		for msg in d["log"]:
			if typeof(msg) != TYPE_DICTIONARY or not (msg.has("t") and msg.has("k") and msg.has("n")):
				out.append("log entry is malformed")
				break
	if typeof(d.get("rng")) != TYPE_STRING or not String(d["rng"]).is_valid_int():
		out.append("random state is malformed")
	if typeof(d.get("id_known")) != TYPE_DICTIONARY or typeof(d.get("id_aliases")) != TYPE_DICTIONARY or typeof(d.get("uniques")) != TYPE_ARRAY:
		out.append("discovery state is malformed")
	if typeof(d.get("contract")) != TYPE_STRING or typeof(d.get("contract_log")) != TYPE_DICTIONARY or int(d.get("subjugation", -1)) < 0 or int(d.get("contract_progress", -1)) < 0:
		out.append("contract or subjugation state is malformed")
	var conduct: Variant = d.get("conduct", null)
	if conduct != null and typeof(conduct) != TYPE_DICTIONARY:
		out.append("conduct state is malformed")
	if typeof(d.get("floor_id")) != TYPE_STRING or not db.has("floors", String(d.get("floor_id", ""))):
		out.append("floor_id is missing or unknown")
	elif typeof(d.get("player")) == TYPE_DICTIONARY and typeof(d.get("floors")) == TYPE_DICTIONARY:
		var cfid := String(d.get("floor_id", ""))
		if (d["floors"] as Dictionary).has(cfid) and typeof(d["floors"][cfid]) == TYPE_DICTIONARY:
			var cf: Dictionary = d["floors"][cfid]
			var cw := int(cf.get("w", 0))
			var ch := int(cf.get("h", 0))
			var pd: Dictionary = d["player"]
			if cw > 0 and ch > 0 and pd.has("x") and pd.has("y"):
				var px := int(pd["x"])
				var py := int(pd["y"])
				if px < 0 or px >= cw or py < 0 or py >= ch:
					out.append("player position (%d, %d) is out of bounds for floor '%s' (%dx%d)" % [px, py, cfid, cw, ch])
	if typeof(d.get("atlas")) != TYPE_DICTIONARY or typeof(d.get("visited_floors")) != TYPE_ARRAY or int(d.get("max_sphere_reached", 0)) < 1:
		out.append("atlas or visited_floors state is malformed")
	else:
		for afid in d["atlas"]:
			if not db.has("floors", String(afid)) or typeof(d["atlas"][afid]) != TYPE_ARRAY:
				out.append("atlas entry '%s' is malformed" % str(afid))
				break
			for apt in d["atlas"][afid]:
				if typeof(apt) != TYPE_DICTIONARY or not db.has("floors", String(apt.get("target", ""))):
					out.append("atlas portal target on '%s' is invalid" % str(afid))
					break
	if typeof(d.get("npc_standing")) != TYPE_DICTIONARY or typeof(d.get("faction_flags")) != TYPE_DICTIONARY or typeof(d.get("npcs_met")) != TYPE_ARRAY:
		out.append("npc or faction state is malformed")
	var ts: Variant = d.get("threads_state")
	if typeof(ts) != TYPE_DICTIONARY or not (ts.has("pool") and ts.has("active") and ts.has("completed") and ts.has("refused") and ts.has("failed") and ts.has("pending")):
		out.append("threads_state is malformed")
	elif typeof(ts["pool"]) != TYPE_ARRAY or typeof(ts["active"]) != TYPE_DICTIONARY or typeof(ts["completed"]) != TYPE_ARRAY or typeof(ts["refused"]) != TYPE_ARRAY or typeof(ts["failed"]) != TYPE_ARRAY or typeof(ts["pending"]) != TYPE_ARRAY:
		out.append("threads_state has invalid field types")
	if not Cosmology.is_valid_state(d.get("cosmology_state")):
		out.append("cosmology_state is malformed")
	var cov: Variant = d.get("covenants_state", null)
	if cov != null and not Covenants.is_valid_state(cov):
		out.append("covenants_state is malformed")
	var riv: Variant = d.get("rivals_state", null)
	if riv != null and not Rivals.is_valid_state(riv):
		out.append("rivals_state is malformed")
	var desp: Variant = d.get("desperation", null)
	if desp != null and typeof(desp) != TYPE_DICTIONARY:
		out.append("desperation state is malformed")
	return out


static func _has_keys(v: Variant, keys: Array, where: String, out: PackedStringArray) -> bool:
	if typeof(v) != TYPE_DICTIONARY:
		out.append("%s is not an object" % where)
		return false
	for k in keys:
		if not v.has(k):
			out.append("%s is missing '%s'" % [where, k])
			return false
	return true


static func _list(v: Variant, where: String, out: PackedStringArray) -> bool:
	if typeof(v) != TYPE_ARRAY:
		out.append("%s is not a list" % where)
		return false
	return true


static func _item(v: Variant, db: ContentDB, where: String, out: PackedStringArray) -> void:
	if not _has_keys(v, ITEM_KEYS, where, out):
		return
	if not db.has("items", String(v["t"])):
		out.append("%s refers to unknown item '%s'" % [where, str(v["t"])])
	if int(v["q"]) < 1:
		out.append("%s has non-positive quantity" % where)
	if not (String(v["rar"]) in ["common", "uncommon", "rare", "artifact"]):
		out.append("%s has invalid rarity '%s'" % [where, str(v["rar"])])
	if not (String(v["buc"]) in ["blessed", "uncursed", "cursed"]):
		out.append("%s has invalid buc '%s'" % [where, str(v["buc"])])
	if typeof(v["aff"]) != TYPE_ARRAY or typeof(v["idn"]) != TYPE_BOOL or typeof(v["mods"]) != TYPE_DICTIONARY or typeof(v["res"]) != TYPE_DICTIONARY:
		out.append("%s has malformed affix or identification data" % where)


static func _actor(v: Variant, db: ContentDB, where: String, out: PackedStringArray) -> void:
	if not _has_keys(v, ACTOR_KEYS, where, out):
		return
	if typeof(v["base"]) != TYPE_DICTIONARY or typeof(v["flags"]) != TYPE_DICTIONARY or typeof(v["eq"]) != TYPE_DICTIONARY:
		out.append("%s has malformed stats, flags or equipment" % where)
		return
	if not Masks.is_valid(String(v["mask"])):
		out.append("%s has unknown mask '%s'" % [where, str(v["mask"])])
	if int(v["mask_risk"]) < 0:
		out.append("%s has negative mask risk" % where)
	if int(v["stat_points"]) < 0 or int(v["talent_points"]) < 0 or int(v["resource"]) < 0:
		out.append("%s has negative points or resource" % where)
	if typeof(v["talents"]) != TYPE_DICTIONARY or typeof(v["cooldowns"]) != TYPE_DICTIONARY:
		out.append("%s has malformed talents or cooldowns" % where)
		return
	for tid in v["talents"]:
		if not db.has("talents", String(tid)):
			out.append("%s refers to unknown talent '%s'" % [where, str(tid)])
		elif int(v["talents"][tid]) < 1:
			out.append("%s has non-positive rank for talent '%s'" % [where, str(tid)])
	if typeof(v["resists"]) != TYPE_DICTIONARY or typeof(v["specials"]) != TYPE_ARRAY or typeof(v["elite"]) != TYPE_BOOL:
		out.append("%s has malformed resistances or specials" % where)
		return
	for dt in v["resists"]:
		if not ContentSchema.DAMAGE_TYPES.has(String(dt)):
			out.append("%s has unknown damage type '%s'" % [where, str(dt)])
	if bool(v["player"]):
		if not db.has("species", String(v["species"])) or not db.has("classes", String(v["class"])):
			out.append("%s has unknown species or class" % where)
	elif not db.has("monsters", String(v["t"])):
		out.append("%s refers to unknown monster '%s'" % [where, str(v["t"])])
	for k in ["statuses", "inv", "traits", "tags"]:
		if not _list(v[k], "%s %s" % [where, k], out):
			return
	for s in v["statuses"]:
		if not _has_keys(s, ["id", "turns"], where + " status", out):
			return
		if not db.has("statuses", String(s["id"])):
			out.append("%s has unknown status '%s'" % [where, str(s["id"])])
		if int(s["turns"]) < 0:
			out.append("%s status has negative turns" % where)
	for it in v["inv"]:
		_item(it, db, where + " inventory item", out)
	for slot in v["eq"]:
		if not Actor.SLOTS.has(slot):
			out.append("%s has unknown equipment slot '%s'" % [where, str(slot)])
		_item(v["eq"][slot], db, "%s %s" % [where, slot], out)


static func _floor(v: Variant, db: ContentDB, where: String, out: PackedStringArray) -> void:
	if not _has_keys(v, FLOOR_KEYS, where, out):
		return
	if typeof(v["floor_id"]) != TYPE_STRING or not db.has("floors", String(v["floor_id"])):
		out.append("%s has unknown floor_id '%s'" % [where, str(v["floor_id"])])
	if not _list(v["portals"], where + " portals", out):
		return
	for pt in v["portals"]:
		if typeof(pt) != TYPE_DICTIONARY or not (pt.has("x") and pt.has("y") and pt.has("target")) or not db.has("floors", String(pt["target"])):
			out.append("%s has malformed portal" % where)
			return
	var w_i := int(v["w"])
	var h_i := int(v["h"])
	var cells := w_i * h_i
	if w_i <= 0 or h_i <= 0 or cells <= 0 or typeof(v["tiles"]) != TYPE_STRING or typeof(v["explored"]) != TYPE_STRING:
		out.append("%s has malformed terrain" % where)
		return
	if Marshalls.base64_to_raw(String(v["tiles"])).size() != cells or Marshalls.base64_to_raw(String(v["explored"])).size() != cells:
		out.append("%s terrain does not match its size" % where)
	for k in ["up", "down", "exit"]:
		if typeof(v[k]) != TYPE_ARRAY or v[k].size() != 2:
			out.append("%s has a malformed '%s' position" % [where, k])
	if _list(v["actors"], where + " actors", out):
		for a in v["actors"]:
			_actor(a, db, where + " actor", out)
			if typeof(a) == TYPE_DICTIONARY and a.has("x") and a.has("y"):
				var ax := int(a["x"])
				var ay := int(a["y"])
				if ax < 0 or ax >= w_i or ay < 0 or ay >= h_i:
					out.append("%s actor position (%d, %d) is out of bounds (%dx%d)" % [where, ax, ay, w_i, h_i])
	if _list(v["items"], where + " items", out):
		for it in v["items"]:
			_item(it, db, where + " item", out)
	if not _list(v["features"], where + " features", out):
		return
	for f in v["features"]:
		if not _has_keys(f, ["kind", "sub", "x", "y", "revealed", "used"], where + " feature", out):
			return
		if String(f["kind"]) == "merchant" and f.has("stock"):
			if typeof(f["stock"]) != TYPE_ARRAY:
				out.append("%s merchant stock is not a list" % where)
				return
			for entry in f["stock"]:
				if typeof(entry) != TYPE_DICTIONARY or not (entry.has("id") and entry.has("price_hp") and entry.has("sold")) or not db.has("items", String(entry["id"])) or int(entry["price_hp"]) < 0:
					out.append("%s merchant stock entry is malformed" % where)
					return
