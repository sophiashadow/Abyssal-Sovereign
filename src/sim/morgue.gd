class_name Morgue
extends RefCounted
## Pure-observer roguelike Morgue file formatter and offline Daily Seed helper.
## Never mutates World or consumes Rng.


static func daily_label(date_str: String = "") -> String:
	var day := date_str if date_str != "" else Time.get_date_string_from_system(true)
	return "daily:" + day


static func daily_seed(date_str: String = "") -> int:
	return Rng.derive(0, daily_label(date_str))


static func last_moments(w: World, limit: int = 6) -> PackedStringArray:
	var out: PackedStringArray = []
	if w == null or w.messages.is_empty() or limit <= 0:
		return out
	var start := maxi(0, w.messages.size() - limit)
	for i in range(start, w.messages.size()):
		var txt := String(w.messages[i].get("t", "")).strip_edges()
		if txt != "":
			out.append(txt)
	return out


static func format(w: World, db: ContentDB) -> String:
	if w == null or w.player == null or db == null:
		return ""
	var p := w.player
	var fd := w.current_floor_def()
	var won := w.state == World.State.WON
	var vic := w.victory_kind() if won else {}
	var loss := {} if won else w.named_loss()
	var outcome := String(vic.get("title", "Victory")) if won else ("Loss: " + String(loss.get("title", "Fallen")))
	var epitaph := String(vic.get("epitaph", "")) if won else String(loss.get("epitaph", ""))
	var sp_name := String(db.get_def("species", p.species_id).get("name", p.species_id))
	var cl_name := String(db.get_def("classes", p.class_id).get("name", p.class_id))
	var prof_name := String(Difficulty.profile(db, w.difficulty).get("name", w.difficulty.capitalize()))
	var pname := p.name.left(1).to_upper() + p.name.substr(1) if p.name != "" else "Unnamed"

	var lines: PackedStringArray = []
	lines.append("=== ABYSSAL SOVEREIGN — MORGUE FILE ===")
	lines.append("Outcome:   %s" % outcome)
	if epitaph != "":
		lines.append("Epitaph:   %s" % epitaph)
	if not won:
		var cause := w.death_cause if w.death_cause != "" else "the dark"
		lines.append("Cause:     Slain by %s in %s" % [cause, String(fd.get("name", w.floor_id))])
	else:
		lines.append("Location:  %s (Sphere %d)" % [String(fd.get("name", w.floor_id)), w.depth])
	lines.append("")
	lines.append("%s, %s %s — Level %d (%s)" % [pname, sp_name, cl_name, p.level, prof_name])
	lines.append("Turns: %d   Seed: %d   Depth: Sphere %d (%s)" % [w.turns, w.run_seed, w.depth, String(fd.get("name", w.floor_id))])
	lines.append("Journey: %d floors visited, %d NPCs met, %d threads settled" % [
		w.visited_floors.size(), w.npcs_met.size(), w.resolved_thread_count()
	])
	lines.append("Ways: Return %d / Serpent %d / Apotheosis %d   Subjugation %d/%d" % [
		w.way_return, w.way_serpent, w.apotheosis, w.subjugation, World.SUBJUGATION_LIMIT
	])
	if p.has_trait("mask_stances"):
		lines.append("Mask: %s (Risk %d/%d)" % [Masks.label(p.mask), p.mask_risk, World.MASK_RISK_MAX])
	lines.append("")
	lines.append("--- Vitals & Stats ---")
	lines.append("HP: %d/%d   %s: %d/%d   ATK %d   DEF %d   EVA %d" % [
		p.hp, p.stat("max_hp"), p.resource_label(), p.resource, p.max_resource(),
		p.stat("accuracy"), p.stat("defense"), p.stat("evasion")
	])
	lines.append("Might %d   Agility %d   Will %d   Max Sphere Reached %d" % [
		p.stat("might"), p.stat("agility"), p.stat("will"), w.max_sphere_reached
	])
	var res_parts: PackedStringArray = []
	for dt in ContentSchema.DAMAGE_TYPES:
		var rv := p.resist(dt)
		if rv != 0:
			res_parts.append("%s %+d%%" % [dt.capitalize(), rv])
	if not res_parts.is_empty():
		lines.append("Resists: " + ", ".join(res_parts))

	lines.append("")
	lines.append("--- Equipment & Relics ---")
	for slot in Actor.SLOTS:
		var eq := p.equipped(slot)
		lines.append("  %-7s: %s" % [slot.capitalize(), w.item_name(eq) if eq != null else "(empty)"])
	var relic_names: PackedStringArray = []
	for it in p.inventory:
		if String(it.def(db).get("kind", "")) == "relic":
			relic_names.append(w.item_name(it))
	lines.append("  Relics : %s" % (", ".join(relic_names) if not relic_names.is_empty() else "(none carried)"))

	lines.append("")
	lines.append("--- Talents ---")
	var t_lines: PackedStringArray = []
	for tid in p.talents:
		var rk := int(p.talents[tid])
		if rk > 0 and db.has("talents", String(tid)):
			t_lines.append("%s (Rank %d)" % [String(db.get_def("talents", String(tid)).get("name", tid)), rk])
	lines.append("  " + (", ".join(t_lines) if not t_lines.is_empty() else "(none learned)"))

	if w.contract != "" or not w.contract_log.is_empty():
		lines.append("")
		lines.append("--- Contracts ---")
		if w.contract != "" and db.has("contracts", w.contract):
			lines.append("  Active: %s" % String(db.get_def("contracts", w.contract).get("name", w.contract)))
		for cid in w.contract_log:
			var cname := String(db.get_def("contracts", String(cid)).get("name", cid)) if db.has("contracts", String(cid)) else String(cid)
			lines.append("  %s: %s" % [cname, String(w.contract_log[cid])])

	lines.append("")
	lines.append("--- Final Moments ---")
	var moments := last_moments(w, 10)
	if moments.is_empty():
		lines.append("  (no final log entries)")
	else:
		for m in moments:
			lines.append("  " + m)
	return "\n".join(lines) + "\n"
