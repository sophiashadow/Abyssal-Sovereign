class_name PolicyPlayer
extends AutoPlayer
## M7.1 deterministic policy bots. Each policy is a fixed rule set that plays
## through World's public API only, so a run is replayable from (seed, policy).
## Policies are measurements of different play styles, not of human play, and
## their parameters are never tuned against validation seeds.
##
##   baseline    the M6.10 AutoPlayer, unchanged (spine-direct)
##   aggressive  low heal threshold, throws everything, never retreats
##   defensive   heals and rests early, ranged first, retreats upstairs to recover
##   explorer    clears each floor (items, sites, secrets), then visits both branches
##   preserver   hoards consumables, relies on rest, no False Light or relic work
##   specialist  leans into the calling's signature tree and uses its whole kit
##   narrative   meets people, takes threads, signs a contract, pursues thread goals
##   random      uniformly random legal-ish actions (control; seeded independently)
##
## Where a policy navigates it may read the full floor map (known exits, feature
## locations). That is a bot convenience, as it was in M6.10, and is documented
## in docs/M7_SPEC.md; it is not a claim about what a human can see.

const CONTRACT_IDS: Array[String] = ["the_fast", "vow_of_poverty", "the_taken_name", "the_crown_taken"]
const POLICIES: Array[String] = ["baseline", "aggressive", "defensive", "explorer", "preserver", "specialist", "narrative", "random"]

## Signature tree per calling for the specialist policy.
const SIGNATURE_TREE := {
	"fallen_knight": "Oathbreaker", "occultist": "Mask Governance", "assassin": "Venom & Stiletto",
	"preliator_warden": "Iron Threshold", "tithe_marksman": "Quartermark Volley",
	"rite_weaver": "Chalk Geometry", "false_light_alchemist": "Volatile Flasks", "ophite_binder": "Seam Binding",
}
## Talent effects that heal, ward or purge; the specialist keeps them for low health.
const DEFENSIVE_EFFECTS: Array[String] = ["shield_brace", "unyielding_march", "threshold_hold", "iron_posture", "unbroken_wall",
		"volatile_salve", "cleanse_vapor", "transmute_pain", "sanctify_ground", "quiet_absolution", "break_the_chain",
		"philosophers_loan", "summon_ward_sigil", "ophite_ward", "place_snare", "fade_to_ash", "backstep", "veil_step"]

var policy := "baseline"
var mask_play := false ## wear a Mask only while fighting and cool in Bare Face between fights
var floor_budget := 500 ## actions one floor may consume before the explorer gives up on it
var _rng: Rng
var _fs: Dictionary = {} ## floor_id -> {actions, done, blacklist, handled, searched}
var _nav_floor := ""
var _nav_target := Vector2i(-1, -1)
var _nav_map := PackedInt32Array()
var _branch_done: Dictionary = {}
var _npc_stage: Dictionary = {} ## "fid:nid" -> stage int
var _thread_choice: Dictionary = {}
var _retreating := false
var _contract_tried := false
var _given_up: Dictionary = {}
var _last_mask_turn := -999
var _stuck_pos := Vector2i(-1, -1)
var _stuck_waits := 0
var _thread_hops: Dictionary = {}
var _relic_worked_floor := ""
var _recent_positions: Array[Vector2i] = []
var _loop_floor := ""
var _oscillating_cooldown := 0


func _init(w: World, policy_name: String = "baseline") -> void:
	super._init(w)
	policy = policy_name
	_rng = Rng.new(Rng.derive(w.run_seed, "policy:" + policy_name))
	match policy:
		"aggressive":
			heal_mul = 5
			rest_below_pct = 40
			projectile_all = true
		"defensive":
			heal_mul = 2
			rest_below_pct = 95
			projectile_all = true
			approach_unaware = false
		"explorer":
			rest_below_pct = 80
			mask_play = true
		"preserver":
			heal_mul = 4
			rest_below_pct = 90
			false_light_vs_unique = false
		"specialist":
			projectile_all = true
			mask_play = true
		"narrative":
			rest_below_pct = 80
			mask_play = true


func step() -> bool:
	if policy == "random":
		return _random_step()
	return super.step()


# ------------------------------------------------------------------ hooks

