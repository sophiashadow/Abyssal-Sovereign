class_name Explain
extends RefCounted
## Central explanation registry ("Explain Everything") for Abyssal Sovereign.
## Powers custom floating tooltips, keyboard focus footers, Look/inspect cards,
## and touch tap explanations without touching World, Rng, or saves.


static func make(title: String, body: String, key: String = "", meta: String = "", accent: Color = Palette.GOLD) -> Dictionary:
	return {
		"title": title,
		"key": key,
		"body": body,
		"meta": meta,
		"accent": accent,
	}


static func format_inline(info: Dictionary) -> String:
	if info.is_empty():
		return ""
	var t := String(info.get("title", ""))
	var k := String(info.get("key", ""))
	var b := String(info.get("body", ""))
	var m := String(info.get("meta", ""))
	var head := "%s [%s]" % [t, k] if (t != "" and k != "") else t
	var parts: PackedStringArray = []
	if head != "":
		parts.append(head)
	if b != "":
		parts.append(b)
	if m != "":
		parts.append(m)
	return " — ".join(parts) if parts.size() <= 2 else "%s: %s (%s)" % [parts[0], parts[1], parts[2]]


static func _k(settings: GameSettings, action_id: String) -> String:
	if settings == null:
		return ""
	return GameSettings.key_display(settings.key_for(action_id))


