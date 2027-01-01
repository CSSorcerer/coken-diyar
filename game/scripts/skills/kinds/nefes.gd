extends RefCounted
## `nefes`: tuttukça yelpaze biçiminde üfler (Kapıyı Arala). menzil, koni (yarım açı), sure, ara (`hasar` saniyelik), agir (kahramanın yavaşlaması),
## biriktir + birikince: aynı canavara değen her n. nefeste bu etkiler de gelir. Nişan döndükçe ağır ağır döner.

static var _serial := 0

static func cast(w: RefCounted, id: String, _s: Dictionary, from: Vector3, _spot: Vector3, way: Vector3) -> void:
	_serial += 1
	w.live.append({"tur": "nefes", "id": id, "pos": from, "yon": way, "left": w.n(id, "sure"), "yas": 0.0, "sonraki": 0.12, "seri": _serial, "uzun": w.book.reach(id, "menzil")})
	w._slow_hero(w.n(id, "agir", 0.5))

static func step(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	e["yas"] += delta
	e["pos"] = hero
	if w.book.aim != Vector3.INF:
		var want := Vector3(w.book.aim.x - hero.x, 0, w.book.aim.z - hero.z)
		if want.length() > 0.2:
			e["yon"] = (e["yon"] as Vector3).slerp(want.normalized(), minf(delta * 4.0, 1.0)).normalized()
	e["sonraki"] -= delta
	if e["sonraki"] > 0.0:
		return true
	var id: String = e["id"]
	var beat: float = w.n(id, "ara", 0.25)
	e["sonraki"] = maxf(e["sonraki"], -delta) + beat
	var s: Dictionary = w.book.skills[id]
	var swarm: RefCounted = w.book.swarm
	var reach: float = w.book.reach(id, "menzil")
	for i in range(swarm.count() - 1, -1, -1): # Nefesi sayılanlar: vurmadan önce, sıra kaymasın.
		if swarm.falling[i] > 0.0 or not inside(swarm.pos[i] - hero, e["yon"], reach + swarm.girth(i), w.n(id, "koni", 0.5)):
			continue
		var tally: Array = swarm.mind[i].get("nefes", [0, 0])
		tally = [e["seri"], int(tally[1]) + 1 if tally[0] == e["seri"] else 1]
		swarm.mind[i]["nefes"] = tally
		if int(tally[1]) % int(s.get("biriktir", 999)) == 0:
			for kind: String in s.get("birikince", {}):
				w.Harm.afflict(swarm, i, kind, float(s["birikince"][kind]["guc"]), w.num(s["birikince"][kind], "sure", w.book.rank(id)) * (1.0 + w.book.stats.total("etki_sure")))
	w.strike(id, hero, reach, w.damage(id) * beat, e["yon"], w.n(id, "koni", 0.5))
	for i: int in swarm.count():
		if swarm.mind[i].get("nefes", [0])[0] == e["seri"]:
			swarm.flash[i] = minf(swarm.flash[i], 0.02) # Sürekli soğukta ak ak yanmasın.
	w.book.acted.emit("nefes", hero, {"id": id, "yon": e["yon"], "uzun": reach})
	return true

static func inside(gap: Vector3, way: Vector3, reach: float, cone: float) -> bool:
	gap.y = 0.0
	return gap.length() <= reach and (gap.length() < 0.6 or gap.angle_to(way) <= cone)

static func close(w: RefCounted, e: Dictionary, _why: String) -> void:
	w._slow_hero(-w.n(e["id"], "agir", 0.5))
