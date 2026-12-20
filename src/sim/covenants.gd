class_name Covenants
extends RefCounted
## T3.2 Conduct-driven patron covenants & opt-in curse-lock bargains.
## Pure RefCounted definitions and state helpers; zero RNG or Node coupling.

const DEFS := {
	"quiet_witness": {
		"name": "Covenant of the Quiet Witness",
		"taboo": "false_light",
		"taboo_desc": "Never drink False Light.",
		"mods": {"sight": 1},
		"resists": {"void": 10},
	},
	"iron_debt": {
		"name": "Covenant of the Iron Debt",
		"taboo": "heal_item",
		"taboo_desc": "Never consume healing salves or tinctures.",
		"mods": {"defense": 2, "might": 1},
		"resists": {},
	},
	"ash_penitent": {
		"name": "Covenant of the Ash Penitent",
		"taboo": "ranged",
		"taboo_desc": "Strike only by hand (no ranged shots or projectiles).",
		"mods": {"damage": 1},
		"resists": {"fire": 20},
	},
	"oath_lock": {
		"name": "Curse-Lock Bargain",
		"taboo": "",
		"taboo_desc": "Permanently binds an equipped item as cursed until uncursed.",
		"mods": {"accuracy": 2, "damage": 1, "will": 2},
		"resists": {},
	},
}


static func empty_state() -> Dictionary:
	return {"active": [], "broken": []}


static func is_valid_state(v: Variant) -> bool:
	if typeof(v) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = v
	return d.has("active") and d.has("broken") and typeof(d["active"]) == TYPE_ARRAY and typeof(d["broken"]) == TYPE_ARRAY


static func ids() -> Array[String]:
	var out: Array[String] = []
	for k in DEFS:
		out.append(String(k))
	out.sort()
	return out


static func has_def(cid: String) -> bool:
	return DEFS.has(cid)


static func label(cid: String) -> String:
	return String(DEFS.get(cid, {}).get("name", cid))


static func taboo_of(cid: String) -> String:
	return String(DEFS.get(cid, {}).get("taboo", ""))


static func mod_sum(active: Array, stat_name: String) -> int:
	if active.is_empty():
		return 0
	var total := 0
	for cid in active:
		var d: Dictionary = DEFS.get(String(cid), {})
		total += int(d.get("mods", {}).get(stat_name, 0))
	return total


static func resist_sum(active: Array, dmg_type: String) -> int:
	if active.is_empty():
		return 0
	var total := 0
	for cid in active:
		var d: Dictionary = DEFS.get(String(cid), {})
		total += int(d.get("resists", {}).get(dmg_type, 0))
	return total
