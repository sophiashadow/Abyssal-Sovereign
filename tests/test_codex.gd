extends TestCase
## M6.8 Discovery, Codex and Run History:
## Knowledge-only cross-run catalog, zero-spoiler gating for unseen entries,
## atomic CodexIO persistence separate from SaveIO, run history, and zero RNG/World coupling.

const TEST_PATH := "user://test_codex_m68.json"


func test_codex_discovery_zero_spoilers_and_persistence() -> void:
	CodexIO.delete(TEST_PATH)
	var c := Codex.new()
	var w := World.new_run(db(), 6801, "human", "occultist", "Archivist")
	c.record_from_world(w)
	# Only starting/visited floor and identified starting items appear; unvisited floors remain absent.
	ok(c.floors.has("ossuary_warrens"), "starting floor recorded")
	ok(not c.floors.has("sealed_stair"), "unvisited Sphere 7 floor is not spoiled")
	ok(c.items.has("healing_salve"), "identified starting item recorded")
	ok(not c.items.has("marrow_cordial"), "unseen consumable not spoiled")

	# Interact with NPC or mark thread/victory to test run history + atomic save/load.
	w.player_learn_talent("gaze_of_lilith")
	w.threads_state["pool"] = ["unfiled_census_leaf"]
	w.discover_thread("unfiled_census_leaf")
	w.resolve_thread("unfiled_census_leaf", "sacrifice")
	w.state = World.State.WON
	c.record_run_end(w)
	eq(c.runs.size(), 1, "completed run appended to history")
	eq(String(c.runs[0]["outcome"]), "victory", "victory outcome recorded")
	eq(String(c.threads.get("unfiled_census_leaf", "")), "settled", "settled thread recorded")

	# Save atomically to CodexIO and reload cleanly.
	eq(CodexIO.save(c, TEST_PATH), OK, "CodexIO saved atomically")
	var loaded := CodexIO.load_codex(TEST_PATH)
	ok(loaded.floors.has("ossuary_warrens"), "loaded floor discovery preserved")
	eq(loaded.runs.size(), 1, "loaded run history preserved")
	eq(String(loaded.runs[0]["hero"]), "Archivist", "loaded hero name preserved")

	# Corrupt JSON falls back safely to empty Codex instead of crashing, and backs up .corrupt.
	var f := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	f.store_string("{corrupt")
	f.close()
	var fallback := CodexIO.load_codex(TEST_PATH)
	eq(fallback.runs.size(), 0, "corrupt codex falls back cleanly")
	ok(FileAccess.file_exists(TEST_PATH + ".corrupt"), "corrupt codex backed up to .corrupt")
	CodexIO.delete(TEST_PATH + ".corrupt")
	CodexIO.delete(TEST_PATH)
	ok(not FileAccess.file_exists(TEST_PATH), "temp test codex cleaned up")

	# Reloading codex rebuilds _recorded_runs so record_run_end does not duplicate runs.
	var c2 := Codex.new()
	c2.record_run_end(w)
	eq(c2.runs.size(), 1, "first record_run_end appends 1 run")
	var c2_reloaded := Codex.from_dict(c2.to_dict())
	c2_reloaded.record_run_end(w)
	eq(c2_reloaded.runs.size(), 1, "reloaded codex deduplicates record_run_end")


func test_codex_conduct_seals_persistence_and_legacy_compat() -> void:
	var c := Codex.new()
	# Death must never award victory mastery seals.
	var lost := World.new_run(db(), 6802, "human", "fallen_knight", "Fallen")
	lost.state = World.State.DEAD
	c.record_run_end(lost)
	eq(c.seals.size(), 0, "death does not award mastery seals")

	# Victory with intact no_damage & steel_only (and broken no_healing) awards only intact seals.
	var won := World.new_run(db(), 6803, "human", "fallen_knight", "Pure")
	won.conduct_no_damage = true
	won.conduct_no_healing = false
	won.conduct_melee_only = true
	won.state = World.State.WON
	c.record_run_end(won)
	eq(int(c.seals.get("untouched", {}).get("earned", 0)), 1, "untouched seal recorded on victory")
	eq(int(c.seals.get("steel_only", {}).get("earned", 0)), 1, "steel_only seal recorded on victory")
	ok(not c.seals.has("unmended"), "broken conduct seal not awarded")
	eq((c.runs[0].get("seals", []) as Array).size(), 2, "run history stores earned seals")

	# Round-trip preserves seals cleanly.
	var reloaded := Codex.from_dict(c.to_dict())
	eq(int(reloaded.seals.get("untouched", {}).get("earned", 0)), 1, "reloaded codex keeps untouched seal")
	eq(int(reloaded.seals.get("steel_only", {}).get("earned", 0)), 1, "reloaded codex keeps steel_only seal")

	# Legacy v1 codex missing "seals" loads cleanly as empty.
	var legacy := c.to_dict()
	legacy.erase("seals")
	var legacy_c := Codex.from_dict(legacy)
	eq(legacy_c.seals.size(), 0, "legacy codex without seals loads cleanly")
