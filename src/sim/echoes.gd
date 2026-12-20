class_name Echoes
extends RefCounted
## T4.1 Depth-capped Fallen Exile echo encounters from local Morgue files.
## Pure string parser and stat-capped actor builder; opt-in and never unbalances
## early Spheres or fails when no Morgue exists.


static func parse_morgue_text(text: String) -> Dictionary:
	if text.strip_edges() == "":
		return {}
	var lines := text.split("\n")
	var info := {"name": "", "species": "human", "class": "fallen_knight", "level": 1, "depth": 1, "cause": "the dark"}
	var found_header := false
	for raw in lines:
		var line := raw.strip_edges()
		if line.begins_with("Cause:"):
			info["cause"] = line.trim_prefix("Cause:").strip_edges()
		elif line.find("— Level ") >= 0:
			var left := line.split("— Level ")[0].strip_edges()
			var right := line.split("— Level ")[1].strip_edges()
			if left.find(",") >= 0:
				info["name"] = left.split(",")[0].strip_edges()
			var lvl_str := right.split(" ")[0].strip_edges()
			if lvl_str.is_valid_int():
				info["level"] = maxi(1, lvl_str.to_int())
			found_header = info["name"] != ""
		elif line.find("Depth: Sphere ") >= 0:
			var tail := line.split("Depth: Sphere ")[1].strip_edges()
			var d_str := tail.split(" ")[0].strip_edges()
			if d_str.is_valid_int():
				info["depth"] = clampi(d_str.to_int(), 1, 7)
	return info if found_header else {}


## Builds an echo actor strictly capped to the floor's power budget so a dead
## endgame run can never create an unfair early-floor ambush.
static func build_echo_actor(db: ContentDB, info: Dictionary, floor_depth: int, actor_id: int, pos: Vector2i) -> Actor:
	if db == null or info.is_empty():
		return null
	var d := clampi(floor_depth, 1, 7)
	var base_mon := "catalogued_dead" if db.has("monsters", "catalogued_dead") else db.ids("monsters")[0]
	var a := Actor.new()
	a.id = actor_id
	a.template_id = base_mon
	a.is_player = false
	a.name = "Echo of %s" % String(info.get("name", "an Exile"))
	a.glyph = "e"
	a.color = "#c77dff"
	a.pos = pos
	a.db = db
	a.tags = ["echo", "undead"]
	var raw_lvl := int(info.get("level", 1))
	var capped_hp := clampi(6 + raw_lvl * 2, 8, 12 + d * 8)
	var capped_acc := clampi(raw_lvl / 2, 0, d + 2)
	var capped_eva := clampi(raw_lvl / 3, 0, d + 1)
	var capped_def := clampi(raw_lvl / 4, 0, 1 + d / 2)
	var dmg_max := mini(2 + d, 2 + raw_lvl / 3)
	a.base = {
		"max_hp": capped_hp,
		"damage": "1d%d" % maxi(3, dmg_max),
		"accuracy": capped_acc,
		"evasion": capped_eva,
		"defense": capped_def,
		"speed": 95,
		"perception": 6,
	}
	a.hp = capped_hp
	a.xp_value = 12 + d * 6
	a.awake = false
	return a
