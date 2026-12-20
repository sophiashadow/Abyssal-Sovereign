extends TestCase
## Automated verification for T3.4 declarative mod pack discovery, safe loading,
## malformed pack rejection, fingerprint isolation, and Morgue flagging.

const TEST_ROOT := "user://mods_test_t34"


func _cleanup() -> void:
	var abs_root := ProjectSettings.globalize_path(TEST_ROOT)
	_rm_tree(abs_root)


func _rm_tree(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var d := DirAccess.open(path)
	if d == null:
		return
	for f in d.get_files():
		DirAccess.remove_absolute(path.path_join(f))
	for sub in d.get_directories():
		_rm_tree(path.path_join(sub))
	DirAccess.remove_absolute(path)


func _write(path: String, text: String) -> void:
	var abs_dir := ProjectSettings.globalize_path(path.get_base_dir())
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var fa := FileAccess.open(path, FileAccess.WRITE)
	fa.store_string(text)
	fa.close()


func test_mod_discovery_skips_hidden_and_missing_dirs() -> void:
	_cleanup()
	eq(ContentDB.discover_packs(TEST_ROOT).size(), 0, "missing root returns empty")
	_write(TEST_ROOT + "/pack_b/items.json", "{}")
	_write(TEST_ROOT + "/pack_a/items.json", "{}")
	_write(TEST_ROOT + "/_disabled/items.json", "{}")
	_write(TEST_ROOT + "/.hidden/items.json", "{}")
	var found := ContentDB.discover_packs(TEST_ROOT)
	eq(found.size(), 2, "skips underscore and dot directories")
	ok(found[0].ends_with("pack_a") and found[1].ends_with("pack_b"), "discovers sorted pack paths")
	_cleanup()


func test_safe_loader_accepts_valid_pack_and_rejects_broken_pack() -> void:
	_cleanup()
	var base := ContentDB.load_default()
	var good_dir := TEST_ROOT + "/good_pack"
	var bad_dir := TEST_ROOT + "/bad_pack"
	_write(good_dir + "/items.json", JSON.stringify({
		"schema": "items", "version": 1,
		"entries": [{
			"id": "modded_salve", "name": "modded salve", "glyph": "!",
			"color": "#78bea7", "kind": "consumable", "description": "A test mod salve.",
			"effect": "heal", "heal": "1d4+1", "stackable": true,
		}],
	}))
	_write(bad_dir + "/items.json", "{broken json")

	var db_loaded := ContentDB.load_default_safe(PackedStringArray([bad_dir, good_dir]))
	ok(db_loaded.is_valid(), "core + valid pack stay valid despite bad pack")
	ok(db_loaded.is_modded(), "flags database as modded when valid pack loads")
	eq(db_loaded.loaded_mods, PackedStringArray(["good_pack"]), "accepts only valid pack")
	eq(db_loaded.rejected_mods.size(), 1, "records rejected pack errors")
	ok(db_loaded.has("items", "modded_salve"), "valid pack entry loaded")
	ok(db_loaded.fingerprint() != base.fingerprint(), "added entry shifts content fingerprint")
	ok(db_loaded.mod_fingerprint() != "", "exposes non-empty mod fingerprint")

	var w := World.new_run(db_loaded, 3401, "human", "fallen_knight", "Modded")
	var morgue_txt := Morgue.format(w, db_loaded)
	ok(morgue_txt.find("Mods:") >= 0 and morgue_txt.find("good_pack") >= 0, "Morgue flags modded run")

	var db_bad_only := ContentDB.load_default_safe(PackedStringArray([bad_dir]))
	ok(db_bad_only.is_valid(), "bad-only load falls back to valid core")
	ok(not db_bad_only.is_modded(), "bad-only load is not marked modded")
	eq(db_bad_only.fingerprint(), base.fingerprint(), "core fingerprint preserved verbatim")
	_cleanup()
