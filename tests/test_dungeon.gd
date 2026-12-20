extends TestCase

const SEEDS_PER_FLOOR := 150


func _signature(m: FloorMap) -> String:
	return Marshalls.raw_to_base64(m.tiles) + JSON.stringify(m.spawns)


func test_generation_is_deterministic() -> void:
	var fd := db().floor_for_depth(1)
	for s in [1, 99, 123456789]:
		eq(_signature(DungeonGen.generate(fd, s)), _signature(DungeonGen.generate(fd, s)), "seed %d repeatable" % s)
	ok(_signature(DungeonGen.generate(fd, 1)) != _signature(DungeonGen.generate(fd, 2)), "different seeds differ")


func test_world_floors_are_deterministic_per_run_seed() -> void:
	var a := World.new_run(db(), 777, "human", "assassin", "A")
	var b := World.new_run(db(), 777, "human", "assassin", "B")
	eq(Marshalls.raw_to_base64(a.current_floor().tiles), Marshalls.raw_to_base64(b.current_floor().tiles), "same run seed, same floor")
	eq(a.player.pos, b.player.pos, "same start")


## Every walkable tile is reachable from the start; the exit is reachable.
func test_connectivity_and_spawns_across_many_seeds() -> void:
	for depth in range(1, db().max_depth() + 1):
		var fd := db().floor_for_depth(depth)
		for s in SEEDS_PER_FLOOR:
			var seed_value := Rng.derive(s, "dungeon-test:%d" % depth)
			var m := DungeonGen.generate(fd, seed_value)
			var problem := _check_floor(m, fd)
			if problem != "":
				fail("depth %d seed %d: %s" % [depth, seed_value, problem])
				return
	ok(true, "all seeds valid")


func _check_floor(m: FloorMap, fd: Dictionary) -> String:
	if m.get_tile(m.up_pos) != Tiles.STAIRS_UP:
		return "start is not on up stairs"
	var dist := Pathing.distance_map(m, m.up_pos)
	for y in m.height:
		for x in m.width:
			var p := Vector2i(x, y)
			if (x == 0 or y == 0 or x == m.width - 1 or y == m.height - 1) and m.get_tile(p) != Tiles.WALL:
				return "border breach at %s" % p
			if m.is_walkable(p) and dist[m.idx(p)] < 0:
				return "unreachable walkable tile %s" % p
	if fd["exit"] == "stairs":
		if m.get_tile(m.down_pos) != Tiles.STAIRS_DOWN or dist[m.idx(m.down_pos)] <= 0:
			return "down stairs missing or unreachable"
	else:
		if m.get_tile(m.exit_pos) != Tiles.DOOR_SEALED:
			return "sealed door missing"
		var reachable_side := false
		for d in Grid.DIRS_8:
			if dist[m.idx(m.exit_pos + d)] >= 0:
				reachable_side = true
		if not reachable_side:
			return "door unreachable"
	var seen := {}
	var guardians := 0
	var monsters := 0
	for s in m.spawns:
		var p: Vector2i = s["pos"]
		if m.get_tile(p) != Tiles.FLOOR:
			return "spawn on non-floor tile %s (%s)" % [p, s["id"]]
		if seen.has(p):
			return "two spawns share %s" % p
		seen[p] = true
		if s["kind"] == "monster":
			monsters += 1
			if s.get("guardian", false):
				guardians += 1
				if Grid.chebyshev(p, m.exit_pos) != 1:
					return "guardian not beside the door"
			elif m.rooms[0].has_point(p):
				return "monster in the starting room at %s" % p
			if not db().has("monsters", s["id"]):
				return "unknown monster %s" % s["id"]
		elif not db().has("items", s["id"]):
			return "unknown item %s" % s["id"]
	if fd["exit"] == "sealed_door" and guardians != 1:
		return "expected one guardian, got %d" % guardians
	if monsters < int(fd["monsters_min"]) / 2:
		return "too few monsters placed (%d)" % monsters
	return ""