func _fstate() -> Dictionary:
	var fid := world.floor_id
	if not _fs.has(fid):
		_fs[fid] = {"actions": 0, "done": false, "blacklist": {}, "handled": {}, "searched": 0}
	return _fs[fid]


func _is_spine() -> bool:
	return String(world.current_floor_def().get("region_kind", "spine")) == "spine"


func _may_descend() -> bool:
	match policy:
		"explorer":
			return bool(_fstate()["done"]) and _is_spine()
		"narrative":
			return bool(_fstate()["done"]) and _is_spine() and not _has_pending_thread_travel()
	return true


func _has_pending_thread_travel() -> bool:
	if world.turns >= 10000:
		return false
	for tid in world.active_thread_ids():
		if _given_up.has(tid):
			continue
		var tdef := world.db.get_def("threads", tid)
		var dest := _goal_floor(String(tdef["goal_kind"]), String(tdef["goal_ref"]))
		if dest != "" and dest != world.floor_id and (world.floors.has(dest) or _reachable_floor(dest)):
			if not _next_hop(world.floor_id, dest).is_empty():
				return true
	return false


func _find_relic() -> int:
	if not policy in ["explorer", "narrative", "specialist"]:
		return super._find_relic()
	var count := 0
	var second_idx := -1
	for i in world.player.inventory.size():
		var d := world.player.inventory[i].def(world.db)
		if String(d["kind"]) == "relic":
			count += 1
			if count >= 2:
				second_idx = i
				break
	return second_idx


func _relic_work_pre() -> int:
	if not policy in ["explorer", "narrative", "specialist"]:
		return -1
	if _relic_worked_floor == world.floor_id:
		return -1
	var p := world.player
	var hostiles := world.visible_hostiles()
	var active_work := {}
	for tid in world.active_thread_ids():
		var td := world.db.get_def("threads", tid)
		if String(td["goal_kind"]) == "work_relic":
			active_work[String(td["goal_ref"])] = true
	if hostiles.is_empty() and active_work.is_empty():
		return -1
	for i in p.inventory.size():
		var it := p.inventory[i]
		var d := it.def(world.db)
		if String(d["kind"]) != "relic":
			continue
		var sid := String(d["work_status"])
		if p.has_status(sid):
			continue
		var cost := int(d.get("work_cost_hp", 0))
		if p.hp <= cost + maxi(4, p.stat("max_hp") / 2):
			continue
		if not active_work.is_empty() and not active_work.has(it.template_id) and not active_work.has("any") and hostiles.is_empty():
			continue
		if world.player_work_relic(i):
			_relic_worked_floor = world.floor_id
			return 1
	return -1


func _policy_pre() -> int:
	if policy != "baseline" and policy != "random":
		var p := world.player
		if _loop_floor != world.floor_id:
			_loop_floor = world.floor_id
			_recent_positions.clear()
			_oscillating_cooldown = 0
		if _oscillating_cooldown > 0:
			_oscillating_cooldown -= 1
			var m := world.current_floor()
			var esc := m.exit_pos if _is_spine() else _branch_exit_pos(m)
			if esc.x >= 0:
				if p.pos == esc:
					if world.needs_gate_to_descend():
						return 1 if world.player_descend_gate(_gate_method()) else 0
					return 1 if world.player_stairs() else 0
				var r_esc := _walk_to(esc, false)
				if r_esc >= 0:
					return r_esc
		else:
			var adj_foe := false
			for d in Grid.DIRS_8:
				var a := world.current_floor().actor_at(p.pos + d)
				if a != null and a != p:
					adj_foe = true
					break
			if adj_foe:
				_recent_positions.clear()
			else:
				_recent_positions.append(p.pos)
				if _recent_positions.size() > 16:
					_recent_positions.pop_front()
				if _recent_positions.size() == 16:
					var hits := 0
					for rp in _recent_positions:
						if rp == p.pos:
							hits += 1
					if hits >= 6:
						_recent_positions.clear()
						_oscillating_cooldown = 16
	if mask_play:
		var mk := _mask_pre()
		if mk >= 0:
			return mk
	var rw := _relic_work_pre()
	if rw >= 0:
		return rw
	match policy:
		"defensive":
			return _defensive_pre()
		"narrative":
			return _narrative_pre()
		"preserver":
			return _preserver_pre()
	return -1


