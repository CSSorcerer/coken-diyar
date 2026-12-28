extends RefCounted
## Düdüksüz düdük: arenanın raylarından vagon çağırır (act3_carts.gd). Tekinde kahramana en yakın hat seçilir; üçlüde hatlar sırayla gelir.
## Ray yoksa (sınama, başka arena) hat kahramanın üstünden geçer.

const FREE := 13.0 ## Raysız yerde hattın yarı boyu.

static func lines(s: RefCounted, hero: Vector3) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if s.land and s.land.by.has("ray"):
		for line: Dictionary in s.land.by["ray"].lines:
			out.append({"a": line["a"], "yon": line["yon"], "uzun": (line["a"] as Vector3).distance_to(line["b"])})
	if out.is_empty():
		for way: Vector3 in [Vector3.RIGHT, Vector3.BACK, Vector3(1, 0, 1).normalized()]:
			out.append({"a": Vector3(hero.x, 0, hero.z) - way * FREE, "yon": way, "uzun": FREE * 2.0})
	return out

static func _gap(line: Dictionary, at: Vector3) -> float:
	var off := at - (line["a"] as Vector3)
	return absf(off.dot(Vector3(-(line["yon"] as Vector3).z, 0, (line["yon"] as Vector3).x)))

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var all := lines(s, hero)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _gap(a, hero) < _gap(b, hero))
	now["hat"] = all.slice(0, int(move["adet"]))
	for n in (now["hat"] as Array).size():
		var line: Dictionary = now["hat"][n]
		if s.rng.randf() < 0.5: # Hangi uçtan geleceği şeridin akışından okunur.
			line["a"] = (line["a"] as Vector3) + (line["yon"] as Vector3) * float(line["uzun"])
			line["yon"] = -(line["yon"] as Vector3)
		var wait: float = float(now["left"]) + n * float(move["ara_sn"])
		s.Moves.path(s, line["a"], line["yon"], line["uzun"], float(move["serit"]), wait + float(line["uzun"]) / float(move["hiz"]) * 0.6, now if n == 0 else s.mind[i])
		s.did.emit("ray_titrer", line["a"], {"id": s.kind[i], "yon": line["yon"], "uzun": line["uzun"], "sure": wait})

static func strike(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	for n in (now["hat"] as Array).size():
		s.Act3.Carts.add(s, i, now["veri"], now["hat"][n], n * float(now["veri"]["ara_sn"]) + 0.001)

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
