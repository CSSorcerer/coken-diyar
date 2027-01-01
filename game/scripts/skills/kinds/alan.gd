extends RefCounted
## `alan`: yerde kalan bölge. yaricap, sure, ara (vuruş aralığı; `hasar` saniyelik), uyari (önce işaret, sonra başlar),
## menzil yoksa kahramanın yerinde açılır, desen "cizgi" + adet: yön boyunca art arda açılan parçalar, aydinlat: canavarların gördüğü ışık.

static func cast(w: RefCounted, id: String, s: Dictionary, from: Vector3, spot: Vector3, way: Vector3) -> void:
	var radius: float = w.book.reach(id)
	var count := maxi(int(w.n(id, "adet", 1.0)), 1) if s.get("desen", "") == "cizgi" else 1
	var group: Array = [] ## Çizginin parçaları aynı canavara bir kez vursun.
	for k in count:
		var at := spot if s.has("menzil") else from
		if count > 1:
			at = from + way * radius * (0.8 + 1.25 * k)
		var wait: float = w.n(id, "uyari") + 0.07 * k
		var e := {"tur": "alan", "id": id, "pos": Vector3(at.x, 0, at.z), "left": w.n(id, "sure") + wait, "yas": 0.0, "sonraki": 0.0, "uyari": wait, "grup": group}
		if s.has("aydinlat") and w.book.swarm.world:
			e["isik"] = {"yer": at + Vector3(0, 1.6, 0), "acik": true}
			w.book.swarm.world.beacons.append(e["isik"])
		w.live.append(e)
		w.Kinds.Larder.arm(w, id, e)
		w.book.acted.emit("alan_ac", e["pos"], {"id": id, "yari": radius, "sey": e, "uyari": wait})

static func step(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	e["yas"] += delta
	if e["yas"] < e["uyari"]:
		return true
	if not e.has("acildi"):
		e["acildi"] = true
		if not e.has("iz"):
			w.book.acted.emit("alan_basla", e["pos"], {"id": e["id"], "yari": w.book.reach(e["id"])})
			w.book.landed.emit(e["pos"], w.book.reach(e["id"]), "koli")
	w.Kinds.Clock.field(w, e, delta) # mermi_yavas.
	if w.Kinds.Nine.field(w, e, delta): # tek, gom, engel, giremez.
		return true
	e["sonraki"] -= delta
	if e["sonraki"] > 0.0:
		return true
	if e.has("iz"): # Süzülmenin tüyleri: hasarsız, yalnız yapışır.
		e["sonraki"] = 0.4
		_cling(w, e)
		return true
	var beat: float = w.n(e["id"], "ara", 0.5)
	e["sonraki"] = maxf(e["sonraki"], -delta) + beat
	w.Kinds.Larder.feast(w, e, hero, beat)
	if w.strike(e["id"], e["pos"], w.book.reach(e["id"]), w.damage(e["id"], e) * beat) > 0:
		w.book.acted.emit("alan_vur", e["pos"], {"id": e["id"], "yari": w.book.reach(e["id"])})
	return true

static func _cling(w: RefCounted, e: Dictionary) -> void:
	var gifts: Dictionary = w.book.skills[e["id"]]["iz_etki"]
	var swarm: RefCounted = w.book.swarm
	for i: int in swarm.count():
		if swarm.falling[i] <= 0.0 and Vector2(swarm.pos[i].x - e["pos"].x, swarm.pos[i].z - e["pos"].z).length() < 1.1 + swarm.girth(i):
			for kind: String in gifts:
				w.Harm.afflict(swarm, i, kind, float(gifts[kind]["guc"]), float(gifts[kind]["sure"]))

static func close(w: RefCounted, e: Dictionary, _why: String) -> void:
	if e.has("isik") and w.book.swarm.world:
		w.book.swarm.world.beacons.erase(e["isik"])