func _policy_goal() -> int:
	match policy:
		"explorer":
			return _explore_goal(true)
		"narrative":
			var g := _narrative_goal()
			if g >= 0:
				return g
			return _explore_goal(true)
		"specialist", "aggressive", "defensive", "preserver":
			return _site_goal()
	return -1


# ------------------------------------------------------------------ talents

func _learn_next_talent() -> bool:
	if policy != "specialist":
		return super._learn_next_talent()
	var p := world.player
	var sig := String(SIGNATURE_TREE.get(p.class_id, ""))
	var has_off_t1 := false
	for owned in p.talents:
		var otd := world.db.get_def("talents", String(owned))
		if int(otd["tier"]) == 1 and String(otd["kind"]) == "active" and not DEFENSIVE_EFFECTS.has(String(otd.get("effect", owned))):
			has_off_t1 = true
			break
	var best_id := ""
	var best_key := 1 << 30
	for tid in world.db.ids("talents"):
		var td := world.db.get_def("talents", tid)
		if String(td["class_id"]) != p.class_id or world.can_learn_talent(tid) != "":
			continue
		var eff := String(td.get("effect", tid))
		var is_sig := String(td["tree"]) == sig
		var is_act := String(td["kind"]) == "active"
		var is_off_t1 := int(td["tier"]) == 1 and is_act and not DEFENSIVE_EFFECTS.has(eff)
		var key := (0 if is_sig else 1000) + int(td["tier"]) * 10 + (0 if is_act else 1)
		# Guarantee one offensive T1 active early so specialist can actually fight.
		if not has_off_t1 and is_off_t1:
			key -= 2000
		if key < best_key:
			best_key = key
			best_id = tid
	return best_id != "" and world.player_learn_talent(best_id)


func _kit_talent(foe: Actor, defensive: bool) -> bool:
	var p := world.player
	var dist := Grid.chebyshev(p.pos, foe.pos)
	var cands: Array[String] = []
	for tid in p.talents:
		var td := world.db.get_def("talents", String(tid))
		if String(td["kind"]) != "active":
			continue
		var eff := String(td.get("effect", tid))
		if DEFENSIVE_EFFECTS.has(eff) != defensive:
			continue
		# Avoid recasting active stance buffs that are already running.
		if eff in ["iron_posture", "shield_brace", "threshold_hold", "unbroken_wall"] and p.has_status("braced"):
			continue
		if eff in ["fade_to_ash", "backstep"] and p.has_status("veiled"):
			continue
		cands.append(String(tid))
	cands.sort_custom(func(a: String, b: String) -> bool:
		var ta := int(world.db.get_def("talents", a)["tier"])
		var tb := int(world.db.get_def("talents", b)["tier"])
		return ta > tb if ta != tb else a < b)
	for tid in cands:
		if not _can_use_talent(tid):
			continue
		var td := world.db.get_def("talents", tid)
		var rng_max := int(td.get("range", 0))
		var targeting := String(td.get("targeting", "enemy"))
		if rng_max == 0 and not defensive and dist > 1:
			continue
		if rng_max > 0 and dist > rng_max:
			continue
		var eff := String(td.get("effect", tid))
		if eff == "veil_step":
			var bpos := _find_blink_tile(foe, rng_max)
			if bpos.x >= 0 and world.player_use_talent(tid, bpos):
				return true
			continue
		var tgt_pos := Vector2i(-1, -1) if targeting == "self" else foe.pos
		if world.player_use_talent(tid, tgt_pos):
			return true
	return false


func _try_combat_talent(foe: Actor) -> bool:
	if policy != "specialist":
		return super._try_combat_talent(foe)
	var p := world.player
	if (p.has_status("isolation") or p.has_status("perception_fog") or p.has_status("bleeding") or p.has_status("entangled")):
		for ct in ["unwork_chains", "chain_reversal", "break_the_chain"]:
			if _can_use_talent(ct) and world.player_use_talent(ct):
				return true
	if p.hp * 2 < p.stat("max_hp") and _kit_talent(foe, true):
		return true
	if _kit_talent(foe, false):
		return true
	return super._try_combat_talent(foe)


func _try_ranged_talent(foe: Actor) -> bool:
	if policy != "specialist":
		return super._try_ranged_talent(foe)
	if _kit_talent(foe, false):
		return true
	return super._try_ranged_talent(foe)


