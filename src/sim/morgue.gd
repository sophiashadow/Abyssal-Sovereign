class_name Morgue
extends RefCounted
## Pure-observer roguelike Morgue file formatter and offline Daily Seed helper.
## Never mutates World or consumes Rng.

const ESCAPE_SPELLS: Array[String] = [
	"phase_step", "blink_swap", "sanctuary_ward",
	"haste_litany", "audit_banish", "quiet_shroud",
]
const DEFENSIVE_RELIC_STATUSES: Array[String] = [
	"halo_aegis", "almoners_grace", "warden_seal_work", "rime_bell_work",
	"unwritten_ledger_work", "salt_hourglass_work", "ash_reliquary_work",
	"sun_coin_work", "witness_mirror_work",
]
const SURVIVAL_TALENT_EFFECTS: Array[String] = [
	"shield_brace", "unyielding_march", "break_the_chain", "veil_step",
	"backstep", "fade_to_ash", "threshold_hold", "transmute_pain",
	"volatile_salve", "sanctify_ground", "summon_ward_sigil", "philosophers_loan",
]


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


## T2.5 Pure observer: voluntary conduct mastery seals derived from T1.5 flags.
## Never mutates World or consumes Rng, and grants zero gameplay power.
static func conduct_seals(w: World) -> PackedStringArray:
	var out: PackedStringArray = []
	if w == null:
		return out
	var prefix := "Seal: " if w.state == World.State.WON else "Held: "
	if w.conduct_no_damage:
		out.append(prefix + "Untouched (no damage taken)")
	if w.conduct_no_healing:
		out.append(prefix + "Unmended (no healing used)")
	if w.conduct_melee_only:
		out.append(prefix + "Steel Only (melee attacks only)")
	return out


## Known, unspent survival tools remaining on death. Pure observer: never
## mutates World or consumes Rng, and never leaks unidentified consumables.
static func unused_lifelines(w: World, db: ContentDB) -> PackedStringArray:
	var out: PackedStringArray = []
	if w == null or w.player == null or db == null or w.state == World.State.WON:
		return out
	var p := w.player
	for it in p.inventory:
		var d := it.def(db)
		var kind := String(d.get("kind", ""))
		if kind == "consumable":
			if not w.is_item_identified(it):
				continue
			var eff := String(d.get("effect", ""))
			var spell := String(d.get("spell", ""))
			if eff == "heal" or (eff == "scroll" and spell == "reclaim_vigor"):
				out.append(w.item_name(it))
			elif eff == "scroll" and spell in ESCAPE_SPELLS:
				out.append(w.item_name(it))
		elif kind == "relic":
			var ws := String(d.get("work_status", ""))
			if ws != "" and ws in DEFENSIVE_RELIC_STATUSES and not p.has_status(ws):
				var hpc := int(d.get("work_cost_hp", 0))
				var tag := "relic, %d HP" % hpc if hpc > 0 else "relic"
				out.append("%s (%s)" % [w.item_name(it), tag])
	for tid in p.talents:
		var rk := int(p.talents[tid])
		if rk <= 0 or not db.has("talents", String(tid)):
			continue
		var td := db.get_def("talents", String(tid))
		if String(td.get("kind", "")) != "active":
			continue
		if not (String(td.get("effect", "")) in SURVIVAL_TALENT_EFFECTS):
			continue
		if int(p.cooldowns.get(tid, 0)) > 0:
			continue
		if p.resource < int(td.get("cost", 0)):
			continue
		out.append("%s (talent ready)" % String(td.get("name", tid)))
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
	if db.is_modded():
		lines.append("Mods:      %s (%s)" % [", ".join(db.loaded_mods), db.mod_fingerprint()])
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

	if not won:
		var lifelines := unused_lifelines(w, db)
		if not lifelines.is_empty():
			lines.append("")
			lines.append("--- Unused Lifelines ---")
			for lf in lifelines:
				lines.append("  " + lf)

	var seals := conduct_seals(w)
	if not seals.is_empty():
		lines.append("")
		lines.append("--- Conducts & Seals ---")
		for sl in seals:
			lines.append("  " + sl)

	lines.append("")
	lines.append("--- Final Moments ---")
	var moments := last_moments(w, 10)
	if moments.is_empty():
		lines.append("  (no final log entries)")
	else:
		for m in moments:
			lines.append("  " + m)
	return "\n".join(lines) + "\n"
