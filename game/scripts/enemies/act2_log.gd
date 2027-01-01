extends RefCounted
## Kütük Yuvarlayan (GDD 17): posta arabasının tekerleği içinde büyüyen ağaç. Duvardan ve zıplatan şapkadan iki kez seker.
## Yolu baştan bellidir, sekeceği yer de çizilir; son çarpışta sersemler, boşluğa çekilirse düşer.

enum { YURU, HAZIRLIK, HUCUM } ## brain.gd ile aynı.

static func roll(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	match s.phase[i]:
		YURU:
			s.walk(i, delta, hero, 1.0)
			if s.timer[i] <= 0.0 and s.pos[i].distance_to(hero) <= float(data["hucum_menzil"]) and s.Brain.sees(s, s.pos[i], hero):
				s.aim[i] = s.Moves.flat_way(s.pos[i], hero)
				s.phase[i] = HAZIRLIK
				s.timer[i] = float(data["hazirlik"])
				m["kalan"] = int(data["sekme"])
				m["yol"] = route(s, i, s.aim[i], data)
				var time: float = data["hazirlik"]
				for leg: Array in m["yol"]:
					var length: float = leg[0].distance_to(leg[1])
					if length > 0.8:
						s.Moves.path(s, leg[0], s.Moves.flat_way(leg[0], leg[1]), length, 1.3, time + length / float(data["hucum_hizi"]), m)
					time += length / float(data["hucum_hizi"])
				s.did.emit("hazirlan", s.pos[i], {"id": s.kind[i]})
		HAZIRLIK:
			if s.timer[i] <= 0.0:
				s.phase[i] = HUCUM
				s.timer[i] = float(data["hucum_sure"])
				s.did.emit("hucum", s.pos[i], {"id": s.kind[i]})
		HUCUM:
			var next: Vector3 = s.Moves.sweep(s.ground, s.pos[i], s.pos[i] + s.aim[i] * float(data["hucum_hizi"]) * delta)
			var turned := bounce(s, s.pos[i], next, s.aim[i])
			if turned != Vector3.ZERO:
				s.rammed.emit(s.pos[i], s.aim[i])
				if m["kalan"] > 0:
					m["kalan"] -= 1
					s.aim[i] = turned
					s.timer[i] = float(data["hucum_sure"])
					s.did.emit("seker", s.pos[i], {"id": s.kind[i], "yon": turned})
				else:
					s.Harm.afflict(s, i, "sersem", 1.0, float(data["carpma_sersem"]))
					s.did.emit("carp", s.pos[i], {"id": s.kind[i]})
					s.timer[i] = 0.0
			else:
				s.pos[i] = next
				s.Brain._shove(s, i, delta)
			if s.timer[i] <= 0.0:
				s.phase[i] = YURU
				s.timer[i] = float(data["hucum_bekleme"])

## Duvara ya da zıplatan şapkaya (`s.springs`) değdiyse yeni yön; değmediyse ZERO.
static func bounce(s: RefCounted, from: Vector3, next: Vector3, way: Vector3) -> Vector3:
	for cap: Vector3 in s.springs:
		if Vector2(next.x - cap.x, next.z - cap.z).length() < 1.0 and way.dot(cap - from) > 0.0:
			var out: Vector3 = s.Moves.flat_way(cap, from)
			return way.bounce(out).normalized()
	if not s.ground.is_blocked(next):
		return Vector3.ZERO
	var x: bool = s.ground.is_blocked(Vector3(next.x, 0, from.z))
	var z: bool = s.ground.is_blocked(Vector3(from.x, 0, next.z))
	if x == z: # Köşe: geldiği yere döner.
		return -way
	return Vector3(-way.x, 0, way.z) if x else Vector3(way.x, 0, -way.z)

## Hücumun parçaları: [[nereden, nereye], ...]. Gerçek yolla aynı adımı atar.
static func route(s: RefCounted, i: int, way: Vector3, data: Dictionary) -> Array:
	var out: Array = []
	var at: Vector3 = s.pos[i]
	var from := at
	var step := 1.0 / 60.0
	var left := float(data["hucum_sure"])
	var bounces := int(data["sekme"])
	while left > 0.0:
		left -= step
		var next := at + way * float(data["hucum_hizi"]) * step
		var turned := bounce(s, at, next, way)
		if turned == Vector3.ZERO:
			at = next
			continue
		out.append([from, at])
		from = at
		if bounces == 0:
			return out
		bounces -= 1
		way = turned
		left = float(data["hucum_sure"])
	out.append([from, at])
	return out
