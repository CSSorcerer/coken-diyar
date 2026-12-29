extends RefCounted
## Alan darbesi: kahramanın durduğu yere iner. Çember dolmadan çıkan kurtulur. `adet` 1'den çoksa ardından kovalar: her yenisi o anki yere iner.

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	now["indi"] = 0
	_drop(s, i, now, hero)

static func _drop(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	now["indi"] += 1
	now["sonraki"] = float(move.get("ara_sn", 0.5))
	s.Moves.area(s, i, now, move.get("olay", "kok_darbe"), hero, float(move["yaricap"]), float(move["uyari"]), float(move["hasar"]), move.get("vurus", {}))

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

static func run(s: RefCounted, i: int, now: Dictionary, delta: float, hero: Vector3) -> bool:
	if now["indi"] >= int(now["veri"].get("adet", 1)):
		return false
	now["sonraki"] -= delta
	if now["sonraki"] <= 0.0:
		_drop(s, i, now, hero)
		now["gecen"] = 0.0 # Son damga da inene kadar yerinde kalır.
		s.mind[i]["yon"] = s.Moves.flat_way(s.pos[i], hero)
		s.Moves.play(s.mind[i], now["veri"]["klip"], 99.0)
	return true
