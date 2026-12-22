class_name Replay
extends RefCounted
## T3.1 Pure, deterministic command-log recorder and verifier.
## Records compact player commands against World's public API and replays them
## from the initial run header to prove bit-identical state reproduction.
## Never mutates World RNG or requires changes to SAVE_VERSION.

const REPLAY_VERSION := 1

var header: Dictionary = {}
var commands: Array[Dictionary] = []


static func start(w: World) -> Replay:
	var r := Replay.new()
	if w == null or w.player == null:
		return r
	r.header = {
		"version": REPLAY_VERSION,
		"seed": w.run_seed,
		"species": w.player.species_id,
		"class": w.player.class_id,
		"name": w.player.name,
		"difficulty": w.difficulty,
		"content_fp": w.db.fingerprint() if w.db != null else "",
	}
	return r


func record(turn_before: int, action: String, args: Array = []) -> void:
	commands.append({"t": turn_before, "a": action, "args": args.duplicate(true)})


## Helper that records and executes a command on `w`, returning the action result.
func exec(w: World, action: String, args: Array = []) -> bool:
	var t_before := w.turns
	var ok := Replay.dispatch(w, action, args)
	if ok:
		record(t_before, action, args)
	return ok


func to_dict() -> Dictionary:
	return {
		"header": header.duplicate(true),
		"commands": commands.duplicate(true),
	}


func to_json() -> String:
	return JSON.stringify(to_dict())


static func from_dict(d: Dictionary) -> Replay:
	var r := Replay.new()
	var h: Variant = d.get("header", {})
	if typeof(h) == TYPE_DICTIONARY:
		r.header = (h as Dictionary).duplicate(true)
	var cmds: Variant = d.get("commands", [])
	if typeof(cmds) == TYPE_ARRAY:
		for c in cmds:
			if typeof(c) == TYPE_DICTIONARY:
				r.commands.append((c as Dictionary).duplicate(true))
	return r


static func from_json(text: String) -> Replay:
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return null
	return Replay.from_dict(parsed)


static func world_hash(w: World) -> String:
	if w == null:
		return ""
	var d := w.to_dict()
	d.erase("log")
	return JSON.stringify(d, "", true).sha256_text()


static func dispatch(w: World, action: String, args: Array) -> bool:
	if w == null:
		return false
	match action:
		"move":
			if args.size() >= 2:
				return w.player_move(Vector2i(int(args[0]), int(args[1])))
		"wait":
			return w.player_wait()
		"pickup":
			return w.player_pickup(bool(args[0]) if args.size() >= 1 else false)
		"pickup_all":
			return w.player_pickup_all(bool(args[0]) if args.size() >= 1 else true) > 0
		"drop":
			if args.size() >= 1:
				return w.player_drop(int(args[0]))
		"drop_many":
			if args.size() >= 1 and typeof(args[0]) == TYPE_ARRAY:
				return w.player_drop_many(args[0]) > 0
		"use":
			if args.size() >= 1:
				return w.player_use(int(args[0]))
		"use_at":
			if args.size() >= 3:
				return w.player_use_at(int(args[0]), Vector2i(int(args[1]), int(args[2])))
		"fire":
			if args.size() >= 2:
				return w.player_fire(Vector2i(int(args[0]), int(args[1])))
			return w.player_fire()
		"work_relic":
			if args.size() >= 1:
				return w.player_work_relic(int(args[0]))
		"transmute_relic":
			if args.size() >= 1:
				return w.player_transmute_relic(int(args[0]))
		"unequip":
			if args.size() >= 1:
				return w.player_unequip(String(args[0]))
		"descend_gate":
			if args.size() >= 1:
				return w.player_descend_gate(String(args[0]))
		"stairs":
			return w.player_stairs()
		"mask":
			if args.size() >= 1:
				return w.player_switch_mask(String(args[0]))
		"spend_stat":
			if args.size() >= 1:
				return w.player_spend_stat(String(args[0]))
		"learn_talent":
			if args.size() >= 1:
				return w.player_learn_talent(String(args[0]))
		"talent":
			if args.size() >= 3:
				return w.player_use_talent(String(args[0]), Vector2i(int(args[1]), int(args[2])))
			elif args.size() >= 1:
				return w.player_use_talent(String(args[0]))
		"sign_contract":
			if args.size() >= 1:
				return w.player_sign_contract(String(args[0]))
		"abandon_thread":
			if args.size() >= 1:
				return w.abandon_thread(String(args[0]))
		"take_covenant":
			if args.size() >= 1:
				return w.player_take_covenant(String(args[0]))
		"take_curse_bargain":
			if args.size() >= 1:
				return w.player_take_curse_bargain(String(args[0]))
		"burn_oath":
			return w.player_burn_oath()
		"search":
			return w.player_search()
		"interact":
			if args.size() >= 2:
				var choice := String(args[2]) if args.size() >= 3 else ""
				return w.player_interact(Vector2i(int(args[0]), int(args[1])), choice)
	return false


