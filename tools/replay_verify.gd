extends SceneTree
## Headless CLI replay verifier (T3.1).
## Usage: godot --headless --path . --script res://tools/replay_verify.gd -- path/to/replay.json [expected_sha256]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Usage: godot --headless --path . --script res://tools/replay_verify.gd -- <replay.json> [expected_hash]")
		quit(2)
		return
	var path := String(args[0])
	var expected := String(args[1]) if args.size() >= 2 else ""
	if not FileAccess.file_exists(path):
		printerr("Replay file not found: %s" % path)
		quit(2)
		return
	var rep := Replay.from_json(FileAccess.get_file_as_string(path))
	if rep == null:
		printerr("Failed to parse replay JSON: %s" % path)
		quit(1)
		return
	var db := ContentDB.load_default()
	var res := Replay.verify(db, rep, expected)
	print("REPLAY ok=%s turns=%d hp=%d state=%d hash=%s" % [
		str(res["ok"]), int(res["turns"]), int(res["hp"]), int(res["state"]), String(res["hash"])
	])
	if not bool(res["ok"]):
		for mm in res["mismatches"]:
			printerr("MISMATCH: %s" % String(mm))
		quit(1)
		return
	quit(0)
