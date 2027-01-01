extends RefCounted
## Yaşayan yetenek parçaları: mermi, yağmur, mayın, kapan, taret, çağrılan kuş, atılma, sıçrama, ışın. `w`: engine.gd.

const BOLT := 0.65 ## Merminin kalınlığı: gövdeye bu kadar yaklaşınca değer.
const BEAM_STEP := 0.15 ## Işın bu aralıkla vurur.

static func tick(w: RefCounted, delta: float, hero: Vector3) -> void:
	for k in range(w.live.size() - 1, -1, -1):
		var e: Dictionary = w.live[k]
		var rest: float = e["left"]
		e["left"] -= delta
		if e["left"] <= 0.0 and e["tur"] == "atil" and rest > 0.0: # Son karenin payı da koşulur: yol her kare hızında aynı.
			_rush(w, e, rest, hero)
		if e["left"] <= 0.0 or not _step(w, e, delta, hero):
			w.live.remove_at(k) # Yeni parçalar hep sona eklenir: sıra kaymaz.
			close(w, e, "bit" if e["left"] <= 0.0 else "")
	_aura(w, delta, hero)
	w.Kinds.Clock.pulse(w, delta, hero)

## false dönerse parça biter.
static func _step(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	match e["tur"]:
		"mermi":
			return _bolt(w, e, delta)
		"yagmur":
			e["sonraki"] -= delta
			if e["sonraki"] <= 0.0:
				e["sonraki"] = maxf(e["sonraki"], -delta) + w.n(e["id"], "ara", 0.25)
				var at: Vector3 = e["pos"] + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * w.n(e["id"], "alan_m")
				w.live.append({"tur": "dusen", "id": e["id"], "pos": at, "left": 9.0, "y": 9.0, "sure": 0.55})
				w.book.acted.emit("birak", at, {"id": e["id"]})
		"dusen":
			e["sure"] -= delta
			e["y"] = 9.0 * maxf(e["sure"], 0.0) / 0.55
			if e["sure"] <= 0.0:
				_blast(w, e, "patla")
				return false
		"mayin":
			e["yas"] += delta
			e["sonraki"] -= delta
			if e["yas"] >= w.n(e["id"], "sayac"):
				_blast(w, e, "patla")
				return false
		"kapan":
			e["yas"] += delta
			e["sonraki"] -= delta
			if e["yas"] > 0.4 and e["sonraki"] <= 0.0 and w.book.swarm.first_within(e["pos"], w.n(e["id"], "tetik_m", 1.3)) >= 0:
				e["hak"] -= 1
				e["sonraki"] = 1.0
				_blast(w, e, "kapan")
				return e["hak"] > 0
		"taret":
			e["yas"] += delta
			e["sonraki"] -= delta
			if e["isik"].has("bogulan"):
				return false
			if e["sonraki"] <= 0.0:
				var near: Array[Vector3] = w.book.swarm.nearest(e["pos"], w.n(e["id"], "menzil_ates"), 1)
				if not near.is_empty():
					e["sonraki"] = maxf(e["sonraki"], -delta) + w.n(e["id"], "ara")
					var way := Vector3(near[0].x - e["pos"].x, 0, near[0].z - e["pos"].z).normalized()
					w.shoot(e["id"], e["pos"] + Vector3(0, 1.1, 0), way, 1, w.damage(e["id"], e))
					w.book.acted.emit("taret", e["pos"], {"id": e["id"]})
		"cagir":
			_bird(w, e, delta, hero)
		"atil":
			return _rush(w, e, delta, hero)
		"sicra":
			return _hop(w, e, delta)
		"kanal":
			_beam(w, e, delta, hero)
		"guclen":
			return w.Kinds.Larder.hold(w, e, delta)
		_:
			return w.Kinds.step(w, e, delta, hero)
	return true

static func _blast(w: RefCounted, e: Dictionary, what: String) -> void:
	var radius: float = w.book.reach(e["id"])
	w.strike(e["id"], e["pos"], radius, w.damage(e["id"], e))
	w.book.acted.emit(what, e["pos"], {"id": e["id"], "yari": radius})
	w.book.landed.emit(e["pos"], radius, "koli")

static func _bolt(w: RefCounted, e: Dictionary, delta: float) -> bool:
	var turn: float = w.n(e["id"], "gudum")
	if turn > 0.0:
		var near: Array[Vector3] = w.book.swarm.nearest(e["pos"], 8.0, 1)
		if not near.is_empty():
			var want := (near[0] + Vector3(0, 0.7, 0) - e["pos"] as Vector3).normalized() * (e["vel"] as Vector3).length()
			e["vel"] = (e["vel"] as Vector3).lerp(want, minf(turn * delta, 1.0))
	e["pos"] += e["vel"] * delta
	if w.book.room and w.book.room.is_blocked(e["pos"]):
		e["patla"] = true
		w.book.acted.emit("carpma", e["pos"], {"id": e["id"]})
		return false
	var swarm: RefCounted = w.book.swarm
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.falling[i] > 0.0 or swarm.mind[i].has("gizli") or Vector2(swarm.pos[i].x - e["pos"].x, swarm.pos[i].z - e["pos"].z).length() > BOLT + swarm.girth(i):
			continue
		if (e["vurulan"] as Array).any(func(m: Dictionary) -> bool: return is_same(m, swarm.mind[i])):
			continue
		if swarm.Late.returns(swarm, i, e["vel"]):
			return false
		if w.book.skills[e["id"]].has("patla_yaricap"): # Değdiği yerde patlar (kinds.gd).
			e["patla"] = true
			return false
		e["vurulan"].append(swarm.mind[i])
		w.touch(e["id"], i, e["hasar"], e["pos"])
		w.book.acted.emit("carpma", e["pos"], {"id": e["id"]})
		e["delme"] -= 1
		if e["delme"] < 0:
			return w.Kinds.Larder.rebound(w, e)
		break
	return true

## Güvercin: kahramanın çevresinde döner, sırası gelince dalar, vurur ve geri yükselir.
static func _bird(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> void:
	e["bekle"] -= delta
	var angle: float = e["left"] * 1.9 + TAU * e["sira"] / maxf(w.n(e["id"], "adet", 1.0), 1.0)
	var goal := hero + Vector3(cos(angle) * 1.5, 1.9 + 0.2 * sin(e["left"] * 3.0), sin(angle) * 1.5)
	var pace := 7.0
	if e["bekle"] <= 0.0:
		var near: Array[Vector3] = w.book.swarm.nearest(e["pos"] if e.get("dalis", false) else hero, w.n(e["id"], "menzil"), 1)
		if near.is_empty():
			e["dalis"] = false
		else:
			if not e.get("dalis", false):
				w.book.acted.emit("dalis", e["pos"], {"id": e["id"]})
			e["dalis"] = true
			goal = near[0] + Vector3(0, 0.7, 0)
			pace = w.n(e["id"], "hiz", 13.0)
			if goal.distance_to(e["pos"]) < 0.75:
				var i: int = w.book.swarm.first_within(e["pos"], 0.9)
				if i >= 0:
					w.touch(e["id"], i, w.damage(e["id"], e), e["pos"])
				w.book.acted.emit("gaga", e["pos"], {"id": e["id"]})
				e["bekle"] = w.n(e["id"], "ara")
				e["dalis"] = false
	e["vel"] = (e["vel"] as Vector3).lerp((goal - e["pos"] as Vector3).limit_length(1.0) * pace, minf(delta * 7.0, 1.0))
	e["pos"] += e["vel"] * delta

static func _rush(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	var next: Vector3 = hero + e["yon"] * w.n(e["id"], "hiz") * delta
	if w.book.room:
		next = w.book.swarm.Moves.sweep(w.book.room, hero, next)
	if w.book.room and w.book.room.is_blocked(next):
		w.book.acted.emit("tosla", hero, {"id": e["id"], "yon": e["yon"]})
		return false
	if w.book.player:
		w.book.player.position = next
	e["pos"] = next
	var swarm: RefCounted = w.book.swarm
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.falling[i] > 0.0 or swarm.pos[i].distance_to(next) > w.n(e["id"], "genislik", 1.2) + swarm.girth(i) or (e["vurulan"] as Array).any(func(m: Dictionary) -> bool: return is_same(m, swarm.mind[i])):
			continue
		e["vurulan"].append(swarm.mind[i])
		w.touch(e["id"], i, w.damage(e["id"], e), next - e["yon"])
		w.book.acted.emit("carpma", next, {"id": e["id"]})
	e["iz"] -= delta
	if e["iz"] <= 0.0:
		e["iz"] = 0.05
		w.book.acted.emit("iz", next, {"id": e["id"], "yon": e["yon"]})
		if w.book.skills[e["id"]].has("iz_etki"):
			w.Kinds.trail(w, e["id"], next)
	return true

## Kestirme: canavardan canavara anlık sıçrayış; sonunda güvenli karoda durur.
static func _hop(w: RefCounted, e: Dictionary, delta: float) -> bool:
	e["sonraki"] -= delta
	if e["sonraki"] > 0.0:
		return true
	var swarm: RefCounted = w.book.swarm
	var best := -1
	var gap: float = w.n(e["id"], "menzil")
	for i: int in swarm.count():
		if swarm.falling[i] > 0.0 or swarm.mind[i].get("kestirme", -1) == e["seri"]:
			continue
		var d: float = swarm.pos[i].distance_to(e["pos"])
		if d < gap:
			best = i
			gap = d
	if best < 0 or e["kalan"] <= 0:
		return false
	e["kalan"] -= 1
	e["sonraki"] = w.n(e["id"], "ara", 0.09)
	var at: Vector3 = swarm.pos[best]
	swarm.mind[best]["kestirme"] = e["seri"]
	w.book.acted.emit("sicra", e["pos"], {"id": e["id"], "yer": at})
	e["pos"] = at
	if w.book.player and swarm.ground.is_walkable(at):
		w.book.player.position = at
	w.strike(e["id"], at, w.book.reach(e["id"]), w.damage(e["id"], e))
	return true

## Işın: önündeki çizgiyi yakar, sütunda durur; nişan döndükçe ağır ağır döner.
static func _beam(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> void:
	e["pos"] = hero
	if w.book.aim != Vector3.INF:
		var want := Vector3(w.book.aim.x - hero.x, 0, w.book.aim.z - hero.z)
		if want.length() > 0.2:
			e["yon"] = (e["yon"] as Vector3).slerp(want.normalized(), minf(delta * 5.0, 1.0)).normalized()
	e["sonraki"] -= delta
	if e["sonraki"] > 0.0:
		return
	e["sonraki"] += BEAM_STEP # Artan süre kaybolmaz: toplam hasar kare hızına bağlı değildir.
	var reach: float = w.book.reach(e["id"], "menzil")
	var long := 0.0
	while long < reach and not (w.book.room and w.book.room.is_blocked(hero + e["yon"] * (long + 0.5))):
		long += 0.5
	e["uzun"] = long
	var swarm: RefCounted = w.book.swarm
	for i in range(swarm.count() - 1, -1, -1):
		var to: Vector3 = swarm.pos[i] - hero
		var along := to.dot(e["yon"])
		if swarm.falling[i] <= 0.0 and along > 0.0 and along < long + 0.4 and (to - e["yon"] * along).length() < w.n(e["id"], "genislik", 0.6) + swarm.girth(i):
			var who: Dictionary = swarm.mind[i]
			w.touch(e["id"], i, w.damage(e["id"], e) * BEAM_STEP, hero)
			if i < swarm.count() and is_same(who, swarm.mind[i]):
				swarm.flash[i] = 0.02 # Sürekli ışıkta ak ak yanmasın.
	w.book.acted.emit("isin", hero + e["yon"] * long, {"id": e["id"], "bas": hero})

static func _aura(w: RefCounted, delta: float, hero: Vector3) -> void:
	for id: String in w.book.auras:
		w.book.auras[id] -= delta
		if w.book.auras[id] <= 0.0:
			w.book.auras[id] = 0.5
			if w.strike(id, hero, w.book.reach(id), w.damage(id) * 0.5) > 0:
				w.book.acted.emit("aura", hero, {"id": id, "yari": w.book.reach(id)})

## Biten parçanın kahramana ve çevreye verdiği geri alınır.
static func close(w: RefCounted, e: Dictionary, why: String) -> void:
	var player: Node3D = w.book.player
	match e["tur"]:
		"guclen":
			for key: String in e["statlar"]:
				w.book.stats.brief[key] -= e["statlar"][key]
			if player:
				player.haste -= e["hizlanma"]
				if e["kalkan"] >= 0 and w.book.skills[e["id"]].has("kalkan"):
					player.guard = Callable()
		"kanal":
			if player:
				player.haste += w.n(e["id"], "agir", 0.5)
		"atil", "sicra":
			if player:
				player.carried = false
				if w.book.room and not w.book.room.is_walkable(player.position):
					player.position = w.book.room.nearest_safe(player.position)
				w.book.vitals.invulnerable = maxf(w.book.vitals.invulnerable, 0.2)
		"taret":
			if w.book.swarm.world:
				w.book.swarm.world.beacons.erase(e["isik"])
		_:
			w.Kinds.close(w, e, why)
	w.Kinds.Larder.after(w, e, why)
	w.book.acted.emit("son", e["pos"], {"id": e["id"], "neden": why, "tur": e["tur"]})
