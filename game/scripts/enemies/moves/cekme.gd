extends RefCounted
## Çağrı: sevdiğinin sesiyle kendine çeker. Halkanın dışına çıkan, sütunun arkasına giren, atılan ya da zıplatan şapkaya basan kurtulur.
## `sonra: alan` ise çekiş biterken boss'un dibine darbe iner; çemberi baştan bellidir.

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var whole: float = float(now["left"]) + float(move["sure"])
	now["isaret"] = s.Moves.warn(s, s.Moves.PULL, s.pos[i], Vector2.ONE * float(move["menzil"]) * 2.0, 0.0, whole, now)
	if move.get("sonra", "") == "alan":
		s.Moves.area(s, i, now, "kok_darbe", s.pos[i], float(move["sonra_yaricap"]), whole, float(move["sonra_hasar"]))

static func strike(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	now["surer"] = float(now["veri"]["sure"])
	if caught(s, i, now, hero) and now["veri"].has("etki"):
		s.breath.append(now["veri"]["etki"])
	s.did.emit("cekme", s.pos[i], {"id": s.kind[i], "yari": now["veri"]["menzil"], "sure": now["surer"]})

static func caught(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> bool:
	var gap := Vector2(hero.x - s.pos[i].x, hero.z - s.pos[i].z).length()
	return gap > s.girth(i) + 0.9 and gap <= float(now["veri"]["menzil"]) and s.Brain.sees(s, s.pos[i], hero)

static func run(s: RefCounted, i: int, now: Dictionary, delta: float, hero: Vector3) -> bool:
	now["surer"] -= delta
	if caught(s, i, now, hero):
		var way: Vector3 = s.Moves.flat_way(hero, s.pos[i])
		if s.ground.is_walkable(hero + way * 0.7): # Boşluğa çekmez.
			s.tug = way * float(now["veri"]["guc"])
	return now["surer"] > 0.0
