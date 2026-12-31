extends RefCounted
## Bant (BOS_005): makaralar döner, uyarı bitince bütün şeritler `sure` saniye yürür; komşu şerit ters yöne. Boss bu sırada başka hamle yapar.
## Bant durunca makine sıkışır (enemies/sorting_engine.gd).

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var b: Dictionary = s.Moves.OWN[s.kind[i]].book(s)
	if not (b["bant"] as Dictionary).is_empty(): # Önceki tur bitmeden yenisi başlamaz.
		return
	b["ters"] = -float(b["ters"])
	b["bant"] = {"bek": float(now["left"]), "sol": float(now["veri"]["sure"]), "yon": b["ters"], "hiz": float(now["veri"]["hiz"])}

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
