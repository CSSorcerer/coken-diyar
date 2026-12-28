extends RefCounted
## Kovalayan kökler: `ara_sn`de bir, kahramanın o an durduğu yerden bir kök çıkar. Durmayan kurtulur.

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	now["kok"] = 0
	_root(s, i, now, hero)

static func _root(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	now["kok"] += 1
	now["sonraki"] = float(move.get("ara_sn", 0.55))
	s.Moves.area(s, i, now, "kok_fiskir", hero, float(move["yaricap"]), float(move["uyari"]), float(move["hasar"]))

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

static func run(s: RefCounted, i: int, now: Dictionary, delta: float, hero: Vector3) -> bool:
	now["sonraki"] -= delta
	if now["kok"] < int(now["veri"]["adet"]) and now["sonraki"] <= 0.0:
		_root(s, i, now, hero)
	return now["kok"] < int(now["veri"]["adet"])
