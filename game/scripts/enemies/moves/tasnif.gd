extends RefCounted
## Ayıklama (BOS_005): salon boyuna yedi şerittir. Turuncu şeritlere baskı iner, altın şerit güvenlidir; ardından tersi okunur. `dalga` ikiden çoksa
## üçüncüde yeni desen gelir. Desenin kuralı enemies/sorting_engine.gd'dedir: altına hiç atılmadan yürünerek yetişilir.

const GOLD := Color(1.0, 0.78, 0.38)

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	now["sira"] = 0
	now["ara"] = 0.0
	_read(s, i, now)

## Mercek okur: şeritler yanar.
static func _read(s: RefCounted, i: int, now: Dictionary) -> void:
	var rule: GDScript = s.Moves.OWN[s.kind[i]]
	var b: Dictionary = rule.book(s)
	var time := float(now["veri"]["uyari"])
	var last: Array = now.get("altin", [])
	now["altin"] = rule.lanes(s).filter(func(n: int) -> bool: return not last.has(n)) if now["sira"] % 2 else rule.deal(s, last)
	now["kalan"] = time
	b["altin"] = now["altin"]
	var long: float = rule.FRONT - rule.BACK
	for lane: int in rule.lanes(s):
		var safe: bool = now["altin"].has(lane)
		s.Moves.path(s, Vector3(rule.middle(lane), 0, rule.FRONT), Vector3.FORWARD, long, rule.WIDE - 0.1, time, now, s.Moves.WRITING if safe else s.Moves.PATH, GOLD if safe else Color.WHITE)
	if now["sira"] > 0:
		s.Moves.play(s.mind[i], now["veri"]["klip"], 99.0)
		s.did.emit("hamle_tasnif", s.pos[i], {"id": s.kind[i], "sure": time, "sira": now["sira"]})

static func strike(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	_press(s, i, now, hero)

## Baskı turuncu şeritlere aynı anda iner.
static func _press(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var rule: GDScript = s.Moves.OWN[s.kind[i]]
	var hot: Array = rule.lanes(s).filter(func(n: int) -> bool: return not now["altin"].has(n))
	rule.book(s)["ez"] = hot
	if hot.has(rule.lane_of(hero.x)) and hero.z >= rule.BACK and hero.z <= rule.FRONT:
		s.Act3.strike(s, hero, s.damage_of(i) * float(now["veri"]["hasar"]), now["veri"].get("vurus", {}))
	for lane: int in hot:
		s.did.emit("serit_iner", Vector3(rule.middle(lane), 0, clampf(hero.z, rule.BACK, rule.FRONT)), {"id": s.kind[i], "serit": lane})
	now["sira"] += 1
	now["ara"] = float(now["veri"].get("ara_sn", 0.3))

static func run(s: RefCounted, i: int, now: Dictionary, delta: float, hero: Vector3) -> bool:
	if now["sira"] >= int(now["veri"].get("dalga", 2)):
		return false
	if now["ara"] > 0.0:
		now["ara"] -= delta
		if now["ara"] <= 0.0:
			_read(s, i, now)
		return true
	now["kalan"] -= delta
	if now["kalan"] <= 0.0:
		_press(s, i, now, hero)
	return true