static func action(id: String, settings: GameSettings, world: World = null) -> Dictionary:
	match id:
		"autofight", "Fight":
			return make(
				"Cautious Auto-Fight",
				"Takes 1 combat step: strikes an adjacent hostile, fires your equipped ranged weapon with a clear shot, or steps safely toward the nearest visible foe.",
				_k(settings, "autofight"),
				"1 turn · Refuses below 35% HP or under dangerous statuses; never steps onto hazards or traps.",
				Palette.ALERT
			)
		"explore", "Auto":
			return make(
				"Safe Auto-Explore",
				"Walks unexplored rooms and picks up carriable items automatically until a hostile, hazard, revealed trap, interactive feature, or floor threshold appears.",
				_k(settings, "explore"),
				"Stops on any key press · Never crosses new Sphere Gates or makes choices for you.",
				Palette.GOLD
			)
		"pickup", "Get":
			var here_note := ""
			if world != null and world.current_floor() != null:
				var its := world.current_floor().items_at(world.player.pos)
				if not its.is_empty():
					here_note = " Underfoot: %s." % world.item_name(its[0])
			return make(
				"Pick Up Item",
				"Collects items from the tile beneath you into your 16-slot Pack." + here_note,
				_k(settings, "pickup") + " / ,",
				"1 turn",
				Palette.FALSE_SUN
			)
		"inventory", "Bag":
			return make(
				"Pack & Equipment",
				"Open your 16-slot Pack to equip gear, read scrolls, quaff phials, throw flasks, or Work/Transmute Relics.",
				_k(settings, "inventory"),
				"0 turns to browse · Letter keys a–p select rows quickly.",
				Palette.GOLD
			)
		"quickuse":
			return make(
				"Quick-Use Consumable",
				"Opens your Pack pre-filtered to consumables (salves, tinctures, scrolls, flasks) for fast survival use.",
				_k(settings, "quickuse"),
				"0 turns to open · Use/Read/Throw spends 1 turn.",
				Palette.GOOD
			)
		"drop":
			return make(
				"Drop Item",
				"Opens your Pack in drop mode to leave surplus gear behind. Precious Relics and rare/artifact gear always ask before dropping.",
				_k(settings, "drop"),
				"1 turn when dropped",
				Palette.TEXT_DIM
			)
		"build", "Build":
			var pts := ""
			if world != null and (world.player.stat_points > 0 or world.player.talent_points > 0):
				pts = " Unspent: %d stat, %d talent." % [world.player.stat_points, world.player.talent_points]
			return make(
				"Character Build",
				"Spend Attribute points (Might, Agility, Will) and Talent points across your calling's 3 trees, and inspect active statuses and resists." + pts,
				_k(settings, "build"),
				"0 turns",
				Palette.FALSE_SUN
			)
		"abilities", "Act":
			return make(
				"Active Abilities",
				"View and trigger your learned active talents. The first six active talents can also be fired directly with keys 1–6.",
				_k(settings, "abilities") + " / 1–6",
				"0 turns to inspect · Casting spends resource & 1 turn.",
				Palette.LUX
			)
		"fire", "Fire":
			return make(
				"Fire Ranged Weapon",
				"Aim your equipped ranged weapon along an unobstructed line of fire. Press Fire again or Enter to loose at the highlighted target.",
				_k(settings, "fire"),
				"1 turn · Tab cycles targets; arrows/Vi-keys move reticle.",
				Palette.FALSE_SUN
			)
		"masks", "Mask":
			return make(
				"Mask Stances",
				"Switch between Bare Face, Nyx, Eris, Lilith, or Lux Venefica. Active Masks grant metaphysical power while building Mask Risk toward 12; Bare Face cools risk.",
				_k(settings, "masks"),
				"1 turn to switch · High risk risks Dissolution, Isolation, or Exposure.",
				Palette.LUX
			)
		"Stairs":
			return make(
				"Use Stairs / Passage",
				"Descend or ascend stairs, cross branch passages, or step through the Unwritten Door when standing on a threshold.",
				"> / < / Enter",
				"1 turn · First descent into a new Sphere opens the Sphere Gate choice.",
				Palette.GOLD
			)
		"rest", "Rest":
			return make(
				"Rest Until Recovered",
				"Waits safely until your Health is full (1 HP every 10 turns, 20 for Revenants) or stops immediately if a hostile, dangerous status, or unexpected wound appears.",
				_k(settings, "rest") + " / Shift+5",
				"Halted while wearing Eris or afflicted by Isolation.",
				Palette.GOOD
			)
		"search", "Srch":
			return make(
				"Search & Disarm",
				"Carefully scans a 3-tile radius for concealed traps and secret doors, and disarms any adjacent revealed trap (+5 XP).",
				_k(settings, "search"),
				"1 turn",
				Palette.SILVER
			)
		"interact", "Use":
			return make(
				"Use Nearby Feature",
				"Interact with an Altar, Shrine, Geometric Ritual Circle, Lectern of Rites, Vault Gate, Trial Bell, Debt-Broker, NPC, or secret door beside or beneath you.",
				_k(settings, "interact"),
				"0 turns to inspect options · Choices may spend 1 turn.",
				Palette.FALSE_SUN
			)
		"look", "Look":
			return make(
				"Examine / Look Cursor",
				"Inspect any explored tile, foe, trap, hazard, or item on the floor. Inside Look: Tab cycles notable targets, Enter walks there safely.",
				_k(settings, "look"),
				"0 turns · Right-click or long-press any tile to inspect directly.",
				Palette.SILVER
			)
		"dungeon_map", "Map":
			return make(
				"Dungeon Floor Map",
				"Open a full-floor view of explored rooms, stairs, branch passages, hazards, loot, unused shrines, visible threats, and 1-click points of interest.",
				_k(settings, "dungeon_map"),
				"0 turns to inspect · Click any explored floor tile or POI to travel safely.",
				Palette.GOLD
			)
		"atlas", "Atlas":
			return make(
				"Atlas of Terra Tenebrae",
				"View the Seven Planetary Spheres, discovered branches, sanctuaries, and fast-travel between visited floors.",
				_k(settings, "atlas"),
				"0 turns to browse · Safe travel skips only over visited, clear ground.",
				Palette.GOLD
			)
		"threads", "Threads":
			return make(
				"Threads Beneath the Record",
				"Track active narrative threads, clues, leads, and regional destinations without spoiling undiscovered places.",
				_k(settings, "threads"),
				"0 turns",
				Palette.LORE
			)
		"people", "People":
			return make(
				"People & Institutions",
				"Review the 18 recurring characters and 8 two-minded institutions of Terra Tenebrae and your standing with each pole.",
				_k(settings, "people"),
				"0 turns · Standing ranges from -2 to +3.",
				Palette.GOOD
			)
		"codex", "Codex":
			return make(
				"The Unwritten Codex",
				"Cross-run persistent ledger of discovered foes, places, items, and past runs. Grants zero gameplay power and never spoils unseen entries.",
				_k(settings, "codex"),
				"0 turns · Stored separately from permadeath run saves.",
				Palette.SILVER
			)
		"help", "Help":
			return make(
				"Controls, Legend & Guide",
				"Opens a complete reference of keyboard controls, DCSS shortcuts, inventory badge symbols ([▲][▼][?][+][×]), and combat formulas.",
				_k(settings, "help"),
				"0 turns",
				Palette.GOLD
			)
		"Menu":
			return make(
				"Pause & Run Menu",
				"Pause the descent to open Atlas, People, Threads, Codex, Settings, Reset View, or save and return to Title.",
				"Esc",
				"0 turns · Saves atomically.",
				Palette.GOLD
			)
		"Tiles", "Glyph":
			var is_tiles := settings == null or settings.render_mode == "tiles"
			return make(
				"Switch Tiles / Glyph Mode",
				"Live-toggle between 32×32 occult pixel-art tiles and classic CP437-style ASCII glyphs with zero turn cost.",
				"",
				"Currently: %s" % ("Tiles (32×32)" if is_tiles else "Classic Glyph"),
				Palette.SILVER
			)
		"Z-":
			return make("Zoom Out", "Step camera zoom down for wider tactical awareness of corridors and flanks.", "Mouse Wheel ↓", "0 turns", Palette.TEXT_DIM)
		"Z+":
			return make("Zoom In", "Step camera zoom up for closer tile and silhouette detail.", "Mouse Wheel ↑", "0 turns", Palette.TEXT_DIM)
		"Fit":
			return make("Reset Layout & View", "Re-centers the camera on your character and restores default zoom for this viewport.", "", "0 turns", Palette.GOLD)
		"Stats":
			return make("Expand Character Sheet", "Toggle the detailed character ledger (attributes, weapon stats, Mask/Contract status, and active talents).", "", "0 turns", Palette.GOLD)
		"Wait":
			return make("Wait / Advance Turn", "Hold position and advance 1 turn so enemies step closer, shackles or debuffs tick down, and cooldowns or regeneration advance.", "Space / . / 5", "1 turn", Palette.TEXT_DIM)
		"Minimap":
			return make("Tactical Minimap", "Shows explored rooms (slate), stairs (gold), branches (sage), visible foes (crimson), and unused sites. Click any explored floor tile to travel there.", "", "Toggleable in Settings -> Display", Palette.GOLD)
		"logfilter":
			return make("Filter Message Log", "Cycle log messages between All, Combat, Dangers, and Story entries.", _k(settings, "logfilter"), "0 turns", Palette.GOLD)
	return make(id, "", "", "")