# ------------------------------------------------------------------ masks

## Occultist Mask discipline: Bare Face between fights (it cools risk and keeps
## natural regeneration), Eris when healthy and fighting, Nyx when hurt, and back
## to Bare Face before a seizure would land.
func _mask_pre() -> int:
	var p := world.player
	if not p.has_trait("mask_stances"):
		return -1
	var near := world.nearest_visible_hostile(7)
	var risk_max := World.MASK_RISK_MAX + 2 * p.talent_rank("crowned_frequency")
	if p.mask != "bare_face" and p.mask_risk >= risk_max - 2:
		world._tel("mask", "pre_seizure_drop")
		_last_mask_turn = world.turns
		return 1 if world.player_switch_mask("bare_face") else 0
	if world.turns - _last_mask_turn < 3:
		return -1
	if near == null or not near.awake:
		if p.mask != "bare_face" and (p.mask == "eris" or p.mask_risk > 2 or p.hp < p.stat("max_hp")):
			world._tel("mask", "cool")
			_last_mask_turn = world.turns
			return 1 if world.player_switch_mask("bare_face") else 0
		return -1
	if p.mask == "bare_face" and p.mask_risk <= 2 and Grid.chebyshev(p.pos, near.pos) <= 6:
		var want := "nyx" if p.hp * 2 < p.stat("max_hp") else "eris"
		world._tel("mask", "don:" + want)
		_last_mask_turn = world.turns
		return 1 if world.player_switch_mask(want) else 0
	return -1


# ------------------------------------------------------------------ defensive / preserver

func _defensive_pre() -> int:
	var p := world.player
	var m := world.current_floor()
	var hostiles := world.visible_hostiles()
	if p.hp * 100 >= p.stat("max_hp") * 35 or hostiles.is_empty() or _find_consumable("heal") >= 0:
		return -1
	var nearest := 99
	for h in hostiles:
		nearest = mini(nearest, Grid.chebyshev(h.pos, p.pos))
	if nearest < 3:
		return -1 # too close to run; fight
	var back := Vector2i(-1, -1)
	if _is_spine() and world.depth > 1:
		back = m.up_pos
	elif not _is_spine():
		back = _portal_pos_to(m, String(world.current_floor_def().get("parent", "")))
	if back.x < 0:
		return -1
	if p.pos == back:
		world._tel("retreat", "taken")
		return 1 if world.player_stairs() else 0
	var s := _step_toward(m, back)
	if s != p.pos:
		return 1 if world.player_move(s - p.pos) else 0
	return -1


func _preserver_pre() -> int:
	# Prefer resting to potions: step out of the potion threshold by resting early when safe.
	var p := world.player
	if world.visible_hostiles().is_empty() and p.hp * 100 < p.stat("max_hp") * 60 and world.can_rest():
		return 1 if world.player_rest(50) > 0 else 0
	return -1


# ------------------------------------------------------------------ navigation

func _step_toward(m: FloorMap, goal: Vector2i) -> Vector2i:
	var d := Pathing.distance_map(m, goal)
	return Pathing.step_down(m, d, world.player.pos, func(q: Vector2i) -> bool: return m.actor_at(q) != null)


func _portal_pos_to(m: FloorMap, target_floor: String) -> Vector2i:
	for pt in m.portals:
		if String(pt.get("target", "")) == target_floor:
			return Vector2i(int(pt["x"]), int(pt["y"]))
	return Vector2i(-1, -1)


## Walks one step toward `goal`, reusing a cached distance map while the goal
## is unchanged. Returns 1 (moved), 0 (move refused), or -1 (arrived/unreachable).
func _walk_to(goal: Vector2i, known_only: bool = true) -> int:
	var m := world.current_floor()
	var p := world.player
	if p.pos == goal:
		return -1
	if p.has_status("pinned"):
		return 1 if world.player_wait() else 0
	if _nav_floor != world.floor_id or _nav_target != goal or _nav_map.is_empty():
		_nav_map = Pathing.distance_map(m, goal, known_only)
		_nav_target = goal
		_nav_floor = world.floor_id
	if _nav_map[m.idx(p.pos)] == Pathing.UNREACHED:
		return -1
	var s := Pathing.step_down(m, _nav_map, p.pos, func(q: Vector2i) -> bool: return m.actor_at(q) != null)
	if s == p.pos:
		if p.pos == _stuck_pos:
			_stuck_waits += 1
		else:
			_stuck_pos = p.pos
			_stuck_waits = 1
		if _stuck_waits >= 4:
			_stuck_waits = 0
			return -1
		# Blocked by an actor in a corridor: wait a turn rather than loop.
		return 1 if world.player_wait() else 0
	_stuck_waits = 0
	return 1 if world.player_move(s - p.pos) else 0


