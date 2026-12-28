extends RefCounted
## Sürünün ayakları: yürüme, birbirinden uzak durma, boşluktan ve süslerden sakınma (GDD 03, 11). `s`: sürü, `i`: sıra.

const Status := preload("res://game/scripts/skills/status.gd")
const Mind := preload("res://game/scripts/enemies/mind.gd")
const CELL := 2.0 ## Uzaysal ızgaranın gözü.

static func cell(p: Vector3) -> Vector2i: return Vector2i(floori(p.x / CELL), floori(p.z / CELL))

static func cells(s: RefCounted) -> Dictionary:
	var out := {}
	for i: int in s.count():
		out.get_or_add(cell(s.pos[i]), []).append(i)
	return out

static func walk(s: RefCounted, i: int, delta: float, goal: Vector3, pace: float) -> void:
	var data: Dictionary = s.defs[s.kind[i]]
	var before: Vector3 = s.pos[i]
	var to := goal - before
	to.y = 0.0
	var move := Vector3.ZERO
	if to.length() > s.RADIUS * 1.5:
		var way: Vector3 = to.normalized() if s.pack[i] < 0 else Mind.around(s, i, to.normalized())
		pace *= Status.pace(s.fx[i]) * (1.3 if s.mind[i].has("cosku") else 1.0) * (1.5 if s.traits[i].has("hizli") else 1.0)
		move = way * float(data["hiz"]) * pace * delta
	move += push(s, i) * delta * 3.0
	if s.land:
		move = s.land.pace(s, i, move, delta)
	var flies: bool = data.has("ucar")
	var careful: bool = s.pack[i] >= 0 and not flies ## Öbek kendi ayağıyla boşluğa girmez; karo altından düşerse düşer.
	for axis: Vector3 in [Vector3(move.x, 0, 0), Vector3(0, 0, move.z)]:
		if s.ground.is_walkable(s.pos[i] + axis) if careful else not s.ground.is_blocked(s.pos[i] + axis):
			s.pos[i] += axis
	# Süsler: Bekçi ezip geçer, güve üstünden uçar, gömülü olan altından geçer.
	if s.solids and s.girth(i) <= 0.0 and not flies and not s.mind[i].has("gizli"):
		var at: Vector3 = s.solids.climb(before, s.pos[i])
		if not careful or s.ground.is_walkable(at):
			s.pos[i] = at

## Komşu hücrelerdekilerden uzaklaşma.
static func push(s: RefCounted, i: int) -> Vector3:
	var out := Vector3.ZERO
	var c := cell(s.pos[i])
	var near: float = s.RADIUS * 2.0
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 2):
			for j: int in s._cells.get(Vector2i(x, y), []):
				if j == i or j >= s.count():
					continue
				var away: Vector3 = s.pos[i] - s.pos[j]
				away.y = 0.0
				var d := away.length()
				if d < near:
					out += away / d * (near - d) if d > 0.001 else Vector3(s.rng.randf() - 0.5, 0, s.rng.randf() - 0.5)
	return out