static func vital(kind: String, world: World) -> Dictionary:
	if world == null:
		return {}
	var p := world.player
	match kind:
		"hp":
			var mx := p.stat("max_hp")
			var mult := float(world.db.get_def("species", p.species_id).get("heal_mult", 1.0))
			var regen_rate := maxi(1, int(roundf(World.REGEN_TURNS / maxf(mult, 0.1))))
			var fl := world.current_floor()
			var on_sanctuary := fl != null and fl.get_tile(p.pos) == Tiles.SANCTUARY_FLOOR
			if on_sanctuary:
				regen_rate = maxi(1, regen_rate / 2)
			var blocked := p.mask == "eris" or p.has_status("isolation")
			var sanct_tag := " (Sanctuary)" if on_sanctuary else ""
			var regen_note := "Regeneration paused (Eris / Isolation)." if blocked else "Passive regen: +1 HP every %d turns while safe%s." % [regen_rate, sanct_tag]
			return make(
				"Health (%d / %d)" % [p.hp, mx],
				"Your life pool. Each point of Might adds +2 Max HP. Auto-explore and Auto-fight refuse to continue below %d%% HP (%d HP)." % [Assist.LOW_HP_PCT, maxi(1, int(floor(mx * float(Assist.LOW_HP_PCT) / 100.0)))],
				"",
				regen_note,
				Palette.GOOD if p.hp * 2 > mx else Palette.ALERT
			)
		"resource":
			var lbl := p.resource_label()
			var rkind := p.resource_kind()
			var gain_rule := "Fills as you act."
			if rkind == "stamina":
				gain_rule = "Gains +1 when taking a hit and +1 every 3 turns."
			elif rkind == "resonance":
				gain_rule = "Gains +2 on kill and +1 every 3 turns."
			elif rkind == "poise":
				gain_rule = "Gains +1 on crit or sneak strike and +1 every 2 turns."
			return make(
				"%s (%d / %d)" % [lbl, p.resource, p.max_resource()],
				"Powers your active calling talents. " + gain_rule,
				"",
				"Halted while afflicted by Demanded (chain_trivial).",
				Palette.LUX
			)
		"xp":
			var nxt := World.xp_for_level(p.level + 1)
			var guard_note := "Apotheosis Guard active (apotheosis >= %d): XP gain is frozen." % World.APOTHEOSIS_THRESHOLD if world.apotheosis >= World.APOTHEOSIS_THRESHOLD else "Every level grants class + species HP and +1 Attribute point; odd levels add +1 Accuracy; 2 of every 3 levels (2, 3, 5, 6, …) grant +1 Talent point."
			return make(
				"Experience & Level %d" % p.level,
				"Progress toward level %d (%d / %d XP)." % [p.level + 1, p.xp, nxt],
				"",
				guard_note,
				Palette.GOLD
			)
		"subjugation":
			var lim := world.chain_limit()
			return make(
				"Eight Chains Subjugation (%d / %d)" % [world.subjugation, lim],
				"Dominion chain attacks advance this clock toward %d. Reaching the limit inflicts Entangled (slower speed, lower evasion & accuracy) before stepping back to half." % lim,
				"",
				"Nyx and False Light cushion chain gain; Eris prevents passive decay; Broken Halo & Severed Crown counter chains.",
				Palette.ALERT if world.subjugation >= lim - 1 else Palette.LUX
			)
		"sphere":
			var fd := world.current_floor_def()
			var sp := int(fd.get("sphere", world.depth))
			var rkind := String(fd.get("region_kind", "spine"))
			return make(
				"Sphere %d — %s" % [sp, String(fd.get("name", ""))],
				String(fd.get("description", "A deeper layer of Terra Tenebrae.")),
				"",
				"Region: %s · Depth %d of 7" % [rkind.capitalize(), world.depth],
				Palette.GOLD
			)
	return {}