func _nearest_frontier(m: FloorMap, blacklist: Dictionary) -> Vector2i:
	var p := world.player
	var dist := Pathing.distance_map(m, p.pos, true)
	var best := Vector2i(-1, -1)
	var best_d := 1 << 30
	for y in range(1, m.height - 1):
		for x in range(1, m.width - 1):
			var q := Vector2i(x, y)
			var dq := dist[m.idx(q)]
			if dq < 0 or dq >= best_d or blacklist.has(q) or not m.is_walkable(q):
				continue
			for dir in Grid.DIRS_8:
				if not m.is_explored(q + dir):
					best = q
					best_d = dq
					break
	return best


func _nearest_item(m: FloorMap, blacklist: Dictionary) -> Vector2i:
	var p := world.player
	var best := Vector2i(-1, -1)
	var best_d := 1 << 30
	for it in m.items:
		if blacklist.has(it.pos) or not m.is_explored(it.pos) or not world._can_carry(p, it):
			continue
		var d := Grid.chebyshev(p.pos, it.pos)
		if d < best_d:
			best_d = d
			best = it.pos
	return best


## A cached explore target stays live while it still has something to offer.
func _target_live(m: FloorMap, q: Vector2i, st: Dictionary) -> bool:
	if (st["blacklist"] as Dictionary).has(q) or world.player.pos == q:
		return false
	for it in m.items:
		if it.pos == q:
			return true
	if (st["handled"] as Dictionary).has(q):
		return false
	for dir in Grid.DIRS_8:
		if not m.is_explored(q + dir):
			return true
	var f := m.revealed_feature_at(q)
	return not f.is_empty() and Ecology.is_interactive(f)


func _feature_of_interest(m: FloorMap, handled: Dictionary) -> Dictionary:
	var p := world.player
	var best := {}
	var best_d := 1 << 30
	for f in m.features:
		if not bool(f.get("revealed", false)) or not Ecology.is_interactive(f):
			continue
		var k := String(f["kind"])
		if k == "secret_door" or handled.has(Vector2i(int(f["x"]), int(f["y"]))):
			continue
		if k == "npc" and policy != "narrative":
			continue
		var d := Grid.chebyshev(p.pos, Vector2i(int(f["x"]), int(f["y"])))
		if d < best_d:
			best_d = d
			best = f
	return best


## Interacts with whatever site the player stands on that the base bot left alone.
func _site_goal() -> int:
	var m := world.current_floor()
	var p := world.player
	var f := m.revealed_feature_at(p.pos)
	if f.is_empty() or not Ecology.is_interactive(f):
		return -1
	var st := _fstate()
	if (st["handled"] as Dictionary).has(p.pos):
		return -1
	(st["handled"] as Dictionary)[p.pos] = true
	var k := String(f["kind"])
	var healthy := p.hp * 100 >= p.stat("max_hp") * 70
	match k:
		"contract_lectern":
			if world.contract == "" and not _contract_tried and policy in ["explorer", "narrative", "specialist"]:
				_contract_tried = true
				return 1 if world.player_interact(p.pos, "sign:" + String(_rng.pick(CONTRACT_IDS))) else 0
		"altar":
			if healthy and p.hp > 8 and policy != "preserver":
				return 1 if world.player_interact(p.pos, "tithe") else 0
		"ritual_circle":
			if world.contract != "" and p.hp > 6:
				return 1 if world.player_interact(p.pos, "attest") else 0
			if healthy:
				return 1 if world.player_interact(p.pos, "inscribe") else 0
		"merchant":
			var stock: Array = f.get("stock", [])
			for i in stock.size():
				if not bool(stock[i].get("sold", false)):
					var mode := "blood" if p.hp > int(stock[i].get("price_hp", 5)) + p.stat("max_hp") / 2 else "barter"
					return 1 if world.player_interact(p.pos, "buy:%d:%s" % [i, mode]) else 0
		"challenge":
			if healthy and p.level >= 2 * world.depth - 1:
				return 1 if world.player_interact(p.pos, "") else 0
		"vault_gate":
			if healthy and p.hp > 12 and policy == "explorer":
				return 1 if world.player_interact(p.pos, "force") else 0
	return -1


