extends RefCounted
## Halka: canavarın kendi çevresine vurur (Çan Mantarı'nın spor halkası). Dibinden uzaklaşan kurtulur.

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	s.Moves.area(s, i, now, move.get("olay", "spor_halka"), s.pos[i], float(move["yaricap"]), now["left"], float(move["hasar"]), {"tur": move.get("hasar_turu", "zehir"), "etki": move.get("etki", {})})

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
