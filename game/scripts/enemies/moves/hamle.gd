extends RefCounted
## Omuz hücumu: ayağını üç kez vurur, düz çizgide `mesafe` koşar. Duvara, kırık buzun kenarına ya da vagona çarparsa sersemler (act3_carts.gd).

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	s.Moves.path(s, s.pos[i], now["yon"], float(move["mesafe"]) + s.girth(i), float(move["serit"]), float(now["left"]) + 0.4, now)

static func strike(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	now["kalan"] = float(now["veri"]["mesafe"])
	s.Moves.play(s.mind[i], "rush", float(now["veri"]["mesafe"]) / float(now["veri"]["hiz"]))
	s.did.emit("omuz", s.pos[i], {"id": s.kind[i], "yon": now["yon"]})

static func run(s: RefCounted, i: int, now: Dictionary, delta: float, hero: Vector3) -> bool:
	if now["kalan"] <= 0.0:
		return false
	var move: Dictionary = now["veri"]
	var way: Vector3 = now["yon"]
	var step := minf(float(move["hiz"]) * delta * (s.land.drag(s.pos[i]) if s.land else 1.0), now["kalan"])
	var next: Vector3 = s.pos[i] + way * step
	if s.ground.is_blocked(s.Moves.sweep(s.ground, s.pos[i], next + way * 0.8)) or not s.ground.is_walkable(next + way * 0.8):
		s.rammed.emit(s.pos[i], way)
		s.Act3.Carts.daze(s, i, float(move["duvarda_sersem"]))
		return false
	now["kalan"] -= step
	s.pos[i] = next
	s.Brain._shove(s, i, delta)
	if not now.has("degdi") and Vector2(hero.x - next.x, hero.z - next.z).length() <= s.TOUCH + s.girth(i) + 0.35:
		now["degdi"] = true
		s.tug = (way + Vector3(-way.z, 0, way.x) * signf((hero - next).dot(Vector3(-way.z, 0, way.x)))) * float(move["savurma"])
		s.Act3.strike(s, hero, s.damage_of(i) * float(move["hasar"]), move.get("vurus", {}), "omuz_vurur")
	return now["kalan"] > 0.0
