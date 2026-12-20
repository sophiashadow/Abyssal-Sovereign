extends SceneTree
## Balance soak & telemetry simulator.
##   godot --headless --path . --script res://tools/soak.gd -- [options]
## Options:
##   --seeds=N             seeds per (origin, calling) pair (default 20)
##   --salt=NAME           seed namespace (default "balance"; confirm on held-out salt)
##   --class=ID            filter to one calling (alias: --classes=a,b)
##   --origin=ID           filter to one origin  (alias: --origins=a,b)
##   --tactical            enable AutoPlayer.tactical (kiting, stealth, scrolls, wards)
##   --policy=NAME         baseline|aggressive|defensive|explorer|preserver|specialist|narrative|random|all
##                         ("all" compares baseline, defensive, explorer, specialist, narrative on same seeds)
##   --max-actions=N       override action budget per run (default 4000; 12000 for explorer/narrative)
##   --json=PATH           optional path to write a JSON summary report
##
## Attaches Telemetry (local-only observer; never touches Rng or sim state) to capture
## damage-by-type, death classifications, level-at-depth pacing, boss HP%-on-kill,
## consumable/scroll/talent usage, dead talents, and Wilson 95% confidence intervals.

const ARCHETYPE_SET: Array[String] = ["baseline", "defensive", "explorer", "specialist", "narrative"]
const SLOW_POLICIES: Array[String] = ["explorer", "narrative"]
const Z95 := 1.959964


static func wilson_ci(wins: int, n: int) -> Vector2:
	if n <= 0:
		return Vector2.ZERO
	var p := float(wins) / float(n)
	var z2 := Z95 * Z95
	var denom := 1.0 + z2 / float(n)
	var center := (p + z2 / (2.0 * float(n))) / denom
	var half := (Z95 * sqrt((p * (1.0 - p) + z2 / (4.0 * float(n))) / float(n))) / denom
	return Vector2(maxf(0.0, center - half) * 100.0, minf(1.0, center + half) * 100.0)


static func _fmt_rate(wins: int, n: int) -> String:
	if n <= 0:
		return "0/0 (n/a)"
	var ci := wilson_ci(wins, n)
	return "%d/%d (%.0f%%, CI %.0f-%.0f%%)" % [wins, n, 100.0 * float(wins) / float(n), ci.x, ci.y]


static func _add_map(dst: Dictionary, src: Dictionary) -> void:
	for k in src:
		dst[k] = int(dst.get(k, 0)) + int(src[k])


static func _top_n(d: Dictionary, limit: int = 12) -> Array:
	var keys := d.keys()
	keys.sort_custom(func(a, b): return int(d[a]) > int(d[b]) if int(d[a]) != int(d[b]) else String(a) < String(b))
	var out: Array = []
	for i in mini(limit, keys.size()):
		out.append({"key": String(keys[i]), "val": int(d[keys[i]])})
	return out


static func _sorted_keys_by_val(d: Dictionary) -> Array:
	var keys := d.keys()
	keys.sort_custom(func(a, b): return int(d[a]) > int(d[b]) if int(d[a]) != int(d[b]) else String(a) < String(b))
	return keys


func _split_csv(raw: String) -> Array[String]:
	var out: Array[String] = []
	for part in raw.split(","):
		var s := part.strip_edges()
		if s != "":
			out.append(s)
	return out