# ------------------------------------------------------------------ explorer

func _explore_goal(allow_branches: bool) -> int:
	var m := world.current_floor()
	var p := world.player
	var st := _fstate()
	st["actions"] = int(st["actions"]) + 1
	var spine := _is_spine()
	if world.turns >= 10000:
		allow_branches = false
		st["done"] = true
	var over_budget := int(st["actions"]) > floor_budget
	var bl: Dictionary = st["blacklist"]
	var site := _site_goal()
	if site >= 0:
		return site
	if not over_budget and not bool(st["done"]):
		var tgt: Vector2i = st.get("tgt", Vector2i(-1, -1))
		if tgt.x >= 0 and not _target_live(m, tgt, st):
			tgt = Vector2i(-1, -1)
		if tgt.x < 0:
			tgt = _nearest_item(m, bl)
			if tgt.x < 0:
				var f := _feature_of_interest(m, st["handled"])
				if not f.is_empty():
					tgt = Vector2i(int(f["x"]), int(f["y"]))
			if tgt.x < 0:
				tgt = _nearest_frontier(m, bl)
			st["tgt"] = tgt
		if tgt.x >= 0:
			var r := _walk_to(tgt)
			if r >= 0:
				return r
			bl[tgt] = true
			(st["handled"] as Dictionary)[tgt] = true
			st["tgt"] = Vector2i(-1, -1)
			return _explore_goal(allow_branches) if int(st["actions"]) < floor_budget else -1
		# Frontier exhausted: search a few room centres for hidden things.
		if int(st["searched"]) < 3 and not m.rooms.is_empty():
			var room: Rect2i = m.rooms[(int(st["searched"]) * 3 + 1) % m.rooms.size()]
			var c := room.position + room.size / 2
			if p.pos != c and m.is_walkable(c):
				var r2 := _walk_to(c)
				if r2 >= 0:
					return r2
			st["searched"] = int(st["searched"]) + 1
			world._tel("explore", "search_room")
			return 1 if world.player_search() else 0
	st["done"] = true
	if allow_branches and spine:
		for pt in m.portals:
			var tid := String(pt.get("target", ""))
			if String(pt.get("kind", "")) != "branch_in" or _branch_done.has(tid):
				continue
			if int(world.db.floor_def(tid).get("depth", world.depth)) > world.depth:
				continue
			var ppos := Vector2i(int(pt["x"]), int(pt["y"]))
			if p.pos == ppos:
				_branch_done[tid] = "entered"
				world._tel("branch", "enter:" + tid)
				return 1 if world.player_stairs() else 0
			var r3 := _walk_to(ppos, false)
			if r3 >= 0:
				return r3
			_branch_done[tid] = "unreachable"
	if not spine:
		var back := _branch_exit_pos(m)
		if back.x >= 0:
			if p.pos == back:
				world._tel("branch", "leave:" + world.floor_id)
				return 1 if world.player_stairs() else 0
			var r4 := _walk_to(back, false)
			if r4 >= 0:
				return r4
			if m.exit_pos.x >= 0 and p.pos != m.exit_pos:
				var r5 := _walk_to(m.exit_pos, false)
				if r5 >= 0:
					return r5
	return -1


func _branch_exit_pos(m: FloorMap) -> Vector2i:
	var back := _portal_pos_to(m, String(world.current_floor_def().get("parent", "")))
	if back.x < 0:
		for pt in m.portals:
			if String(pt.get("kind", "")) == "branch_out":
				return Vector2i(int(pt["x"]), int(pt["y"]))
	if back.x < 0 and m.up_pos.x >= 0:
		return m.up_pos
	return back


# ------------------------------------------------------------------ narrative

func _narrative_pre() -> int:
	var m := world.current_floor()
	var p := world.player
	if not world.visible_hostiles().is_empty():
		return -1
	var f := {}
	for q in Grid.DIRS_8 + [Vector2i.ZERO]:
		var cand := m.revealed_feature_at(p.pos + q)
		if not cand.is_empty() and String(cand["kind"]) == "npc":
			f = cand
			break
	if f.is_empty():
		return -1
	return _npc_session(f)