func test_elite_distribution_ramps_with_depth() -> void:
	# Difficulty pass: 1 elite at D2-D3, 2 at D4-D6, 3 at D7 (Exile, no delta).
	for depth_pair in [[2, 1], [3, 1], [4, 2], [6, 2], [7, 3]]:
		var fd := db().floor_for_depth(int(depth_pair[0]))
		var m := DungeonGen.generate(fd, 4242)
		var elites := 0
		for s in m.spawns:
			if s.has("elite"):
				elites += 1
		eq(elites, int(depth_pair[1]), "depth %d has %d elites" % [int(depth_pair[0]), int(depth_pair[1])])


func test_squad_composition_generation_with_roles() -> void:
	# World passes its role map into generation; depth>=3 grouped spawns
	# must generate without errors and keep spawn counts in range.
	var w := World.new_run(db(), 777, "human", "assassin", "A")
	var roles := w._monster_roles()
	ok(not roles.is_empty(), "world derives a monster role map")
	for depth in [3, 5, 7]:
		var fd := db().floor_for_depth(depth)
		for s in [1, 2, 3]:
			var m := DungeonGen.generate(fd, Rng.derive(s, "squad:%d" % depth), [], roles)
			var monsters := 0
			var seen := {}
			var clash := false
			for sp in m.spawns:
				if sp["kind"] == "monster":
					monsters += 1
					if seen.has(sp["pos"]):
						clash = true
					seen[sp["pos"]] = true
			ok(not clash, "depth %d seed %d: squad spawns never share a tile" % [depth, s])
			ok(monsters >= int(fd["monsters_min"]) / 2, "depth %d seed %d: squad generation keeps counts" % [depth, s])


func test_player_starts_beside_up_stairs() -> void:
	var w := World.new_run(db(), 777, "human", "assassin", "A")
	var m := w.current_floor()
	ok(w.player.pos != m.up_pos, "player does not hide up stairs at spawn")
	ok(Grid.is_adjacent(w.player.pos, m.up_pos), "player starts beside up stairs")
	ok(m.is_walkable(w.player.pos), "player starts on walkable tile")


func test_depth1_traps_revealed_and_deeper_traps_hidden() -> void:
	for depth in range(1, db().max_depth() + 1):
		var fd := db().floor_for_depth(depth)
		for s in 12:
			var m := DungeonGen.generate(fd, Rng.derive(s, "trap-reveal:%d" % depth))
			for f in m.features:
				var fkind := String(f.get("kind", ""))
				if fkind == "trap":
					eq(bool(f.get("revealed", false)), depth == 1, "depth %d seed %d trap reveal flag" % [depth, s])
				elif fkind == "secret_door":
					ok(not bool(f.get("revealed", false)), "depth %d seed %d secret door stays hidden" % [depth, s])


func test_loot_raffle_favors_deeper_rooms_deterministically() -> void:
	var fd := db().floor_for_depth(2)
	var det_a := DungeonGen.generate(fd, 8881)
	var det_b := DungeonGen.generate(fd, 8881)
	eq(JSON.stringify(det_a.spawns), JSON.stringify(det_b.spawns), "loot raffle is deterministic")
	var total_items := 0
	var start_room_items := 0
	var sum_item_dist := 0.0
	var sum_room_dist := 0.0
	var room_count := 0
	for s in 80:
		var m := DungeonGen.generate(fd, Rng.derive(s, "loot-raffle:2"))
		var dist := Pathing.distance_map(m, m.up_pos)
		var count_here := 0
		for sp in m.spawns:
			if sp["kind"] == "item":
				count_here += 1
				total_items += 1
				var p: Vector2i = sp["pos"]
				if m.rooms[0].has_point(p):
					start_room_items += 1
				sum_item_dist += float(maxi(0, dist[m.idx(p)]))
		ok(count_here <= int(fd["items_max"]), "seed %d item count stays <= items_max" % s)
		for r in m.rooms:
			var c := Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
			sum_room_dist += float(maxi(0, dist[m.idx(c)]))
			room_count += 1
	ok(total_items > 0, "generated items across 80 seeds")
	var start_share := float(start_room_items) / float(total_items)
	var mean_item_d := sum_item_dist / float(total_items)
	var mean_room_d := sum_room_dist / float(room_count)
	ok(start_share < 0.15, "start room loot share %.3f < 0.15" % start_share)
	ok(mean_item_d > mean_room_d, "mean item distance %.2f > uniform room mean %.2f" % [mean_item_d, mean_room_d])
