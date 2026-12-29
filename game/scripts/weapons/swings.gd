extends RefCounted
## Yakın dövüş silahı (`tur: savurma`): basınca hedefe döner, vuruşun %45'inde önündeki `aci` kadar yelpazedeki herkese birden iner.
## Eşyanın "atılan ışık" ve "delme" statları burada yayı genişletir ve darbeyi ağırlaştırır: o ekler elde kalmasın.

signal swung(way: Vector3, time: float) ## Savurma başladı; `time`: bir vuruşun süresi.
signal cut(at: Vector3, way: Vector3, reach: float, cone: float, hits: int) ## Darbe indi.

const HIT_AT := 0.45 ## Klipte vuruş anı.
const SECOND := 0.3 ## İkinci elin ilkinden sonraki yeri (vuruşun payı).
const WIDER := 16.0 ## Fazladan ışık ya da delme başına derece.
const HARDER := 0.07

var pending := {} ## Havadaki savurma: {"left", "yon", "silah", "sira"}.
var phase := 1.0 ## Vuruşun neresinde (0-1); klip buna uyar.
var _time := 1.0

func begin(w: Dictionary, a: RefCounted, from: Vector3, facing: Vector3, time: float) -> Vector3:
	var way := facing
	var near: Array[Vector3] = a.swarm.nearest(from, a.stats.value("alan", w["menzil"]) + 1.2, 1)
	if a.aim != Vector3.INF and Vector2(a.aim.x - from.x, a.aim.z - from.z).length() > 0.1:
		way = a.aim - from
	elif not near.is_empty():
		way = near[0] - from
	way.y = 0.0
	if way.length() < 0.05:
		way = facing if facing != Vector3.ZERO else Vector3.BACK
	way = way.normalized()
	pending = {"left": time * HIT_AT, "yon": way, "silah": w, "sira": a.fired}
	_time = time
	phase = 0.0
	swung.emit(way, time)
	return way

func tick(delta: float, a: RefCounted, from: Vector3) -> void:
	phase = minf(phase + delta / _time, 1.0)
	if pending.is_empty():
		return
	pending["left"] -= delta
	if pending["left"] > 0.0:
		return
	var p := pending
	pending = {}
	var w: Dictionary = p["silah"]
	if int(p.get("kalan", w["adet"])) > 1: # Çift silah: ikincisi aynı vuruşun içinde arkadan gelir.
		pending = p.merged({"left": _time * SECOND, "kalan": int(p.get("kalan", w["adet"])) - 1}, true)
	var more: float = a.stats.total("mermi_adet") + a.stats.total("delme")
	var reach: float = a.stats.value("alan", w["menzil"])
	var cone := deg_to_rad(minf(float(w["aci"]) + WIDER * more, 330.0)) * 0.5
	var swarm: RefCounted = a.swarm
	var hits := 0
	for i in range(swarm.count() - 1, -1, -1):
		var gap := Vector3(swarm.pos[i].x - from.x, 0, swarm.pos[i].z - from.z)
		if swarm.falling[i] > 0.0 or gap.length() > reach + swarm.girth(i) or (gap.length() > 0.5 and gap.angle_to(p["yon"]) > cone):
			continue
		hits += 1
		var blow := {"pos": from, "vel": p["yon"], "damage": a.damage(w) * float(w.get("pay", 1.0)) * (1.0 + HARDER * more), "sira": p["sira"], "etki": w.get("etki", {})}
		if a.strike.is_valid():
			a.strike.call(i, blow)
		else:
			swarm.hit(i, blow["damage"])
	if a.props: # Süsler de yayın içindedir.
		var done := {}
		for k in 5:
			var way: Vector3 = (p["yon"] as Vector3).rotated(Vector3.UP, cone * (k - 2) / 2.5)
			done["pos"] = from + way * reach * 0.7
			done["vel"] = way
			a.props.bolt(done)
	cut.emit(from, p["yon"], reach, cone, hits)