## One action per call; the stage counter makes each NPC a short deterministic script.
func _npc_session(f: Dictionary) -> int:
	var p := world.player
	var pos := Vector2i(int(f["x"]), int(f["y"]))
	var nid := String(f.get("sub", ""))
	var key := world.floor_id + ":" + nid
	var stage := int(_npc_stage.get(key, 0))
	if not world.db.has("npcs", nid) or stage >= 6:
		return -1
	_npc_stage[key] = stage + 1
	match stage:
		0:
			return 1 if world.player_interact(pos, "talk") else 0
		1:
			# Threads this person offers: take them all (the bot is the engagement control).
			for tid in Threads.matching_threads_for_npc(world.threads_state, world.db, nid):
				if not Threads.is_known(world.threads_state, tid) and not _thread_choice.has(tid):
					_thread_choice[tid] = "accepted"
					_npc_stage[key] = 1
					return 1 if world.player_interact(pos, "thread_accept:" + tid) else 0
			return -1 if false else _npc_session(f)
		2:
			# Settle known threads by sacrifice when the goal is far from this floor and health allows.
			for tid in Threads.matching_threads_for_npc(world.threads_state, world.db, nid, true):
				if world.player.hp > 10 and String(world.db.get_def("threads", tid)["goal_kind"]) == "sacrifice_hp":
					_thread_choice[tid] = "sacrificed"
					return 1 if world.player_interact(pos, "thread_resolve:%s:sacrifice" % tid) else 0
			return _npc_session(f)
		3:
			if bool(f.get("used", false)) or world.npc_standing_of(nid) <= -2:
				return _npc_session(f)
			return 1 if world.player_interact(pos, "service") else 0
		4:
			if not world.faction_flags.has(String(world.db.get_def("npcs", nid)["faction"])) and p.hp > 3:
				return 1 if world.player_interact(pos, "pledge") else 0
			return _npc_session(f)
	return -1


## Cross-floor goals from active threads. Returns -1 when there is nothing to chase.
func _narrative_goal() -> int:
	var p := world.player
	var m := world.current_floor()
	# Relic goals: do them when a relic is in the pack.
	for tid in world.active_thread_ids():
		var tdef := world.db.get_def("threads", tid)
		var gk := String(tdef["goal_kind"])
		var gref := String(tdef["goal_ref"])
		if _given_up.has(tid):
			continue
		if gk == "work_relic" or gk == "transmute_relic":
			for i in p.inventory.size():
				if p.inventory[i].template_id == gref or (gref == "any" and String(p.inventory[i].def(world.db)["kind"]) == "relic"):
					return 1 if (world.player_work_relic(i) if gk == "work_relic" else world.player_transmute_relic(i)) else 0
		var dest := _goal_floor(gk, gref)
		if dest == "" or not world.floors.has(dest) and not _reachable_floor(dest):
			continue
		if dest == world.floor_id:
			if gk == "visit_floor":
				continue
			if bool(_fstate()["done"]):
				_given_up[tid] = true # fully explored and the goal never landed: stop chasing it
				world._tel("narrative", "given_up:" + tid)
				continue
			return -1 # explore here (the kill/talk will land as the floor is cleared)
		var hop := _next_hop(world.floor_id, dest)
		if hop.is_empty():
			continue
		if world.turns >= 10000 or int(_thread_hops.get(tid, 0)) >= 10:
			_given_up[tid] = true
			world._tel("narrative", "given_up:" + tid)
			continue
		var tpos := Vector2i(int(hop["x"]), int(hop["y"]))
		if p.pos == tpos:
			_thread_hops[tid] = int(_thread_hops.get(tid, 0)) + 1
			world._tel("narrative", "travel:" + String(hop.get("kind", "")))
			if world.needs_gate_to_descend():
				return 1 if world.player_descend_gate(_gate_method()) else 0
			return 1 if world.player_stairs() else 0
		var r := _walk_to(tpos, false)
		if r >= 0:
			return r
		_given_up[tid] = true
		world._tel("narrative", "given_up:" + tid)
	return -1


