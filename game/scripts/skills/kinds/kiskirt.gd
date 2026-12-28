extends RefCounted
## `kiskirt` (nova ek alanı, sn): Tangırtı'yı duyan canavarlar uyanır ve o süre boyunca kahramana doğru sürüklenir. Boss yerinden oynamaz.

const PULL := 5.0 ## m/sn
const STOP := 1.7

static func begin(w: RefCounted, id: String, from: Vector3) -> void:
	w.live.append({"tur": "kiskirt", "id": id, "pos": from, "left": w.n(id, "kiskirt")})

static func cast(_w: RefCounted, _id: String, _s: Dictionary, _from: Vector3, _spot: Vector3, _way: Vector3) -> void:
	pass

static func step(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	var swarm: RefCounted = w.book.swarm
	var reach: float = w.book.reach(e["id"])
	for i: int in swarm.count():
		var gap := Vector3(hero.x - swarm.pos[i].x, 0, hero.z - swarm.pos[i].z)
		if swarm.falling[i] > 0.0 or swarm.mind[i].has("gizli") or gap.length() > reach:
			continue
		swarm.awake[i] = 1
		if gap.length() < STOP + swarm.girth(i) or swarm.boss_index() == i or w.Harm.Status.stopped(swarm.fx[i]):
			continue
		var next: Vector3 = swarm.pos[i] + gap.normalized() * PULL * delta
		if swarm.ground.is_walkable(next) and not swarm.ground.is_blocked(next):
			swarm.pos[i] = next
	return true

static func close(_w: RefCounted, _e: Dictionary, _why: String) -> void:
	pass
