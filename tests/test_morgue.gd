extends TestCase
## Automated verification for plain-text Morgue formatting, atomic MorgueIO saving,
## Final Moments extraction, and deterministic offline Daily Seed generation.


func test_daily_seed_is_deterministic_and_date_specific() -> void:
	var l1 := Morgue.daily_label("2026-12-17")
	eq(l1, "daily:2026-12-17", "daily_label formats explicit date")
	var s1 := Morgue.daily_seed("2026-12-17")
	var s1_b := Morgue.daily_seed("2026-12-17")
	var s2 := Morgue.daily_seed("2026-12-18")
	eq(s1, s1_b, "daily_seed is deterministic for same date")
	ok(s1 != s2, "daily_seed changes across dates")
	ok(Morgue.daily_label("") != "", "daily_label without arg uses system date")


func test_morgue_formats_death_and_victory_without_touching_rng() -> void:
	var w := TestHelpers.ascii_world(["#####", "#@g.#", "#####"], {"g": "ghoul"}, "human", "fallen_knight")
	w.player.name = "MorgueTester"
	w.player.talents["shield_bash"] = 1
	w.log_msg("A chill wind rises.", "info")
	w.log_msg("The ghoul claws you!", "danger")
	w.state = World.State.DEAD
	w.death_cause = "ghoul"
	var rng_before := w.rng.get_state_string()

	var text := Morgue.format(w, db())
	eq(w.rng.get_state_string(), rng_before, "Morgue.format preserves RNG state on death")
	ok(text.find("ABYSSAL SOVEREIGN — MORGUE FILE") >= 0, "includes Morgue header")
	ok(text.find("Slain by ghoul") >= 0, "includes Cause of Death")
	ok(text.find("Seed: %d" % w.run_seed) >= 0, "includes run seed")
	ok(text.find("Weapon") >= 0 and text.find("Amulet") >= 0, "includes equipment slots")
	ok(text.find("Final Moments") >= 0 and text.find("The ghoul claws you!") >= 0, "includes Final Moments log")
	var moments := Morgue.last_moments(w, 2)
	eq(moments.size(), 2, "last_moments limits count cleanly")
	eq(String(moments[1]), "The ghoul claws you!", "last_moments preserves chronological order")

	# Victory check
	var w_win := World.new_run(db(), 4242, "cambion", "occultist", "Victor")
	w_win.state = World.State.WON
	w_win.way_serpent = 4
	var rng_win := w_win.rng.get_state_string()
	var win_text := Morgue.format(w_win, db())
	eq(w_win.rng.get_state_string(), rng_win, "Morgue.format preserves RNG state on victory")
	ok(win_text.find("Seed: 4242") >= 0, "victory Morgue includes run seed")
	ok(win_text.find("Slain by") < 0, "victory Morgue omits death cause")


func test_morgue_io_writes_and_reads_atomically() -> void:
	var w := World.new_run(db(), 9191, "human", "fallen_knight", "Archivist")
	w.state = World.State.DEAD
	w.death_cause = "falling stone"
	var content := Morgue.format(w, db())
	var test_dir := "user://morgues_test"
	var saved_path := MorgueIO.save(content, w.run_seed, false, test_dir)
	ok(saved_path != "" and FileAccess.file_exists(saved_path), "MorgueIO.save creates file cleanly")
	ok(not FileAccess.file_exists(saved_path + ".tmp"), "MorgueIO.save leaves no .tmp file")
	eq(FileAccess.get_file_as_string(saved_path), content, "saved Morgue matches formatted text")

	var abs_p := ProjectSettings.globalize_path(saved_path)
	if FileAccess.file_exists(abs_p):
		DirAccess.remove_absolute(abs_p)
	var abs_dir := ProjectSettings.globalize_path(test_dir)
	if DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.remove_absolute(abs_dir)


func test_unused_lifelines_reports_known_tools_without_spoilers() -> void:
	var w := World.new_run(db(), 5151, "human", "fallen_knight", "Lifeline")
	w.player.inventory.clear()
	w.player.talents.clear()
	w.player.cooldowns.clear()
	w.id_known["healing_salve"] = true
	w.id_known["scroll_of_phase_step"] = true
	w.id_known["scroll_of_sanctuary_ward"] = false
	var salve := w._new_item("healing_salve")
	var phase := w._new_item("scroll_of_phase_step")
	var hidden_scroll := w._new_item("scroll_of_sanctuary_ward")
	var halo := w._new_item("broken_halo")
	var purse := w._new_item("almoners_purse")
	for it in [salve, phase, hidden_scroll, halo, purse]:
		w._add_to_inventory(w.player, it)
	w.player.statuses.append({"id": "almoners_grace", "turns": 5})
	w.player.resource = 3
	w.player.talents["shield_brace"] = 1
	w.player.talents["break_the_chain"] = 1
	w.player.cooldowns["break_the_chain"] = 3
	w.player.talents["unyielding_march"] = 1
	w.state = World.State.DEAD
	w.death_cause = "ghoul"
	var rng_before := w.rng.get_state_string()

	var lifelines := Morgue.unused_lifelines(w, db())
	var joined := "\n".join(lifelines)
	eq(w.rng.get_state_string(), rng_before, "unused_lifelines preserves RNG state")
	ok(joined.find(w.item_name(salve)) >= 0, "includes identified healing consumable")
	ok(joined.find(w.item_name(phase)) >= 0, "includes identified escape scroll")
	ok(joined.find("Broken Halo") >= 0, "includes inactive defensive relic")
	ok(joined.find("Shield Brace") >= 0 or joined.find("talent ready") >= 0, "includes ready survival talent: %s" % joined)
	ok(joined.find("Sanctuary Ward") < 0, "excludes unidentified scroll")
	ok(joined.find("Almoner") < 0, "excludes already-active relic")
	ok(joined.find("Break the Chain") < 0, "excludes cooling survival talent")
	ok(joined.find("Unyielding March") < 0, "excludes unaffordable survival talent")

	var text := Morgue.format(w, db())
	ok(text.find("--- Unused Lifelines ---") >= 0, "death Morgue contains Unused Lifelines section")

	w.state = World.State.WON
	eq(Morgue.unused_lifelines(w, db()).size(), 0, "victory returns no unused lifelines")
	ok(Morgue.format(w, db()).find("--- Unused Lifelines ---") < 0, "victory Morgue omits Unused Lifelines")
