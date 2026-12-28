extends RefCounted
## Alan darbesi: kahramanın durduğu yere iner. Çember dolmadan çıkan kurtulur.

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	s.Moves.area(s, i, now, move.get("olay", "kok_darbe"), hero, float(move["yaricap"]), now["left"], float(move["hasar"]), move.get("vurus", {}))

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
