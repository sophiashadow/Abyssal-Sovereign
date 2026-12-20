extends SceneTree
## Headless CLI content/mod pack validator (T3.4).
## Usage: godot --headless --path . --script res://tools/validate_mod.gd -- <pack_dir> [pack_dir2 ...]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Usage: godot --headless --path . --script res://tools/validate_mod.gd -- <pack_dir> [...]")
		quit(2)
		return
	var packs: PackedStringArray = []
	for a in args:
		packs.append(String(a))
	var base := ContentDB.load_default()
	var db := ContentDB.load_default(packs)
	print("MOD_VALIDATE valid=%s core_fp=%s pack_fp=%s changed=%s warnings=%d errors=%d" % [
		str(db.is_valid()),
		base.fingerprint(),
		db.fingerprint(),
		str(base.fingerprint() != db.fingerprint()),
		db.warnings.size(),
		db.errors.size(),
	])
	for warn in db.warnings:
		print("WARN: %s" % warn)
	if not db.is_valid():
		for err in db.errors:
			printerr("ERROR: %s" % err)
		quit(1)
		return
	quit(0)