static func stat(kind: String, world: World) -> Dictionary:
	if world == null:
		return {}
	var p := world.player
	match kind:
		"atk":
			var acc := p.stat("accuracy")
			return make(
				"Accuracy (%+d)" % acc,
				"Base melee hit chance is %d%% + %d%% × (Your Accuracy − Target Effective Evasion), clamped between %d%% and %d%%. Evasion above 8 has soft diminishing returns (8 + (EVA − 8) / 2)." % [Combat.BASE_HIT, Combat.HIT_PER_POINT, Combat.MIN_HIT, Combat.MAX_HIT],
				"",
				"Increased by Agility, weapon affixes, and odd character levels.",
				Palette.FALSE_SUN
			)
		"def":
			var df := p.stat("defense")
			return make(
				"Defense (%d)" % df,
				"Flat damage subtracted from physical attacks (minimum 1 damage). Fire, Cold, Radiant, and Void bypass Defense and scale by your elemental Resists instead.",
				"",
				"Provided by equipped armor, Blessed gear, and defensive talents.",
				Palette.SILVER
			)
		"eva":
			var ev := p.stat("evasion")
			var eff_ev := ev if ev <= 8 else 8 + (ev - 8) / 2
			return make(
				"Evasion (%+d, eff. %+d)" % [ev, eff_ev],
				"Reduces enemy hit chance by %d%% per point of Effective Evasion above their Accuracy (soft cap above 8: eff_eva = 8 + (EVA − 8) / 2). Heavy penalties apply when Pinned or Entangled." % Combat.HIT_PER_POINT,
				"",
				"Driven by Agility, light armor, and Mask stances (Nyx).",
				Palette.GOOD
			)
		"attrs":
			var m := p.stat("might")
			var a := p.stat("agility")
			var w := p.stat("will")
			return make(
				"Attributes (MGT %d · AGI %d · WIL %d)" % [m, a, w],
				"Might adds melee damage & +2 Max HP per positive point. Agility boosts Accuracy, Evasion & +2% Crit. Will governs occult status potency, Mask resilience & non-physical ranged aim.",
				"",
				"Gain +1 Attribute point every level (Adaptable starts with +1 extra Attribute point and gains bonus Talent points at Lv 4 & 7).",
				Palette.GOLD
			)
		"weapon":
			var wep := p.equipped("weapon")
			if wep == null:
				return make("Bare Hands (1d2)", "Unarmed strikes deal 1d2 physical damage.", "", "Equip a weapon in your Pack [I].", Palette.TEXT_DIM)
			var wd := wep.def(world.db)
			return make(
				world.item_name(wep).capitalize(),
				String(wd.get("description", "Equipped melee weapon.")),
				"",
				"Damage %s (%s) · Crit %d%% · Acc %+d" % [p.damage_dice(), wep.effective_damage_type(world.db), p.stat("crit"), int(wd.get("accuracy", 0)) + wep.total_mod(world.db, "accuracy")],
				Color(wep.effective_color(world.db)).lerp(Palette.TEXT, 0.3)
			)
		"ranged":
			var rw := p.equipped("ranged")
			if rw == null:
				return make("No Ranged Weapon", "Equip a bow, arbalest, focus, or rod to strike foes from afar with Fire [F] or Auto-Fight [Tab].", "", "", Palette.TEXT_DIM)
			var rwd := rw.def(world.db)
			var max_r := int(rwd.get("range", 5)) + (1 if p.has_trait("steady_aim") else 0)
			return make(
				world.item_name(rw).capitalize(),
				String(rwd.get("description", "Equipped ranged implement.")),
				"",
				"Ranged %s (%s) · Range %d · Acc %+d" % [String(rwd.get("damage", "1d4")), rw.effective_damage_type(world.db), max_r, int(rwd.get("accuracy", 0)) + rw.total_mod(world.db, "accuracy")],
				Color(rw.effective_color(world.db)).lerp(Palette.TEXT, 0.3)
			)
		"unspent":
			return make(
				"Unspent Advancement",
				"You have %d Attribute point(s) and %d Talent point(s) ready to spend." % [p.stat_points, p.talent_points],
				"",
				"Click here or press Build to strengthen your character.",
				Palette.FALSE_SUN
			)
		"resists":
			var parts: PackedStringArray = []
			for dt in ContentSchema.DAMAGE_TYPES:
				parts.append("%s %+d%%" % [dt.capitalize(), p.resist(dt)])
			return make(
				"Damage Resistances",
				" · ".join(parts),
				"",
				"Combos: Fire+Chilled=Shock, Cold+Burning=Steam, Radiant+Hexed=Seal Break, Void+Exposure=Eclipse, Fire+Miasma=Ignite, Cold+Ember=Quench, Phys+Ice=Shatter, Radiant+Water=Glare.",
				Palette.SILVER
			)
		"way":
			if p.has_status("return_oriented"):
				return make("Way of Return", "Sustained alignment with Return grants +2 Subjugation limit, +1 Defense, +4 Max HP, and +15% Radiant resist.", "", "Influenced by Gates, Altars, Contracts, and Relics.", Palette.GOOD)
			if p.has_status("serpents_seam"):
				return make("The Serpent's Way", "Sustained alignment with the Serpent grants +8% Crit, +1 Evasion, and +15% Void resist.", "", "Influenced by Gates, Shrines, Transmutation, and Contracts.", Palette.LUX)
			return make("Uncommitted Way", "Your actions have not yet tilted decisively toward the Way of Return or The Serpent's Way.", "", "A lead of 2+ points unlocks a Way orientation.", Palette.TEXT_DIM)
		"apotheosis":
			return make(
				"Apotheosis (%d / %d Guard)" % [world.apotheosis, World.APOTHEOSIS_THRESHOLD],
				"Accumulated sovereign authority from storming gates, transmuting Relics, and seizing shrines. At 8+, XP gain stops and the 'By Decree' ending becomes available.",
				"",
				"Between 4 and 7, Sovereign Mark grants +2 damage & +1 accuracy at the cost of +1 Subjugation per chain.",
				Palette.FALSE_SUN
			)
	return {}