## Replays `rep` from scratch against `content` and returns verification info.
static func verify(content: ContentDB, rep: Replay, expected_hash: String = "") -> Dictionary:
	var mismatches: Array[String] = []
	if content == null or rep == null or rep.header.is_empty():
		return {"ok": false, "hash": "", "turns": 0, "hp": 0, "state": -1, "mismatches": ["missing content or replay header"]}
	var h := rep.header
	if int(h.get("version", 0)) != REPLAY_VERSION:
		mismatches.append("unsupported replay version %s" % str(h.get("version", 0)))
		return {"ok": false, "hash": "", "turns": 0, "hp": 0, "state": -1, "mismatches": mismatches}
	var rec_fp := String(h.get("content_fp", ""))
	var cur_fp := content.fingerprint()
	if rec_fp != "" and rec_fp != cur_fp:
		mismatches.append("content fingerprint mismatch: expected %s got %s" % [rec_fp, cur_fp])
		return {"ok": false, "hash": "", "turns": 0, "hp": 0, "state": -1, "mismatches": mismatches}
	var w := World.new_run(
		content,
		int(h.get("seed", 0)),
		String(h.get("species", "human")),
		String(h.get("class", "fallen_knight")),
		String(h.get("name", "Exile")),
		String(h.get("difficulty", "exile"))
	)
	for i in rep.commands.size():
		var cmd: Dictionary = rep.commands[i]
		var exp_t := int(cmd.get("t", -1))
		if exp_t >= 0 and w.turns != exp_t:
			mismatches.append("cmd %d turn drift: expected %d got %d" % [i, exp_t, w.turns])
			break
		var act := String(cmd.get("a", ""))
		var args: Array = cmd.get("args", [])
		if not Replay.dispatch(w, act, args):
			mismatches.append("cmd %d (%s) returned false at turn %d" % [i, act, w.turns])
			break
	var final_hash := Replay.world_hash(w)
	if expected_hash != "" and final_hash != expected_hash:
		mismatches.append("final hash mismatch: expected %s got %s" % [expected_hash, final_hash])
	return {
		"ok": mismatches.is_empty(),
		"hash": final_hash,
		"turns": w.turns,
		"hp": w.player.hp,
		"state": int(w.state),
		"mismatches": mismatches,
	}


## Replays `rep` up to `step_idx` commands (clamped to 0..commands.size()) on a fresh
## World with omniscience visibility enabled, for post-death replay viewing.
static func replay_to_step(content: ContentDB, rep: Replay, step_idx: int) -> Dictionary:
	if content == null or rep == null or rep.header.is_empty():
		return {"ok": false, "world": null, "step": 0, "total": 0, "last_cmd": {}, "error": "missing content or replay header"}
	var h := rep.header
	if int(h.get("version", 0)) != REPLAY_VERSION:
		return {"ok": false, "world": null, "step": 0, "total": rep.commands.size(), "last_cmd": {}, "error": "unsupported replay version"}
	var total := rep.commands.size()
	var target := clampi(step_idx, 0, total)
	var w := World.new_run(
		content,
		int(h.get("seed", 0)),
		String(h.get("species", "human")),
		String(h.get("class", "fallen_knight")),
		String(h.get("name", "Exile")),
		String(h.get("difficulty", "exile"))
	)
	var err := ""
	var last_cmd: Dictionary = {}
	var done := 0
	for i in target:
		var cmd: Dictionary = rep.commands[i]
		var act := String(cmd.get("a", ""))
		var args: Array = cmd.get("args", [])
		var ok := Replay.dispatch(w, act, args)
		if not ok:
			err = "cmd %d (%s) failed at turn %d" % [i, act, w.turns]
			break
		last_cmd = cmd
		done = i + 1
	var cur := w.current_floor()
	if cur != null:
		cur.visible.fill(1)
	return {
		"ok": err == "",
		"world": w,
		"step": done,
		"total": total,
		"last_cmd": last_cmd,
		"error": err,
	}
