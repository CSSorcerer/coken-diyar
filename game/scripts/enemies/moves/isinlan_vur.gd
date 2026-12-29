extends RefCounted
## Işınlanıp vurur: varacağı yerde gölge büyür, mektup gibi katlanıp orada açılır (last_master.gd `_fold`) ve gölgeye vurur. Gölgeden çıkan kurtulur.

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var back: Vector3 = -s.hero_way.normalized() if s.hero_way.length() > 0.5 else s.Moves.flat_way(s.pos[i], hero)
	var to := Vector3(hero.x, 0, hero.z)
	for turn: float in [0.0, 1.0, -1.0, 2.0, -2.0, PI]:
		var at := to + back.rotated(Vector3.UP, turn) * 1.5
		if s.ground.is_walkable(at) and not s.ground.is_blocked(at):
			now["varis"] = at
			break
	s.Moves.area(s, i, now, "varis_vurur", to, float(move["yaricap"]), now["left"], float(move["hasar"]), move.get("vurus", {}))

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
