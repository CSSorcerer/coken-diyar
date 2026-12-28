extends RefCounted
## İbre süpürür: kadranın kolu yerinden kopar, `tur_sn`de tam tur döner (last_master.gd yürütür). `kol` 2 ise yarım tur arkadan yelkovan da
## gelir. Göbekte durulur, kolun önünden koşulur ya da üstünden atılınır. Boss kol dönerken başka hamle yapar.

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var b: Dictionary = s.Moves.Last.book(s)
	for hand: Dictionary in b["kol"]:
		if hand["bek"] <= 0.0: # Önceki tur bitmeden yenisi başlamaz.
			return
	b["kol"].clear()
	for n in int(move["kol"]):
		b["kol"].append({"ad": ["akrep", "yelkovan"][n], "aci": s.Moves.Last.REST[["akrep", "yelkovan"][n]], "yol": 0.0, "hiz": TAU / float(move["tur_sn"]),
			"boy": float(move["boy"][n]), "bek": float(now["left"]) + n * float(move["tur_sn"]) * 0.5, "ara": 0.0, "hasar": s.damage_of(i) * float(move["hasar"]), "savurma": float(move["savurma"])})
	for j: int in s.count():
		s.mind[j].erase("kol")

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
