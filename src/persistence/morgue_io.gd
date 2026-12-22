class_name MorgueIO
extends RefCounted
## Atomic persistence for plain-text end-of-run Morgue files (user://morgues/).

const DIR := "user://morgues"


static func save(text: String, seed_val: int, won: bool, dir_path: String = DIR) -> String:
	if text.strip_edges() == "":
		return ""
	var abs_dir := ProjectSettings.globalize_path(dir_path)
	if DirAccess.make_dir_recursive_absolute(abs_dir) != OK and not DirAccess.dir_exists_absolute(abs_dir):
		return ""
	var tag := "victory" if won else "loss"
	var stamp := int(Time.get_unix_time_from_system())
	var file_name := "morgue_%s_%d_%d.txt" % [tag, seed_val, stamp]
	var final_path := dir_path.path_join(file_name)
	var tmp_path := final_path + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(text)
	f.flush()
	var werr := f.get_error()
	f.close()
	if werr != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		return ""
	var dir := DirAccess.open(abs_dir)
	if dir == null:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		return ""
	if dir.rename(tmp_path.get_file(), file_name) != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		return ""
	return final_path
