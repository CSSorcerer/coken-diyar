extends RefCounted
## Satır okuma: ekran boyu `adet` kelimelik düz satır yerde yazı olarak belirir, sonra yürür. `bosluk` kelimelik yer altın yanar: oradan
## geçilir. Okurken arkasından vurulan boss daha çok hasar alır (`arkadan`, harm.gd).

const WORD := 1.15 ## Bir kelimenin eni.
const REACH := 15.0
const GOLD := Color(1.0, 0.72, 0.25)

## Boşluğun ilk kelimesi: kahramandan yetişilecek kadar uzakta, hiç üstünde değil.
static func gap_of(s: RefCounted, move: Dictionary) -> int:
	var middle := (int(move["adet"]) - int(move["bosluk"])) / 2
	var side := 1 if s.rng.randf() < 0.5 else -1
	return clampi(middle + side * s.rng.randi_range(2, 3), 0, int(move["adet"]) - int(move["bosluk"]))

static func word_at(s: RefCounted, i: int, now: Dictionary, n: int) -> Vector3:
	var side: Vector3 = (now["yon"] as Vector3).cross(Vector3.UP)
	return s.pos[i] + (now["yon"] as Vector3) * (s.girth(i) + 0.5) + side * ((n - (int(now["veri"]["adet"]) - 1) * 0.5) * WORD)

static func open(now: Dictionary, n: int) -> bool:
	return n >= now["bos"] and n < now["bos"] + int(now["veri"]["bosluk"])

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	now["bos"] = gap_of(s, now["veri"])
	s.mind[i]["okur"] = true
	for n in int(now["veri"]["adet"]):
		s.Moves.path(s, word_at(s, i, now, n), now["yon"], REACH, WORD, float(now["left"]) + (1.6 if open(now, n) else 0.0), now, s.Moves.WRITING, GOLD if open(now, n) else Color.WHITE)

static func strike(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	for n in int(move["adet"]):
		if not open(now, n):
			s.Brain.shoot(s, i, now["yon"], move.get("vurus", {"tur": "isik"}), {"speed": float(move["mermi_hizi"]), "damage": s.damage_of(i) * float(move["hasar"]), "cizim": "kelime", "sira": n,
				"pos": word_at(s, i, now, n) + Vector3(0, 0.8, 0)})

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
