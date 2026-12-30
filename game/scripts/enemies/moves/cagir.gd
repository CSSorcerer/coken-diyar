extends RefCounted
## Yavru çağırır: çıkacakları yer önceden kabarır. Alandaki canavar `cagri_sinir`i geçmez.

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	now["yer"] = []
	if not s.defs.has(move["kim"]): # Verisi henüz gelmemiş yavru.
		return
	var turn: float = s.rng.randf() * TAU
	for n in int(move["adet"]):
		var at: Vector3 = s.pos[i] + Vector3.RIGHT.rotated(Vector3.UP, turn + TAU * n / float(move["adet"])) * (s.girth(i) + 1.9)
		if s.count() + now["yer"].size() <= int(s.defs[s.kind[i]].get("cagri_sinir", 16)) and s.ground.is_walkable(at) and not s.ground.is_blocked(at):
			now["yer"].append(at)
			s.Moves.warn(s, s.Moves.AREA, at, Vector2.ONE * 1.1, 0.0, now["left"], now)

static func strike(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	for at: Vector3 in now["yer"]:
		if s.spawn(now["veri"]["kim"], at, 0.0, s.pack[i]):
			var j: int = s.count() - 1
			s.awake[j] = 1
			s.mind[j]["cesur"] = true
			s.Traits.summoned(s, j)
			if s.defs[s.kind[j]].has("dogus_klip"):
				s.Moves.play(s.mind[j], s.defs[s.kind[j]]["dogus_klip"], 0.8)
			s.did.emit("kalk", at, {"id": s.kind[j]})

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
