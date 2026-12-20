extends TestCase
## Automated verification for bulk QoL actions (multi-drop, take-all),
## new GameSettings toggles (load_mods, echoes_enabled), and Explain parity.


func test_player_drop_many_dedupes_sorts_and_spends_one_turn() -> void:
	var w := World.new_run(db(), 7101, "human", "fallen_knight", "Dropper")
	w.player.inventory.clear()
	var a := w._new_item("rusted_blade")
	var b := w._new_item("stiletto")
	var c := w._new_item("notched_longsword")
	var d := w._new_item("ritual_knife")
	for it in [a, b, c, d]:
		w.player.inventory.append(it)
	var t_before := w.turns
	eq(w.player_drop_many([]), 0, "empty drop list is a no-op")
	eq(w.turns, t_before, "empty drop spends no turn")
	# Include duplicate index and out-of-range index; order shouldn't shift removal.
	var dropped_n := w.player_drop_many([0, 2, 2, 99, -1])
	eq(dropped_n, 2, "drops exact deduplicated valid count")
	eq(w.turns, t_before + 1, "multi-drop spends exactly 1 turn")
	eq(w.player.inventory.size(), 2, "two items remain in pack")
	eq(w.player.inventory[0], b, "kept item b")
	eq(w.player.inventory[1], d, "kept item d")
	var floor_items := w.current_floor().items_at(w.player.pos)
	eq(floor_items.size(), 2, "both dropped items lie on player tile")
	for fit in floor_items:
		ok(fit.dropped, "dropped item marked dropped for auto-pickup safety")


func test_player_pickup_all_respects_dropped_and_pack_limit() -> void:
	var w := World.new_run(db(), 7102, "human", "fallen_knight", "Taker")
	w.player.inventory.clear()
	var f1 := w._new_item("rusted_blade")
	var f2 := w._new_item("stiletto")
	var own := w._new_item("ritual_knife")
	own.dropped = true
	for fit in [f1, f2, own]:
		fit.pos = w.player.pos
		w.current_floor().items.append(fit)
	var t_before := w.turns
	eq(w.player_pickup_all(true), 2, "takes non-dropped items only")
	eq(w.turns, t_before + 1, "take-all spends 1 turn")
	eq(w.current_floor().items_at(w.player.pos).size(), 1, "leaves deliberately dropped item")
	eq(w.player_pickup_all(false), 1, "explicit skip_dropped=false takes remaining item")
	eq(w.current_floor().items_at(w.player.pos).size(), 0, "tile now clear")

	# Pack-limit stop check
	while w.player.inventory.size() < Actor.INVENTORY_LIMIT - 1:
		w.player.inventory.append(w._new_item("rusted_blade"))
	for _i in 3:
		var extra := w._new_item("stiletto")
		extra.pos = w.player.pos
		w.current_floor().items.append(extra)
	eq(w.player_pickup_all(false), 1, "stops cleanly when pack hits INVENTORY_LIMIT")
	eq(w.player.inventory.size(), Actor.INVENTORY_LIMIT, "pack never exceeds limit")
	eq(w.current_floor().items_at(w.player.pos).size(), 2, "remaining items stay on floor")


func test_settings_mods_echoes_persistence_and_explain() -> void:
	var gs := GameSettings.new()
	ok(not gs.load_mods and not gs.echoes_enabled, "mods and echoes default off")
	gs.load_mods = true
	gs.echoes_enabled = true
	var path := "user://settings_t_qol.cfg"
	gs.save_to_path(path)
	var gs2 := GameSettings.new()
	gs2.load_from_path(path)
	ok(gs2.load_mods and gs2.echoes_enabled, "new toggles survive save/load")
	var abs_p := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		DirAccess.remove_absolute(abs_p)
	ok(Explain.badge_legend().find("[low]") >= 0, "badge legend explains [low]")
	ok(String(Explain.setting("load_mods").get("title", "")) != "", "Explain documents load_mods")
	ok(String(Explain.setting("echoes_enabled").get("title", "")) != "", "Explain documents echoes_enabled")