static func tile(w: World, db: ContentDB, p: Vector2i, settings: GameSettings = null) -> Dictionary:
	if w == null or db == null:
		return {}
	var m := w.current_floor()
	if m == null or not m.in_bounds(p):
		return {}
	if not m.is_explored(p):
		var exp_k := _k(settings, "explore") if settings != null else "O"
		return make("Unexplored Abyss", "Darkness beyond what you have mapped. Move or Auto-Explore [%s] to reveal it." % exp_k, exp_k if settings != null else "", "", Palette.TEXT_DIM)
	var vis := m.is_visible(p)
	if vis:
		var a := m.actor_at(p)
		if a != null:
			if a.is_player:
				var feat_here := m.revealed_feature_at(p)
				var pmeta := "Click self tile to pick up, use feature, wait a turn, or take stairs."
				var pkey := ""
				if not feat_here.is_empty() and Ecology.is_interactive(feat_here) and not bool(feat_here.get("used", false)):
					var uk := _k(settings, "interact") if settings != null else "Use"
					pmeta = "Standing on %s — press Use (%s) or click self." % [Ecology.label(feat_here), uk]
					pkey = uk
				return make(
					"%s (You)" % a.name,
					"%s %s, Lv %d · %d/%d HP." % [db.get_def("species", a.species_id)["name"], db.get_def("classes", a.class_id)["name"], a.level, a.hp, a.stat("max_hp")],
					pkey,
					pmeta,
					Palette.IVORY
				)
			var md := db.get_def("monsters", a.template_id) if db.has("monsters", a.template_id) else {}
			var rank_tag := " [Boss]" if a.tags.has("boss") else (" [Elite]" if a.is_elite else "")
			if a.flags.has("phase2"):
				rank_tag += " [Phase II]"
			var r_notes: PackedStringArray = []
			for dt in ContentSchema.DAMAGE_TYPES:
				var rv := a.resist(dt)
				if rv != 0:
					r_notes.append("%s %+d%%" % [dt.capitalize(), rv])
			var r_str := (" · Resists: " + ", ".join(r_notes)) if not r_notes.is_empty() else ""
			var ward_str := (" · Ward: Adapted vs %s" % String(a.flags["adapted_type"]).capitalize()) if a.flags.has("adapted_type") else ""
			var tele_str := " · WINDING UP SLAM (evade marked zone!)" if a.flags.has("telegraph_x") else ""
			var aware_str := "" if a.awake else " · Unaware (Sneak Attack eligible)"
			return make(
				"%s%s (%d/%d HP)" % [a.name.capitalize(), rank_tag, a.hp, a.stat("max_hp")],
				String(md.get("description", "")) + " " + Assist.inspect_actor(w, a),
				"",
				"Melee %+d%% hit / %+d%% hits you%s%s%s%s" % [Combat.hit_chance(w.player, a), Combat.hit_chance(a, w.player), r_str, ward_str, tele_str, aware_str],
				Palette.LUX if a.tags.has("boss") else Palette.ALERT
			)
	var feat := m.revealed_feature_at(p)
	if not feat.is_empty():
		var fkind := String(feat.get("kind", ""))
		if fkind == "npc" and vis:
			var nid := String(feat.get("sub", ""))
			if db.has("npcs", nid):
				var ndef := db.get_def("npcs", nid)
				var fdef := db.get_def("factions", String(ndef["faction"]))
				var st := w.npc_standing_of(nid)
				var st_txt := ""
				if st >= 2:
					st_txt = " · Trusted: their help is improved"
				elif st <= -2:
					st_txt = " · Shut out: they refuse you"
				return make(
					String(ndef["name"]),
					"%s · Standing %+d%s · Service: %s." % [String(fdef["name"]), st, st_txt, String(ndef["service"]).replace("_", " ")],
					_k(settings, "interact") if settings != null else "",
					"Walk beside, tap, or press Use (%s) to speak and trade." % _k(settings, "interact") if settings != null else "Walk beside or tap to speak and trade.",
					Palette.GOOD
				)
		if fkind == "mythic_shrine":
			var eid := String(feat.get("sub", ""))
			if db.has("entities", eid):
				var ed := db.get_def("entities", eid)
				var fav := Cosmology.favor_of(w.cosmology_state, eid)
				var dis := Cosmology.disfavor_of(w.cosmology_state, eid)
				var uk := _k(settings, "interact") if settings != null else "Use"
				return make(
					Ecology.label(feat),
					"%s (%s) — Domain: %s. %s" % [String(ed["name"]), String(ed["tradition"]), String(ed["domain"]), String(ed.get("source_note", ""))],
					uk,
					"Favor %d / Disfavor %d · Press Use (%s) to study, offer, or invoke miracle." % [fav, dis, uk],
					Palette.GOLD
				)
		if fkind == "super_mob_trace":
			var smid := String(feat.get("sub", ""))
			if db.has("super_mobs", smid):
				var sd := db.get_def("super_mobs", smid)
				var uk := _k(settings, "interact") if settings != null else "Use"
				return make(
					Ecology.label(feat),
					"%s — %s" % [String(sd["title"]), String(sd["omen_text"])],
					uk,
					"Press Use (%s) to investigate, negotiate, bargain, retreat, or challenge." % uk,
					Palette.LUX
				)
		var used := bool(feat.get("used", false))
		var feat_key := ""
		var fmeta := "Used"
		if not used:
			if fkind == "trap":
				feat_key = _k(settings, "search") if settings != null else ""
				fmeta = "Armed trap — stand beside it and press Search (%s) to disarm (+5 XP)." % feat_key if feat_key != "" else "Armed trap — stand beside it and Search to disarm (+5 XP)."
			else:
				feat_key = _k(settings, "interact") if settings != null else ""
				fmeta = "Walk beside or stand here and press Use (%s) or tap." % feat_key if feat_key != "" else "Walk beside or stand here and press Use."
		return make(
			Ecology.label(feat),
			Ecology.description(feat),
			feat_key,
			fmeta,
			Color(Ecology.color(feat))
		)
	var items := m.items_at(p)
	if not items.is_empty():
		var it: Item = items[0]
		var extra := " (+%d more)" % (items.size() - 1) if items.size() > 1 else ""
		var body := String(it.def(db).get("description", "")) if w.is_item_identified(it) else "Unidentified item. Pick it up and equip, use, or read a scroll of witness."
		var get_key := _k(settings, "pickup") if settings != null else ""
		var get_meta := "Stand here and press Get (%s) to pick up." % get_key if get_key != "" else "Stand here and press Get to pick up."
		return make(w.item_name(it).capitalize() + extra, body, get_key, get_meta, Palette.FALSE_SUN)
	var pt := m.portal_at(p)
	if not pt.is_empty():
		return make(
			"Passage: %s" % String(pt.get("label", pt.get("target", ""))),
			"A cross-threshold passage linking this region to another part of Terra Tenebrae.",
			"> / < / Enter",
			"Stand on the passage and press Stairs/Enter to cross.",
			Palette.GOOD
		)
	var tid := m.get_tile(p)
	var tname := String(Tiles.NAMES.get(tid, "stone")).capitalize()
	var tbody := "Revealed terrain." if vis else "Remembered terrain (out of current sight)."
	var tmeta := ""
	var tcol := Palette.TEXT_DIM
	match tid:
		Tiles.WALL:
			tbody = "Solid subterranean masonry blocking movement and sight."
		Tiles.STAIRS_DOWN:
			tbody = "Stairwell descending deeper toward the next Planetary Sphere."
			tmeta = "Stand here and press Stairs (> / Enter) to descend."
			tcol = Palette.GOLD
		Tiles.STAIRS_UP:
			tbody = "Stairwell ascending back toward the higher Spheres."
			tmeta = "Stand here and press Stairs (< / Enter) to ascend."
			tcol = Palette.GOLD
		Tiles.BRANCH_IN, Tiles.BRANCH_OUT:
			tbody = "Regional passage connecting the main Sphere spine to a branch vault or sanctuary."
			tmeta = "Stand here and press Stairs (Enter) to traverse."
			tcol = Palette.GOOD
		Tiles.DOOR_SEALED:
			tbody = "The Unwritten Door — sealed by the Preliator Sentinel on Depth 7."
			tcol = Palette.ALERT
		Tiles.DOOR_OPEN:
			tbody = "The Unwritten Door stands open. Stepping through ends your descent in victory."
			tcol = Palette.FALSE_SUN
		Tiles.ASH_EMBER:
			tbody = "Burning floor grate: deals fire damage and inflicts Burning on entry (Thermal Shock vs Chilled; Cold quenches it into steam fog)."
			tmeta = "Avoided automatically by Auto-Explore and Auto-Fight."
			tcol = Palette.ALERT
		Tiles.RIME_ICE:
			tbody = "Crystalline ossuary frost: deals cold damage and inflicts Chilled on entry (Steam vs Burning; heavy Physical hits shatter it into water)."
			tmeta = "Avoided automatically by Auto-Explore and Auto-Fight."
			tcol = Palette.SILVER
		Tiles.MIASMA:
			tbody = "Corrupting abyssal fog: deals void damage and inflicts Hexed on entry (Fire ignites it into molten ash for bonus damage)."
			tmeta = "Avoided automatically by Auto-Explore and Auto-Fight."
			tcol = Palette.LUX
		Tiles.SOLAR_GLARE:
			tbody = "Harsh counterfeit light: deals radiant damage and inflicts Exposure on entry (Void triggers Eclipse for bonus damage)."
			tmeta = "Avoided automatically by Auto-Explore and Auto-Fight."
			tcol = Palette.FALSE_SUN
		Tiles.SANCTUARY_FLOOR:
			tbody = "Consecrated flagstones where quiet sanctuaries hold back the deeper roar."
			tcol = Palette.GOOD
		Tiles.WATER_SHALLOW:
			tbody = "Shallow cistern water — walkable, cold underfoot. Radiant strikes reflect off it to inflict Exposure."
			tcol = Palette.SILVER
		Tiles.IRON_GRATE:
			tbody = "Heavy iron grating spanning the pit below."
	return make(tname, tbody, "", tmeta, tcol)


