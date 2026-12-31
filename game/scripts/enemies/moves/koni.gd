extends RefCounted
## Koni: `aci` derecelik nefes (soğuk ya da ateş). Yönü uyarı başlarken kilitlenir; yandan ya da arkadan dolanan kurtulur. `kaygan`: yerde o kadar saniye buz kalır.

static func inside(s: RefCounted, i: int, now: Dictionary, at: Vector3) -> bool:
	var to := Vector3(at.x - s.pos[i].x, 0, at.z - s.pos[i].z)
	if to.length() > float(now["veri"]["menzil"]) + 0.2:
		return false
	return to.length() < 0.6 or to.normalized().dot(now["yon"]) >= cos(deg_to_rad(float(now["veri"]["aci"]) * 0.5))

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var way: Vector3 = now["yon"]
	# Kırmızı kanal koninin yarım açısını, yeşil ateş olduğunu taşır (leke.gdshader).
	s.Moves.warn(s, s.Moves.CONE, s.pos[i], Vector2.ONE * float(move["menzil"]) * 2.0, atan2(-way.x, -way.z), now["left"], now, Color(float(move["aci"]) / 360.0, float((move.get("vurus", {}) as Dictionary).get("tur", "") == "ates"), 0))

static func strike(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	if inside(s, i, now, hero) and s.Brain.sees(s, s.pos[i], hero):
		s.Act3.strike(s, hero, s.damage_of(i) * float(move["hasar"]), move.get("vurus", {"tur": "buz", "etki": move.get("etki", {})}))
	if move.has("kaygan"):
		for far: float in [0.4, 0.72]:
			s.Act3.slick(s, s.pos[i] + (now["yon"] as Vector3) * float(move["menzil"]) * far, float(move["menzil"]) * far * 0.36, float(move["kaygan"]))
	s.did.emit(move["olay"], s.pos[i], {"id": s.kind[i], "yon": now["yon"], "menzil": move["menzil"], "aci": move["aci"]})

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
