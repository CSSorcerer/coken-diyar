extends RefCounted
## `yoldas`: kahramanla yürüyen, dövüşen, vurulabilen yandaş. birim, adet, can, sure (0 = kalıcı), hiz, ara (vuruş arası), menzil (kahramandan ne kadar uzaklaşır),
## dogus_sn (kalıcı olan ölünce yumurtadan bu kadar sonra çıkar), savurma (vuruşu yakındakine de değer), pay (kahramanın darbesinden üstlendiği).
## Hâller: dogus -> gez <-> vur -> olu -> yumurta (yalnız kalıcı) -> dogus. Görüntüsü view_brood.gd.

const CAP := 16 ## Sahnedeki en çok yandaş.
const GUESTS := 8 ## Bunun en çok kadarı geçicidir.
const BIRTH := 0.55
const DEATH := 0.9
const SWING := 0.45 ## Vuruş klibi (MDL_114: attack); darbe %45'inde iner.
const TEMPO := [0.9, 1.15] ## Her vuruşun arası `ara`nın bu iki katı arasında değişir; kâğıt ortasını yazar.
const FAR := 11.0 ## Bundan uzak kalan kahramanın yanına uçar.

static func _new(id: String, unit: String, at: Vector3, full: float, left: float, turn: int, guest: bool) -> Dictionary:
	return {"tur": "yoldas", "id": id, "birim": unit, "sira": turn, "pos": Vector3(at.x, 0, at.z), "yaw": randf() * TAU, "can": full, "tam": full, "left": left, "gecici": guest,
		"hal": "dogus", "yas": 0.0, "bekle": 0.3 + 0.17 * (turn % 5), "hedef": {}, "bak": 0.0, "aci": 0.0, "perde": 0.0, "gez": randf() * 9.0, "yuru": 0.0, "omur": 0.0}

static func flock(w: RefCounted, id := "") -> Array:
	return w.live.filter(func(e: Dictionary) -> bool: return e["tur"] == "yoldas" and (id == "" or (e["id"] == id and not e["gecici"])))

static func cast(w: RefCounted, id: String, s: Dictionary, from: Vector3, _spot: Vector3, _way: Vector3) -> void:
	_listen(w)
	var forever := float(s.get("sure", 0.0)) <= 0.0
	var want := int(w.n(id, "adet", 1.0)) + (int(w.book.stats.total("cagri_adet")) if forever else 0)
	var mine := flock(w, id)
	for e: Dictionary in mine: # Yeniden çağırmak yaşayanı iyileştirir, yumurtayı hemen çatlatır, süreyi tazeler.
		mend(w, e)
		if not forever:
			e["left"] = w.n(id, "sure")
	for k in range(mine.size(), want):
		if flock(w).size() >= CAP:
			break
		var at := _ground(w, from + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / maxi(want, 1) + 0.6) * (0.9 if s["birim"] != "horoz" else 1.8), from)
		w.live.append(_new(id, s["birim"], at, w.n(id, "can", 30.0), INF if forever else w.n(id, "sure"), k, false))
		w.book.acted.emit("dogar", at, {"id": id, "birim": s["birim"]})

## Yumurtadan ya da büyük çatlamadan çıkan geçici yandaşlar; birimin kendi yeteneğinin gücüyle dövüşür.
static func guests(w: RefCounted, by: String, gift: Dictionary, at: Vector3) -> void:
	_listen(w)
	var home := by
	for id: String in w.book.skills:
		if w.book.skills[id].get("davranis", "") == "yoldas" and w.book.skills[id].get("birim", "") == gift["birim"]:
			home = id
	for k in int(gift.get("adet", 1)):
		if flock(w).size() >= CAP or flock(w).filter(func(e: Dictionary) -> bool: return e["gecici"]).size() >= GUESTS:
			return
		var spot := _ground(w, at + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / float(gift.get("adet", 1)) + randf()) * (0.4 if k == 0 else 1.3), at)
		w.live.append(_new(home, gift["birim"], spot, w.n(home, "can", 30.0), float(gift.get("sure", 10.0)), 5 + k, true))
		w.book.acted.emit("dogar", spot, {"id": home, "birim": gift["birim"]})

static func mend(w: RefCounted, e: Dictionary) -> void:
	e["tam"] = w.n(e["id"], "can", 30.0)
	e["can"] = e["tam"]
	if e["hal"] in ["yumurta", "olu"]:
		_turn(e, "dogus")

static func _turn(e: Dictionary, state: String) -> void:
	e["hal"] = state
	e["yas"] = 0.0

static func _ground(w: RefCounted, want: Vector3, otherwise: Vector3) -> Vector3:
	return want if w.book.room == null or (w.book.room.is_walkable(want) and not w.book.room.is_blocked(want)) else Vector3(otherwise.x, 0, otherwise.z)