static func setting(id: String) -> Dictionary:
	match id:
		"text_size": return make("Text Size", "Scales all UI fonts, buttons, and panels from 85% up to 175% for desktop or phone readability.")
		"tile_size": return make("Map Tile Size", "Sets the base pixel size of each dungeon tile (16 px to 64 px) before camera zoom.")
		"render_mode": return make("Renderer Mode", "Switch between 32×32 hand-shaded pixel tiles and classic CP437-inspired ASCII/glyph symbols.")
		"camera_zoom": return make("Camera Zoom", "Magnifies or widens the map viewport (75% to 200%). Also adjustable with mouse wheel or Z-/Z+.")
		"integer_scale": return make("Integer Tile Scaling", "Snaps zoomed tile sizes to clean multiples for razor-sharp pixel edges.")
		"decorative_lighting": return make("Decorative Lighting", "Draws soft tallow lantern pools around you, hearths, altars, and solar glare without hiding tiles.")
		"minimap_enabled": return make("Tactical Minimap", "Displays a live overview map of explored rooms, stairs, branches, and visible enemies.")
		"dock_minimap_sidebar": return make("Sidebar Minimap (Desktop)", "Pins the minimap cleanly inside the desktop sidebar so the dungeon viewport stays unobstructed.")
		"tooltip_delay": return make("Tooltip Delay", "How long (in milliseconds) the pointer rests on an element before its explanation card opens.")
		"color_mode": return make("Color Palette", "Colorblind-safe palettes (Deutan/Protan & Tritan) remap hostile, friendly, and hazard hues while keeping all shape markers.")
		"high_contrast": return make("High Contrast", "Brightens borders, boosts remembered-fog contrast, and sharpens panel edges.")
		"narrative_banners": return make("Narrative Framing Banners", "Shows atmospheric Sphere and Boss sighting banners when descending or encountering a Guardian.")
		"anim_speed": return make("Animation Speed", "Adjusts how fast melee lunges, slashes, and projectiles play (0.5× to 2.0×).")
		"instant_actions": return make("Instant Actions", "Skips cosmetic combat/movement animations so turns resolve immediately.")
		"reduced_motion": return make("Reduced Motion", "Disables screen shake, particle bursts, animated title astrolabe rotation, and banner fades.")
		"screen_shake": return make("Screen Shake", "Subtle camera jolt on heavy hits and critical strikes.")
		"particles": return make("Impact Particles", "Short spark and ember flecks on hits, spells, and rituals.")
		"floating_text": return make("Floating Combat Numbers", "Shows crisp damage and status popups over struck targets.")
		"flash_intensity": return make("Flash Intensity", "Scales hit-flash brightness (0% disables flashes completely).")
		"audio_enabled": return make("Master Audio Switch", "Enable or mute all sound effects, ambience, and liturgical music (100% playable muted).")
		"footstep_sounds": return make("Footstep Sounds", "Off by default. When enabled, plays soft footsteps during manual steps (always silent during rest/auto-explore).")
		"vol_master": return make("Master Volume", "Overall output gain across all 6 audio buses.")
		"vol_music": return make("Music Volume", "Controls the 16-track liturgical soundtrack.")
		"vol_ambience": return make("Ambience Volume", "Controls subterranean Sphere ambience loops.")
		"vol_combat": return make("Combat SFX Volume", "Melee strikes, ranged shots, spells, and status cues.")
		"vol_interface": return make("Interface SFX Volume", "Menu confirmations and UI feedback.")
		"vol_narrative": return make("Narrative SFX Volume", "Relics, contracts, discoveries, and Sphere transitions.")
		"key_preset": return make("Control Preset", "WASD, Arrows, Numpad, and Vi-keys (hjklyubn) all move out of the box with zero actions bound to W/A/S/D. Switch to WASD 8-Way to add Q/E/Z/C diagonal movement.")
		"travel_speed": return make("Auto-Travel Speed", "Steps per second during Auto-Explore, Shift+Run, and tap-to-travel.")
		"control_scale": return make("Control Size", "Scales on-screen D-pad, action buttons, quick bar, and steppers independently of text size. Defaults larger on mobile.")
		"touch_controls": return make("On-Screen Touch Dock", "Shows the 3×3 directional pad and touch action grid on screen.")
		"left_handed": return make("Left-Handed Layout", "Swaps the sidebar / D-pad side for comfortable left-handed play.")
		"instant_auto": return make("Instant Auto-Explore & Travel", "Resolves Auto-Explore and floor travel immediately in one frame instead of stepping visibly.")
		"hints_on": return make("Onboarding Hints", "Posts concise, one-time tactical hints into the log when new mechanics appear.")
		"reset_hints": return make("Show Hints Again", "Clears the seen-hints record so onboarding tips appear again on this or future runs.")
		"warn_descent": return make("Sphere Gate Advisories", "Warns on Sphere Gates if you are under-leveled for Depth 2, wounded, or carrying no healing.")
		"confirm_destructive": return make("Confirm Irreversible Choices", "Asks before Transmuting Relics, forsaking a Contract, abandoning a Thread, or dropping rare/relic gear.")
		"load_mods": return make("Load user://mods/ Packs", "Opt-in loading of declarative JSON content packs from user://mods/ on startup. Invalid packs are safely quarantined.")
		"echoes_enabled": return make("Fallen Exile Echoes", "Opt-in chance to encounter depth-capped echoes of your past local Morgue deaths on matching Spheres.")
		"log_filter": return make("Default Message Log Filter", "Chooses whether the log shows All messages, Combat only, Dangers only, or Story entries.")
	return {}