func _init() -> void:
	var started_ms := Time.get_ticks_msec()
	var seeds := 20
	var salt := "balance"
	var tactical := false
	var policy_arg := "baseline"
	var max_actions_override := 0
	var json_out := ""
	var class_filter: Array[String] = []
	var origin_filter: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--salt="):
			salt = arg.substr(7)
		elif arg.begins_with("--seeds="):
			seeds = maxi(1, arg.substr(8).to_int())
		elif arg == "--tactical":
			tactical = true
		elif arg.begins_with("--policy="):
			policy_arg = arg.substr(9)
		elif arg.begins_with("--max-actions="):
			max_actions_override = maxi(100, arg.substr(14).to_int())
		elif arg.begins_with("--json="):
			json_out = arg.substr(7)
		elif arg.begins_with("--class="):
			class_filter = _split_csv(arg.substr(8))
		elif arg.begins_with("--classes="):
			class_filter = _split_csv(arg.substr(10))
		elif arg.begins_with("--origin="):
			origin_filter = _split_csv(arg.substr(9))
		elif arg.begins_with("--origins="):
			origin_filter = _split_csv(arg.substr(10))

	var db := ContentDB.load_default()
	if not db.is_valid():
		print("content invalid: ", db.errors)
		quit(2)
		return

	var species_list: Array = origin_filter if not origin_filter.is_empty() else db.ids("species")
	var class_list: Array = class_filter if not class_filter.is_empty() else db.ids("classes")
	var policies: Array[String] = []
	if policy_arg == "all":
		policies = ARCHETYPE_SET.duplicate()
	else:
		for p in _split_csv(policy_arg):
			policies.append(p)
	if policies.is_empty():
		policies.append("baseline")

	for sp in species_list:
		if not db.has("species", String(sp)):
			print("unknown origin: ", sp)
			quit(2)
			return
	for cl in class_list:
		if not db.has("classes", String(cl)):
			print("unknown calling: ", cl)
			quit(2)
			return
	for pol in policies:
		if not PolicyPlayer.POLICIES.has(pol):
			print("unknown policy: ", pol, " (expected one of ", PolicyPlayer.POLICIES, " or all)")
			quit(2)
			return

	var causes := {}
	var death_classes := {}
	var named_losses := {}
	var endings := {}
	var depths := {}
	var dmg_taken_type := {}
	var dmg_dealt_type := {}
	var talents_used := {}
	var consumables_used := {}
	var boss_hp_sum := {} ## boss_id -> sum of player hp_pct (0..100)
	var boss_hp_cnt := {} ## boss_id -> count
	var level_sum_by_depth := {}
	var level_cnt_by_depth := {}
	var turns_sum_by_depth := {}
	var turns_cnt_by_depth := {}
	var distinct_floors := {}
	var pair_wins := {}
	var pair_runs := {}
	var species_wins := {}
	var species_runs := {}
	var class_wins := {}
	var class_runs := {}
	var policy_wins := {}
	var policy_runs := {}
	var policy_turns := {}
	var policy_branches := {}
	var class_dmg_taken := {}
	var class_dmg_dealt := {}
	var class_talents_used := {}
	var class_consumables_used := {}
	var class_deaths := {}
	var class_turns := {}
	var class_boss_kills := {}

	var turns_sum := 0
	var runs := 0
	var wins := 0
	var timeouts := 0
	var branch_visits := 0
	var npcs_met_sum := 0
	var threads_seen_sum := 0
	var threads_settled_sum := 0
	var talents_learned_sum := 0
	var contracts_signed := 0
	var relics_worked := 0
	var relics_transmuted := 0
	var burst_sum := 0.0
	var death_cnt := 0

	for pol in policies:
		policy_wins[pol] = 0
		policy_runs[pol] = 0
		policy_turns[pol] = 0
		policy_branches[pol] = 0
	for sp in species_list:
		species_wins[sp] = 0
		species_runs[sp] = 0
	for cl in class_list:
		class_wins[cl] = 0
		class_runs[cl] = 0
		class_dmg_taken[cl] = 0
		class_dmg_dealt[cl] = 0
		class_talents_used[cl] = 0
		class_consumables_used[cl] = 0
		class_deaths[cl] = 0
		class_turns[cl] = 0
		class_boss_kills[cl] = 0

	for pol in policies:
		var action_cap := max_actions_override if max_actions_override > 0 else (12000 if SLOW_POLICIES.has(pol) else 4000)
		for sp in species_list:
			for cl in class_list:
				var pair := "%s/%s" % [sp, cl]
				if not pair_wins.has(pair):
					pair_wins[pair] = 0
					pair_runs[pair] = 0
				for i in seeds:
					var w := World.new_run(db, Rng.derive(i, salt + ":" + pair), String(sp), String(cl), "Soak")
					var tel := Telemetry.new()
					w.telemetry = tel
					var bot: AutoPlayer
					if pol == "baseline":
						bot = AutoPlayer.new(w)
					else:
						bot = PolicyPlayer.new(w, pol)
					bot.tactical = tactical
					var seen_boss_kills := {}
					var seen_depths := {w.depth: true}
					level_sum_by_depth[w.depth] = int(level_sum_by_depth.get(w.depth, 0)) + w.player.level
					level_cnt_by_depth[w.depth] = int(level_cnt_by_depth.get(w.depth, 0)) + 1
					var last_counter_size := 0
					for _step in action_cap:
						if w.state != World.State.PLAYING:
							break
						if not bot.step():
							if w.state != World.State.PLAYING or not w.player_wait():
								break
						# Snapshot player HP% the moment each unique boss dies (O(1) gate).
						if tel.counters.size() != last_counter_size:
							last_counter_size = tel.counters.size()
							for ck in tel.counters:
								var cks := String(ck)
								if cks.begins_with("boss_kill|"):
									var prev_cnt := int(seen_boss_kills.get(cks, 0))
									var cur_cnt := int(tel.counters[ck])
									if cur_cnt > prev_cnt:
										var bid := cks.substr(10)
										var hp_pct := int(round(100.0 * float(maxi(0, w.player.hp)) / float(maxi(1, w.player.stat("max_hp")))))
										boss_hp_sum[bid] = int(boss_hp_sum.get(bid, 0)) + hp_pct * (cur_cnt - prev_cnt)
										boss_hp_cnt[bid] = int(boss_hp_cnt.get(bid, 0)) + (cur_cnt - prev_cnt)
										class_boss_kills[cl] = int(class_boss_kills[cl]) + (cur_cnt - prev_cnt)
										seen_boss_kills[cks] = cur_cnt

					runs += 1
					turns_sum += w.turns
					pair_runs[pair] = int(pair_runs[pair]) + 1
					species_runs[sp] = int(species_runs[sp]) + 1
					class_runs[cl] = int(class_runs[cl]) + 1
					class_turns[cl] = int(class_turns[cl]) + w.turns
					policy_runs[pol] = int(policy_runs[pol]) + 1
					policy_turns[pol] = int(policy_turns[pol]) + w.turns
					for fid in w.visited_floors:
						distinct_floors[fid] = true
						if String(db.floor_def(fid).get("region_kind", "spine")) != "spine":
							branch_visits += 1
							policy_branches[pol] = int(policy_branches[pol]) + 1
					npcs_met_sum += w.npcs_met.size()
					threads_settled_sum += w.resolved_thread_count()
					threads_seen_sum += w.active_thread_ids().size() + w.resolved_thread_count() + (w.threads_state.get("refused", []) as Array).size()
					talents_learned_sum += w.player.talents.size()
					if w.contract != "":
						contracts_signed += 1

					# Aggregate telemetry counters.
					for rk in tel.relic_work:
						relics_worked += int(tel.relic_work[rk])
					for rk in tel.relic_transmute:
						relics_transmuted += int(tel.relic_transmute[rk])
					for ck in tel.counters:
						var cks := String(ck)
						var n := int(tel.counters[ck])
						if cks.begins_with("talent_used|"):
							var tid := cks.substr(12)
							talents_used[tid] = int(talents_used.get(tid, 0)) + n
							class_talents_used[cl] = int(class_talents_used[cl]) + n
						elif cks.begins_with("consumable|"):
							var cid := cks.substr(11)
							consumables_used[cid] = int(consumables_used.get(cid, 0)) + n
							class_consumables_used[cl] = int(class_consumables_used[cl]) + n
					for dk in tel.damage_taken:
						var parts := String(dk).split("|")
						var dtype := parts[1] if parts.size() > 1 else "unknown"
						var amt := int(tel.damage_taken[dk])
						dmg_taken_type[dtype] = int(dmg_taken_type.get(dtype, 0)) + amt
						class_dmg_taken[cl] = int(class_dmg_taken[cl]) + amt
					for dk in tel.damage_dealt:
						var parts := String(dk).split("|")
						var dtype := parts[1] if parts.size() > 1 else "unknown"
						var amt := int(tel.damage_dealt[dk])
						dmg_dealt_type[dtype] = int(dmg_dealt_type.get(dtype, 0)) + amt
						class_dmg_dealt[cl] = int(class_dmg_dealt[cl]) + amt
					for fl in tel.floor_log:
						var dep := int(fl["depth"])
						if not seen_depths.has(dep):
							seen_depths[dep] = true
							level_sum_by_depth[dep] = int(level_sum_by_depth.get(dep, 0)) + int(fl["level"])
							level_cnt_by_depth[dep] = int(level_cnt_by_depth.get(dep, 0)) + 1
					for sk in tel.sphere_turns:
						var s_parts := String(sk).split(":")
						if s_parts.size() > 0 and s_parts[0].begins_with("d"):
							var dep := s_parts[0].substr(1).to_int()
							turns_sum_by_depth[dep] = int(turns_sum_by_depth.get(dep, 0)) + int(tel.sphere_turns[sk])
							turns_cnt_by_depth[dep] = int(turns_cnt_by_depth.get(dep, 0)) + 1

					if w.state == World.State.WON:
						wins += 1
						pair_wins[pair] = int(pair_wins[pair]) + 1
						species_wins[sp] = int(species_wins[sp]) + 1
						class_wins[cl] = int(class_wins[cl]) + 1
						policy_wins[pol] = int(policy_wins[pol]) + 1
						var end_id := String(tel.counters.keys().filter(func(k): return String(k).begins_with("victory|"))[0]).substr(8) if not tel.counters.keys().filter(func(k): return String(k).begins_with("victory|")).is_empty() else "win"
						endings[end_id] = int(endings.get(end_id, 0)) + 1
					elif w.state == World.State.DEAD:
						death_cnt += 1
						class_deaths[cl] = int(class_deaths[cl]) + 1
						var ckey := "d%d %s" % [w.depth, w.death_cause]
						causes[ckey] = int(causes.get(ckey, 0)) + 1
						var dcls := String(tel.death.get("classification", "unknown"))
						death_classes[dcls] = int(death_classes.get(dcls, 0)) + 1
						var nloss := String(tel.death.get("loss", "unknown"))
						if nloss != "":
							named_losses[nloss] = int(named_losses.get(nloss, 0)) + 1
						burst_sum += float(tel.death.get("max_burst_pct", 0.0))
					else:
						timeouts += 1
					depths[w.depth] = int(depths.get(w.depth, 0)) + 1

	var elapsed_s := float(Time.get_ticks_msec() - started_ms) / 1000.0
	var mode_tag := "%s%s" % [policy_arg, "+tactical" if tactical else ""]
	print("mode %s  salt %s  seeds %d  runs %d  wins %s  timeouts %d  mean turns %d  elapsed %.1fs" % [
		mode_tag, salt, seeds, runs, _fmt_rate(wins, runs), timeouts, turns_sum / maxi(1, runs), elapsed_s,
	])
	print("telemetry: distinct_floors=%d/%d  branch_visits=%d  avg_npcs=%.2f  avg_threads_seen=%.2f  avg_threads_settled=%.2f  avg_talents=%.2f  contracts=%d  relic_work=%d  relic_transmute=%d" % [
		distinct_floors.size(), db.ids("floors").size(), branch_visits,
		float(npcs_met_sum) / maxi(1, runs), float(threads_seen_sum) / maxi(1, runs),
		float(threads_settled_sum) / maxi(1, runs), float(talents_learned_sum) / maxi(1, runs),
		contracts_signed, relics_worked, relics_transmuted,
	])
	if policies.size() > 1:
		print("wins by policy:")
		for pol in policies:
			var pr := int(policy_runs[pol])
			print("  %-12s %s  mean_turns=%d  branches=%d" % [pol, _fmt_rate(int(policy_wins[pol]), pr), int(policy_turns[pol]) / maxi(1, pr), int(policy_branches[pol])])
	print("wins by origin:")
	for sp in species_list:
		print("  %-16s %s" % [sp, _fmt_rate(int(species_wins[sp]), int(species_runs[sp]))])
	print("wins by calling:")
	for cl in class_list:
		var cr := maxi(1, int(class_runs[cl]))
		print("  %-22s %s  turns=%d  dmg_in=%d  dmg_out=%d  talents=%d  items=%d  bosses=%d" % [
			cl, _fmt_rate(int(class_wins[cl]), int(class_runs[cl])),
			int(class_turns[cl]) / cr, int(class_dmg_taken[cl]) / cr, int(class_dmg_dealt[cl]) / cr,
			int(class_talents_used[cl]) / cr, int(class_consumables_used[cl]) / cr, int(class_boss_kills[cl]),
		])
	print("final depth: ", depths)
	var lvl_parts: PackedStringArray = []
	for d in range(1, db.max_depth() + 1):
		if level_cnt_by_depth.has(d):
			var avg_l := float(level_sum_by_depth[d]) / float(level_cnt_by_depth[d])
			var avg_t := float(turns_sum_by_depth.get(d, 0)) / float(maxi(1, int(turns_cnt_by_depth.get(d, 1))))
			lvl_parts.append("d%d: lv%.1f / %.0ft (n=%d)" % [d, avg_l, avg_t, int(level_cnt_by_depth[d])])
	if not lvl_parts.is_empty():
		print("pacing by depth: ", ", ".join(lvl_parts))
	if not dmg_taken_type.is_empty():
		var dt_in: PackedStringArray = []
		for k in _sorted_keys_by_val(dmg_taken_type):
			dt_in.append("%s=%d" % [k, int(dmg_taken_type[k])])
		print("damage taken by type: ", ", ".join(dt_in))
	if not dmg_dealt_type.is_empty():
		var dt_out: PackedStringArray = []
		for k in _sorted_keys_by_val(dmg_dealt_type):
			dt_out.append("%s=%d" % [k, int(dmg_dealt_type[k])])
		print("damage dealt by type: ", ", ".join(dt_out))
	if not boss_hp_cnt.is_empty():
		print("boss kills (mean player HP% remaining):")
		for bid in _sorted_keys_by_val(boss_hp_cnt):
			var cnt := int(boss_hp_cnt[bid])
			print("  %-28s kills=%-3d avg_hp=%d%%" % [bid, cnt, int(round(float(boss_hp_sum[bid]) / float(cnt)))])
	if not death_classes.is_empty():
		print("death triage (mean max_burst=%.0f%%):" % [100.0 * burst_sum / float(maxi(1, death_cnt))])
		for k in _sorted_keys_by_val(death_classes):
			print("  %-28s %d" % [k, int(death_classes[k])])
	if not named_losses.is_empty():
		print("named losses: ", named_losses)
	if not endings.is_empty():
		print("endings: ", endings)
	if not talents_used.is_empty():
		var t_top: PackedStringArray = []
		for e in _top_n(talents_used, 10):
			t_top.append("%s=%d" % [e["key"], e["val"]])
		print("top talents used: ", ", ".join(t_top))
	# Flag active talents belonging to tested classes that were NEVER used.
	var dead_talents: PackedStringArray = []
	for tid in db.ids("talents"):
		var td := db.get_def("talents", String(tid))
		if String(td.get("kind", "")) == "active" and class_list.has(String(td.get("class_id", ""))):
			if not talents_used.has(String(tid)):
				dead_talents.append("%s(%s)" % [tid, td.get("class_id", "")])
	if not dead_talents.is_empty():
		print("unused active talents: ", ", ".join(dead_talents))
	if not consumables_used.is_empty():
		var c_top: PackedStringArray = []
		for e in _top_n(consumables_used, 10):
			c_top.append("%s=%d" % [e["key"], e["val"]])
		print("top consumables used: ", ", ".join(c_top))
	print("wins by pair: ", pair_wins)
	for k in _sorted_keys_by_val(causes):
		if int(causes[k]) >= 1:
			print("  died %-40s %d" % [k, int(causes[k])])

	if json_out != "":
		var payload := {
			"mode": mode_tag, "salt": salt, "seeds": seeds, "runs": runs, "wins": wins,
			"timeouts": timeouts, "mean_turns": turns_sum / maxi(1, runs), "elapsed_s": snappedf(elapsed_s, 0.1),
			"overall_ci95": [snappedf(wilson_ci(wins, runs).x, 0.1), snappedf(wilson_ci(wins, runs).y, 0.1)],
			"policies": policies, "species": species_list, "classes": class_list,
			"policy_wins": policy_wins, "policy_runs": policy_runs,
			"species_wins": species_wins, "species_runs": species_runs,
			"class_wins": class_wins, "class_runs": class_runs,
			"class_dmg_taken": class_dmg_taken, "class_dmg_dealt": class_dmg_dealt,
			"class_talents_used": class_talents_used, "class_consumables_used": class_consumables_used,
			"class_boss_kills": class_boss_kills, "depths": depths,
			"damage_taken_type": dmg_taken_type, "damage_dealt_type": dmg_dealt_type,
			"death_classes": death_classes, "named_losses": named_losses, "endings": endings,
			"talents_used": talents_used, "unused_active_talents": Array(dead_talents),
			"consumables_used": consumables_used, "causes": causes,
			"distinct_floors": distinct_floors.size(), "total_floors": db.ids("floors").size(),
			"branch_visits": branch_visits, "contracts_signed": contracts_signed,
			"relics_worked": relics_worked, "relics_transmuted": relics_transmuted,
		}
		var abs_path := ProjectSettings.globalize_path(json_out) if json_out.begins_with("res://") or json_out.begins_with("user://") else json_out
		DirAccess.make_dir_recursive_absolute(abs_path.get_base_dir())
		var f := FileAccess.open(abs_path, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(payload, "\t"))
			f.close()
			print("wrote JSON report: ", abs_path)
		else:
			print("ERROR: could not write JSON report: ", abs_path)
	quit(0)