static func step(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	if w.book.rank(e["id"]) == 0 and not e["gecici"]:
		return false # Puanlar sıfırlandı: sürü dağılır.
	e["yas"] += delta
	e["omur"] += delta
	e["bekle"] = maxf(e["bekle"] - delta, 0.0)
	e["aci"] = maxf(e["aci"] - delta, 0.0)
	match e["hal"]:
		"dogus":
			if e["yas"] >= BIRTH:
				_turn(e, "gez")
		"olu":
			if e["yas"] >= DEATH:
				if e["gecici"] or not w.book.skills[e["id"]].has("dogus_sn"):
					return false
				_turn(e, "yumurta")
				w.book.acted.emit("yumurta", e["pos"], {"id": e["id"]})
		"yumurta":
			if (e["pos"] as Vector3).distance_to(hero) > FAR: # Kahraman uzaklaştıysa yumurtasını yanında taşır.
				e["pos"] = _ground(w, hero + Vector3(0.6, 0, 0.6), hero)
			if e["yas"] >= w.n(e["id"], "dogus_sn"):
				mend(w, e)
				w.book.acted.emit("dogar", e["pos"], {"id": e["id"], "birim": e["birim"]})
		"vur":
			var at := SWING * 0.45
			if e["yas"] >= at and e["yas"] - delta < at:
				_bite(w, e)
			if e["yas"] >= SWING:
				_turn(e, "gez")
		"gez":
			_walk(w, e, delta, hero)
	if e["hal"] in ["gez", "vur"]:
		_suffer(w, e)
	return true

## Hedef: önce işaretli, yoksa en yakın; arkadaşının seçtiği biraz geri itilir ki sürü dağılsın.
static func _choose(w: RefCounted, e: Dictionary, hero: Vector3) -> int:
	var swarm: RefCounted = w.book.swarm
	var reach: float = w.n(e["id"], "menzil", 8.0)
	var best := -1
	var least := INF
	for i: int in swarm.count():
		if swarm.falling[i] > 0.0 or swarm.mind[i].has("gizli"):
			continue
		var marked: bool = swarm.fx[i].has("isaret")
		if swarm.pos[i].distance_to(hero) > reach * (1.5 if marked else 1.0) or (swarm.awake[i] == 0 and swarm.pos[i].distance_to(hero) > 6.0):
			continue
		var cost: float = swarm.pos[i].distance_to(e["pos"]) - (20.0 if marked else 0.0) + fmod(i * 1.7 + e["sira"] * 2.3, 2.4)
		if cost < least:
			least = cost
			best = i
	return best

static func _walk(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> void:
	var swarm: RefCounted = w.book.swarm
	e["bak"] -= delta
	var target := -1
	if e["bak"] <= 0.0:
		e["bak"] = 0.22
		target = _choose(w, e, hero)
		e["hedef"] = swarm.mind[target] if target >= 0 else {}
	elif not e["hedef"].is_empty():
		for i: int in swarm.count():
			if is_same(swarm.mind[i], e["hedef"]) and swarm.falling[i] <= 0.0:
				target = i
	var at: Vector3 = e["pos"]
	var big: bool = e["birim"] == "horoz"
	if at.distance_to(hero) > FAR + 4.0: # Bölge değişti ya da geride kaldı: kanat çırpıp yanına iner.
		e["pos"] = _ground(w, hero + Vector3(sin(e["sira"] * 2.1), 0, cos(e["sira"] * 2.1)) * 1.4, hero)
		_turn(e, "dogus")
		return
	var goal := hero
	var pace: float = w.n(e["id"], "hiz", 7.0)
	if target >= 0:
		goal = swarm.pos[target]
		var gap: float = Vector2(goal.x - at.x, goal.z - at.z).length()
		if gap < (1.5 if big else 0.75) + swarm.girth(target):
			e["yaw"] = lerp_angle(e["yaw"], atan2(goal.x - at.x, goal.z - at.z), minf(delta * 14.0, 1.0))
			e["yuru"] = 0.0
			if e["bekle"] <= 0.0:
				e["bekle"] = w.n(e["id"], "ara", 0.9) * randf_range(TEMPO[0], TEMPO[1])
				_turn(e, "vur")
			return
	else: # Kahramanın arkasında, her biri kendi köşesinde; arada durup eşinir.
		e["gez"] += delta
		var back: float = (atan2(-w.book.player.facing.x, -w.book.player.facing.y) if w.book.player else 0.0) + (e["sira"] - 2) * 0.62 + 0.35 * sin(e["gez"] * 0.7 + e["sira"])
		goal = hero + Vector3(sin(back), 0, cos(back)) * ((2.2 if big else 1.25) + 0.25 * (e["sira"] % 3))
		if w.book.skills[e["id"]].get("desen", "") == "sira":
			goal = w.Kinds.Nine.march(w, e, hero)
		var away := Vector2(goal.x - at.x, goal.z - at.z).length()
		if away < (0.8 if e["yuru"] <= 0.0 else 0.18):
			e["yuru"] = 0.0
			return
		pace *= clampf(away / 1.2, 0.45, 1.25)
	var way := Vector3(goal.x - at.x, 0, goal.z - at.z).normalized()
	for other: Dictionary in w.live: # Üst üste binmesinler.
		if other["tur"] == "yoldas" and not is_same(other, e):
			var off: Vector3 = at - other["pos"]
			if off.length() < 0.42 and off.length() > 0.001:
				way += off.normalized() * 0.7
	var next: Vector3 = at + way.limit_length(1.0) * pace * delta
	if w.book.room and w.book.room.is_blocked(next): # Sütunu dolanır.
		next = at + way.rotated(Vector3.UP, 1.2 if e["sira"] % 2 == 0 else -1.2) * pace * delta
		if w.book.room.is_blocked(next):
			next = at
	e["pos"] = next # Boşluğu kanat çırparak aşar; yalnız kahramana doğru giderken.
	if target >= 0 and w.book.room and not w.book.room.is_walkable(next):
		e["pos"] = at
	e["yuru"] = pace
	e["yaw"] = lerp_angle(e["yaw"], atan2(way.x, way.z), minf(delta * 11.0, 1.0))

static func _bite(w: RefCounted, e: Dictionary) -> void:
	var swarm: RefCounted = w.book.swarm
	var wide: float = w.n(e["id"], "savurma")
	var hits := 0
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.falling[i] > 0.0 or swarm.mind[i].has("gizli"):
			continue
		var gap: float = Vector2(swarm.pos[i].x - e["pos"].x, swarm.pos[i].z - e["pos"].z).length() - swarm.girth(i)
		if gap > maxf(wide, 1.15) or (wide <= 0.0 and not is_same(swarm.mind[i], e["hedef"])):
			continue
		w.touch(e["id"], i, w.damage(e["id"], e), e["pos"])
		hits += 1
	if hits > 0:
		w.book.acted.emit("gagalar", e["pos"] + Vector3(sin(e["yaw"]), 0, cos(e["yaw"])) * 0.5, {"id": e["id"], "birim": e["birim"]})

## Dibindeki canavar yandaşı da ısırır.
static func _suffer(w: RefCounted, e: Dictionary) -> void:
	if e["aci"] > 0.0:
		return
	var i: int = w.book.swarm.first_within(e["pos"], 0.8)
	if i >= 0 and not w.Harm.Status.stopped(w.book.swarm.fx[i]):
		e["aci"] = 0.8
		wound(w, e, w.book.swarm.damage_of(i) * float(w.book.skills[e["id"]].get("yara_payi", 0.6)))

static func wound(w: RefCounted, e: Dictionary, amount: float) -> void:
	if e["hal"] in ["olu", "yumurta"]:
		return
	var held := minf(e["perde"], amount)
	e["perde"] -= held
	e["can"] -= amount - held
	e["vuruldu"] = e["omur"]
	if e["can"] <= 0.0:
		_turn(e, "olu")
		w.book.acted.emit("yandas_olur", e["pos"], {"id": e["id"], "birim": e["birim"]})

## Büyük yandaş yakındaysa darbenin bir payını üstlenir.
static func shelter(w: RefCounted, amount: float) -> float:
	if amount <= 0.0 or w.book.player == null:
		return 0.0
	for e: Dictionary in w.live:
		if e["tur"] == "yoldas" and e["hal"] in ["gez", "vur"] and w.book.skills[e["id"]].has("pay") and (e["pos"] as Vector3).distance_to(w.book.player.position) < 5.0:
			var share: float = amount * float(w.book.skills[e["id"]]["pay"])
			wound(w, e, share)
			w.book.acted.emit("siper", e["pos"], {"id": e["id"]})
			return share
	return 0.0

## Boss darbesi ve yere inen darbeler sürüyü de ezer; `ward` büyük yandaş için kurulur.
static func _listen(w: RefCounted) -> void:
	w.book.vitals.ward = w.Kinds.ward.bind(w)
	if not w.has_meta("suru"):
		w.set_meta("suru", true)
		w.book.swarm.slammed.connect(func(at: Vector3, radius: float) -> void:
			for e: Dictionary in w.live.duplicate():
				if e["tur"] == "yoldas" and (e["pos"] as Vector3).distance_to(at) < radius:
					wound(w, e, e["tam"] * 0.7))

static func close(w: RefCounted, e: Dictionary, why: String) -> void:
	if why == "bit":
		w.book.acted.emit("yandas_gider", e["pos"], {"id": e["id"], "birim": e["birim"]})