static func choice(kind: String, id: String, db: ContentDB) -> Dictionary:
	if db == null or not db.has(kind, id):
		return {}
	var d := db.get_def(kind, id)
	var name := String(d.get("name", id))
	var desc := String(d.get("description", ""))
	if kind == "species":
		var stats_parts: PackedStringArray = []
		for k in ["might", "agility", "will", "max_hp"]:
			var v := int(d.get(k, 0))
			if v != 0:
				stats_parts.append("%s %+d" % [k.replace("max_hp", "HP").capitalize(), v])
		var traits_arr: Array = d.get("traits", [])
		var t_lines: PackedStringArray = []
		for tr in traits_arr:
			t_lines.append("%s: %s" % [String(tr).replace("_", " ").capitalize(), Traits.describe(String(tr))])
		return make(name, desc, "Origin", " · ".join(stats_parts) + ("\n" + "\n".join(t_lines) if not t_lines.is_empty() else ""), Palette.GOLD)
	if kind == "classes":
		var res_lbl := String(d.get("resource", "")).capitalize()
		var hp_lv := int(d.get("hp_per_level", 0))
		var meta := "%s · +%d HP/level · +%d base HP" % [res_lbl, hp_lv, int(d.get("max_hp", 0))]
		return make(name, desc, "Calling", meta, Palette.LUX)
	if kind == "difficulty":
		return make(name + " Profile", desc, "Descent", "Adjusts foe density, elite rate, and item cadence without artificial stat multipliers.", Palette.FALSE_SUN)
	return make(name, desc)


