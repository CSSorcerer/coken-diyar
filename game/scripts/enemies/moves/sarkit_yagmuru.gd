extends RefCounted
## Sarkıt yağmuru (`olay: kiremit`: evin çatısından kiremit): ilki kahramanın üstüne, ötekiler çevresine altı gölge. Sırayla iner; arada hep basılacak yer kalır. `kaygan`: düştüğü yer o kadar saniye kayar.

const APART := 0.7 ## İki gölgenin kenarları arasındaki en az boşluk (m).

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var wide := float(move["yaricap"])
	var spots: Array[Vector3] = [Vector3(hero.x, 0, hero.z)]
	for guard in 40:
		if spots.size() >= int(move["adet"]):
			break
		var at: Vector3 = spots[0] + Vector3.RIGHT.rotated(Vector3.UP, s.rng.randf() * TAU) * s.rng.randf_range(wide * 2.0 + APART, wide * 5.0)
		if s.ground.is_walkable(at) and spots.all(func(b: Vector3) -> bool: return b.distance_to(at) >= wide * 2.0 + APART):
			spots.append(at)
	now["yer"] = spots
	for n in spots.size():
		s.Moves.area(s, i, now, String(move.get("olay", "sarkit")) + "_duser", spots[n], wide, float(now["left"]) + n * float(move["ara_sn"]), float(move["hasar"]), move["vurus"])

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

## Hepsi inene kadar sürer; boss sersemlerse inmemişler de düşmez.
static func run(s: RefCounted, _i: int, now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	var move: Dictionary = now["veri"]
	var down := clampi(floori((float(now["gecen"]) - float(move["uyari"])) / float(move["ara_sn"])) + 1, 0, (now["yer"] as Array).size())
	for n in range(int(now.get("indi", 0)), down):
		if move.has("kaygan"):
			s.Act3.slick(s, now["yer"][n], float(move["yaricap"]) * 0.8, float(move["kaygan"]))
	now["indi"] = down
	return down < (now["yer"] as Array).size()
