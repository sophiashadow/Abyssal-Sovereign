class_name SaveIO
extends RefCounted
## One save slot: the unfinished run. Written atomically (temp file, then
## rename) so a crash or an Android process kill mid-write leaves the
## previous save intact. Deleted on death or victory: permadeath.

const DEFAULT_PATH := "user://run.save.json"


static func exists(path: String = DEFAULT_PATH) -> bool:
	return FileAccess.file_exists(path)


static func save(world: World, path: String = DEFAULT_PATH) -> Error:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(world.to_dict()))
	f.flush()
	var werr := f.get_error()
	f.close()
	if werr != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return werr
	var dir := DirAccess.open(path.get_base_dir())
	if dir == null:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return ERR_CANT_OPEN
	if FileAccess.file_exists(path):
		var cur_text := FileAccess.get_file_as_string(path)
		var cur_json := JSON.new()
		if cur_json.parse(cur_text) == OK and typeof(cur_json.data) == TYPE_DICTIONARY:
			DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(path + ".bak"))
	var err := dir.rename(tmp.get_file(), path.get_file())
	if err != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	return err


static func _try_load_file(db: ContentDB, errors: PackedStringArray, path: String) -> World:
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	if json.parse(text) != OK:
		errors.append("the saved run is unreadable (line %d: %s)" % [json.get_error_line() + 1, json.get_error_message()])
		return null
	if typeof(json.data) != TYPE_DICTIONARY:
		errors.append("the saved run is unreadable (expected a JSON object)")
		return null
	return World.from_dict(db, json.data, errors)


static func load_world(db: ContentDB, errors: PackedStringArray, path: String = DEFAULT_PATH) -> World:
	if not FileAccess.file_exists(path):
		errors.append("no saved run")
		return null
	var primary_errs: PackedStringArray = []
	var w := _try_load_file(db, primary_errs, path)
	if w != null:
		return w
	var bak := path + ".bak"
	if FileAccess.file_exists(bak):
		var bak_errs: PackedStringArray = []
		var bw := _try_load_file(db, bak_errs, bak)
		if bw != null:
			push_warning("SaveIO: primary save at %s failed (%s); recovered from backup %s" % [path, "; ".join(primary_errs), bak])
			return bw
	errors.append_array(primary_errs)
	return null


static func delete(path: String = DEFAULT_PATH) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var bak := path + ".bak"
	if FileAccess.file_exists(bak):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(bak))
