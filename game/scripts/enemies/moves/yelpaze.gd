extends RefCounted
## Yelpaze: `adet` sayfa `aci` derecelik yayda uçar. Yolları önceden turuncu yanar; aralarında durulur ya da yayın dışına çıkılır.

const REACH := 11.0

static func ways(now: Dictionary) -> Array[Vector3]:
	var move: Dictionary = now["veri"]
	var out: Array[Vector3] = []
	var count := int(move["adet"])
	for n in count:
		out.append((now["yon"] as Vector3).rotated(Vector3.UP, deg_to_rad(float(move["aci"])) * (float(n) / maxi(count - 1, 1) - 0.5)))
	return out

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	for way in ways(now):
		s.Moves.path(s, s.pos[i] + way * (s.girth(i) + 0.4), way, REACH, 0.85, now["left"], now)

static func strike(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	for way in ways(now):
		s.Brain.shoot(s, i, way, now["veri"].get("vurus", {"tur": "fiziksel"}), {"speed": float(now["veri"]["mermi_hizi"]), "damage": s.damage_of(i) * float(now["veri"]["hasar"]), "cizim": now["veri"].get("cizim", "sayfa")})

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
