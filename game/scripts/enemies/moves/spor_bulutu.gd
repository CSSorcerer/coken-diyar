extends RefCounted
## Spor bulutu bırakır (clouds.gd): biri kahramanın üstüne, ötekiler çevresine. Ateşle patlatılırsa boss'a da vurur.

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	now["yer"] = [hero]
	var turn: float = s.rng.randf() * TAU
	for n in int(move.get("adet", 1)) - 1:
		var at: Vector3 = hero + Vector3.RIGHT.rotated(Vector3.UP, turn + n * 2.4) * (float(move["yaricap"]) * 2.0 + 1.2)
		if s.ground.is_walkable(at):
			now["yer"].append(at)
	for at: Vector3 in now["yer"]:
		s.Moves.warn(s, s.Moves.AREA, at, Vector2.ONE * float(move["yaricap"]) * 2.0, 0.0, now["left"], now)

static func strike(s: RefCounted, _i: int, now: Dictionary, _hero: Vector3) -> void:
	for at: Vector3 in now["yer"]:
		s.Clouds.add(s, at, float(now["veri"]["yaricap"]), float(now["veri"]["sure"]), now["veri"])

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
