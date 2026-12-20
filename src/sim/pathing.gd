class_name Pathing
extends RefCounted
## Breadth-first distance maps over the 8-connected grid. One map toward the
## player serves every monster in a turn, so chasing costs one flood fill per
## player action regardless of monster count.

const UNREACHED := -1
## Highest cost of one step (`1` base + up to 7 penalty); the bucket queue in
## `weighted_distance_map` needs it to bound its ring buffer.
const MAX_EDGE_COST := 8


## Distance (in steps) from every tile to `goal`. When `known_only` is true,
## only explored tiles are crossed (used for tap-to-travel, so the player's
## route never reveals the unexplored map). Tiles in `avoid` are never entered,
## but the goal itself is always a source.
static func distance_map(map: FloorMap, goal: Vector2i, known_only: bool = false, avoid: Dictionary = {}) -> PackedInt32Array:
	var dist := PackedInt32Array()
	dist.resize(map.width * map.height)
	dist.fill(UNREACHED)
	if not map.in_bounds(goal):
		return dist
	dist[map.idx(goal)] = 0
	var frontier: Array[Vector2i] = [goal]
	var head := 0
	while head < frontier.size():
		var cur := frontier[head]
		head += 1
		var cd := dist[map.idx(cur)]
		for d in Grid.DIRS_8:
			var n := cur + d
			if not map.in_bounds(n) or dist[map.idx(n)] != UNREACHED:
				continue
			if known_only and not map.is_explored(n):
				continue
			if not avoid.is_empty() and avoid.has(n):
				continue
			# Steps are symmetric, so "can step n -> cur" equals "cur -> n".
			if not map.can_step(cur, n):
				continue
			dist[map.idx(n)] = cd + 1
			frontier.append(n)
	return dist


## Weighted Dijkstra distance map from `goal` (T2.1). Entering tile `p` costs
## `1 + cost_fn.call(p)`; a penalty of `-1` means this actor never enters `p`
## (out of bounds for the search, occupied, or forbidden). Penalties are
## clamped to `0..7`, so one edge costs at most `MAX_EDGE_COST`, which is what
## the bucket queue below relies on. When `parents` is supplied it is filled
## with `tile -> predecessor`, giving the first step of the cheapest route.
## Deterministic: neighbours are relaxed in `Grid.DIRS_8` order and equal
## costs keep the first tile written.
static func weighted_distance_map(map: FloorMap, goal: Vector2i, cost_fn: Callable, parents: Dictionary = {}) -> PackedInt32Array:
	var dist := PackedInt32Array()
	dist.resize(map.width * map.height)
	dist.fill(UNREACHED)
	parents.clear()
	if not map.in_bounds(goal):
		return dist
	var buckets: Array = []
	for _i in MAX_EDGE_COST + 1:
		buckets.append([])
	dist[map.idx(goal)] = 0
	buckets[0].append(goal)
	var pending := 1
	var level := 0
	var ceiling := map.width * map.height * MAX_EDGE_COST
	var ring := MAX_EDGE_COST + 1
	while pending > 0 and level <= ceiling:
		var bucket: Array = buckets[level % ring]
		for cur in bucket:
			pending -= 1
			var c: Vector2i = cur
			var ci := map.idx(c)
			if dist[ci] != level:
				continue # stale entry: a cheaper route was already found
			for d in Grid.DIRS_8:
				var n: Vector2i = c + d
				if not map.in_bounds(n) or not map.can_step(c, n):
					continue
				var pen := int(cost_fn.call(n))
				if pen < 0:
					continue
				var nd: int = level + 1 + clampi(pen, 0, MAX_EDGE_COST - 1)
				var ni := map.idx(n)
				if dist[ni] != UNREACHED and dist[ni] <= nd:
					continue
				dist[ni] = nd
				parents[n] = c
				buckets[nd % ring].append(n)
				pending += 1
		bucket.clear()
		level += 1
	return dist


## Bounded local weighted Dijkstra over the square `[goal - radius .. goal + radius]`.
## Returns a flat `(2*radius + 1)^2` PackedInt32Array indexed by
## `(p.y - origin_y) * side + (p.x - origin_x)` where `origin = goal - Vector2i(radius, radius)`.
## Matches `weighted_distance_map` edge costs and `Grid.DIRS_8` tie-breaking with
## far smaller allocations when only a small neighbourhood is queried (e.g. AI flee).
static func local_weighted_distance_map(map: FloorMap, goal: Vector2i, radius: int, cost_fn: Callable, parents: Dictionary = {}) -> PackedInt32Array:
	var side := radius * 2 + 1
	var dist := PackedInt32Array()
	dist.resize(side * side)
	dist.fill(UNREACHED)
	parents.clear()
	if not map.in_bounds(goal) or radius < 0:
		return dist
	var ox := goal.x - radius
	var oy := goal.y - radius
	var ring := MAX_EDGE_COST + 1
	var buckets: Array = []
	for _i in ring:
		buckets.append([])
	dist[radius * side + radius] = 0
	buckets[0].append(goal)
	var pending := 1
	var level := 0
	var ceiling := side * side * MAX_EDGE_COST
	while pending > 0 and level <= ceiling:
		var bucket: Array = buckets[level % ring]
		for cur in bucket:
			pending -= 1
			var c: Vector2i = cur
			var ci := (c.y - oy) * side + (c.x - ox)
			if dist[ci] != level:
				continue
			for d in Grid.DIRS_8:
				var n: Vector2i = c + d
				var lx := n.x - ox
				var ly := n.y - oy
				if lx < 0 or ly < 0 or lx >= side or ly >= side:
					continue
				if not map.in_bounds(n) or not map.can_step(c, n):
					continue
				var pen := int(cost_fn.call(n))
				if pen < 0:
					continue
				var nd: int = level + 1 + clampi(pen, 0, MAX_EDGE_COST - 1)
				var ni := ly * side + lx
				if dist[ni] != UNREACHED and dist[ni] <= nd:
					continue
				dist[ni] = nd
				parents[n] = c
				buckets[nd % ring].append(n)
				pending += 1
		bucket.clear()
		level += 1
	return dist


## Best neighbouring step from `from` that lowers the distance. Tiles for
## which `blocked.call(pos)` is true are skipped (occupied tiles). Returns
## `from` when no step improves.
static func step_down(map: FloorMap, dist: PackedInt32Array, from: Vector2i, blocked: Callable) -> Vector2i:
	var best := from
	var best_d := dist[map.idx(from)] if map.in_bounds(from) else UNREACHED
	if best_d == UNREACHED:
		best_d = 1 << 30
	for d in Grid.DIRS_8:
		var n := from + d
		if not map.in_bounds(n):
			continue
		var nd := dist[map.idx(n)]
		if nd == UNREACHED or nd >= best_d:
			continue
		if not map.can_step(from, n) or blocked.call(n):
			continue
		best = n
		best_d = nd
	return best


## Full path from `from` to `to` (excluding `from`), or [] if unreachable.
static func path_to(map: FloorMap, from: Vector2i, to: Vector2i, known_only: bool) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not map.in_bounds(to) or not map.is_walkable(to):
		return out
	var dist := distance_map(map, to, known_only)
	if dist[map.idx(from)] == UNREACHED:
		return out
	var cur := from
	var never := func(_p: Vector2i) -> bool: return false
	while cur != to:
		var nxt := step_down(map, dist, cur, never)
		if nxt == cur:
			return []
		out.append(nxt)
		cur = nxt
	return out