func _goal_floor(goal_kind: String, goal_ref: String) -> String:
	if goal_kind == "visit_floor":
		return goal_ref if world.db.has("floors", goal_ref) else ""
	if goal_kind == "kill_monster":
		# Bosses and guardians are certain; spawn tables are only a chance.
		for fid in world.db.all_floor_ids():
			var fd := world.db.floor_def(fid)
			if String(fd.get("boss", "")) == goal_ref or String(fd.get("guardian", "")) == goal_ref:
				return fid
		for fid in world.db.all_floor_ids():
			for e in world.db.floor_def(fid).get("monster_table", []):
				if String(e.get("id", "")) == goal_ref:
					return fid
	return ""


## Floors adjacent to `fid` in the travel graph (spine stairs, portals, atlas edges).
func _neighbors(fid: String) -> Array[String]:
	var out: Array[String] = []
	var fd := world.db.floor_def(fid)
	var kind := String(fd.get("region_kind", "spine"))
	var d := int(fd["depth"])
	if kind == "spine":
		if d > 1:
			out.append(world.db.spine_floor_id(d - 1))
		if d < world.db.max_depth():
			out.append(world.db.spine_floor_id(d + 1))
	elif fd.has("parent"):
		out.append(String(fd["parent"]))
	for e in world.atlas.get(fid, []):
		var t := String(e["target"])
		if not out.has(t):
			out.append(t)
	return out


func _reachable_floor(dest: String) -> bool:
	return world.atlas.has(dest)


func _next_hop(from_id: String, dest: String) -> Dictionary:
	# BFS over the floor graph; the first edge becomes a tile on the current map.
	var prev := {from_id: ""}
	var q: Array[String] = [from_id]
	var head := 0
	while head < q.size():
		var cur := q[head]
		head += 1
		if cur == dest:
			break
		for n in _neighbors(cur):
			if not prev.has(n) and world.atlas.has(n):
				prev[n] = cur
				q.append(n)
	if not prev.has(dest):
		return {}
	var step := dest
	while String(prev[step]) != from_id and String(prev[step]) != "":
		step = String(prev[step])
	var m := world.current_floor()
	var pp := _portal_pos_to(m, step)
	if pp.x >= 0:
		return {"x": pp.x, "y": pp.y, "kind": "portal"}
	var cur_d := world.depth
	var step_d := int(world.db.floor_def(step)["depth"])
	if step_d > cur_d and m.down_pos.x >= 0:
		return {"x": m.down_pos.x, "y": m.down_pos.y, "kind": "down"}
	if step_d < cur_d and m.up_pos.x >= 0:
		return {"x": m.up_pos.x, "y": m.up_pos.y, "kind": "up"}
	return {}


# ------------------------------------------------------------------ random control

func _random_step() -> bool:
	if world.state != World.State.PLAYING:
		return false
	var p := world.player
	var roll := _rng.range_i(0, 99)
	if p.stat_points > 0 and roll < 30:
		return world.player_spend_stat(String(_rng.pick(ContentSchema.ATTRIBUTES)))
	if p.talent_points > 0 and roll < 30:
		var ids := world.db.ids("talents")
		return world.player_learn_talent(String(_rng.pick(ids)))
	if world.needs_gate_to_descend() and world.current_floor().get_tile(p.pos) in [Tiles.STAIRS_DOWN, Tiles.BRANCH_IN]:
		return world.player_descend_gate(String(_rng.pick(World.GATE_METHODS)))
	if roll < 62:
		return world.player_move(Grid.DIRS_8[_rng.range_i(0, 7)])
	if roll < 70:
		return world.player_wait()
	if roll < 76:
		return world.player_pickup()
	if roll < 83 and not p.inventory.is_empty():
		return world.player_use(_rng.range_i(0, p.inventory.size() - 1))
	if roll < 88:
		return world.player_stairs()
	if roll < 92:
		return world.player_search()
	if roll < 96 and not p.talents.is_empty():
		var tid := String(_rng.pick(p.talents.keys()))
		return world.player_use_talent(tid, world.nearest_visible_hostile(8).pos if world.nearest_visible_hostile(8) != null else Vector2i(-1, -1))
	var f := world.current_floor().revealed_feature_at(p.pos)
	if not f.is_empty() and Ecology.is_interactive(f):
		return world.player_interact(p.pos, "")
	return world.player_wait()
