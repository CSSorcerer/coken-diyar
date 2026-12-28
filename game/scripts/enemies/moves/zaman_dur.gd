extends RefCounted
## Zamanı durdurur: `mermi` mektup kahramanın çevresinde havada asılı kalır, `sure` sonra hepsi birden iner. Altın çemberin içi güvenlidir:
## orası kahramandan en çok üç metre uzakta ve sağlam zemindedir. Kendi memurları da donar.

const STEP := 3.3 ## Mektupların aralığı (m).

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var total := float(now["left"]) + float(move["sure"])
	var safe := shelter(s, hero, 2.6)
	var free := float(move["muaf_alan"])
	now["guvenli"] = safe
	s.Moves.Last.book(s)["guvenli"] = {"pos": safe, "yari": free, "left": total + 0.4, "tam": total + 0.4}
	var spots: Array[Vector3] = []
	for y in range(-4, 5):
		for x in range(-4, 5):
			var at := Vector3(hero.x + (x + 0.5 * (posmod(y, 2))) * STEP, 0, hero.z + y * STEP * 0.87)
			if at.distance_to(safe) > free + float(move["yaricap"]) + 0.05:
				spots.append(at)
	spots.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(hero) < b.distance_squared_to(hero))
	for n in mini(int(move["mermi"]), spots.size()):
		s.Moves.area(s, i, now, "asili_iner", spots[n], float(move["yaricap"]), total + n * 0.03, float(move["mermi_hasar"]))

## Kahramanın yakınında, çevresi de sağlam bir nokta: ortaya doğru aranır.
static func shelter(s: RefCounted, hero: Vector3, far: float) -> Vector3:
	var inward: Vector3 = -Vector3(hero.x, 0, hero.z)
	var way := inward.normalized() if inward.length() > 0.5 else Vector3.RIGHT.rotated(Vector3.UP, s.rng.randf() * TAU)
	for turn: float in [0.7 if s.rng.randf() < 0.5 else -0.7, 0.0, 1.4, -1.4, PI]:
		var at := Vector3(hero.x, 0, hero.z) + way.rotated(Vector3.UP, turn) * far
		if s.ground.is_walkable(at) and s.ground.is_walkable(at + way) and s.ground.is_walkable(at - way):
			return at
	return Vector3(hero.x, 0, hero.z)

static func strike(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	s.Moves.Last.book(s)["dur"] = float(now["veri"]["sure"])
	for j: int in s.count():
		if j != i:
			s.Harm.afflict(s, j, "sersem", 1.0, float(now["veri"]["sure"]))
	s.did.emit("zaman_durur", now["guvenli"], {"id": s.kind[i], "sure": now["veri"]["sure"]})

static func run(s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return s.packs.has(s.Moves.Last.KEY) and s.Moves.Last.book(s)["dur"] > 0.0