static func item(w: World, db: ContentDB, it: Item, cmp: Dictionary = {}) -> Dictionary:
	if w == null or db == null or it == null:
		return {}
	var name := w.item_name(it).capitalize()
	if not w.is_item_identified(it):
		var ubody := "Unidentified item [?]. Equip, use, or read a scroll of witness to reveal its properties and Blessed/Cursed status."
		if Assist.slot_of(w, it) != "":
			var c := cmp if not cmp.is_empty() else Assist.compare_item(w, it)
			var clines: PackedStringArray = c.get("lines", PackedStringArray())
			if clines.size() > 1:
				ubody += "\n" + String(clines[1])
		return make(name, ubody, "?", "Affixes and curse state stay hidden until identified.", Palette.TEXT_DIM)
	var d := it.def(db)
	var lines: PackedStringArray = [String(d.get("description", ""))]
	var slot := String(cmp.get("slot", ""))
	if slot != "" and not bool(cmp.get("unknown", false)):
		var worn := String(cmp.get("equipped", ""))
		lines.append("vs %s: %s" % [worn if worn != "" else "empty", ", ".join(cmp.get("lines", []))])
	var meta_parts: PackedStringArray = []
	if it.rarity != "common":
		meta_parts.append(it.rarity.capitalize())
	if it.buc == "blessed":
		meta_parts.append("[+] Blessed (+1 combat/armor, +10% Void/Radiant)")
	elif it.buc == "cursed":
		meta_parts.append("[×] Cursed (-1 combat/armor, locked in slot)")
	var sid := String(d.get("set_id", ""))
	if sid != "":
		meta_parts.append("Set: " + ItemSets.set_name(sid))
	if not it.bio.is_empty():
		lines.append("Provenance: " + it.bio[it.bio.size() - 1])
	return make(name, "\n".join(lines), "", " · ".join(meta_parts), Color(it.effective_color(db)).lerp(Palette.TEXT, 0.3))


static func badge_legend() -> String:
	return "[▲] Clear upgrade   [▼] Clear downgrade   [low] Inferior duplicate   [?] Unidentified\n[+] Blessed (+1 mods, +10% Void/Radiant)   [×] Cursed (locked until uncursed)"
