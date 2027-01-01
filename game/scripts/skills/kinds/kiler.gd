extends RefCounted
## Buzdolabı Şövalyesi'nin ek alanları (GDD 18); hangi yetenekte yazılıysa orada işler, sınıfa bağlı değildir.
## azalt: süre boyunca (alanda: içindeyken) alınan darbenin bu payı silinir · olmez: can 1'in altına inmez · bitince: süre dolunca yetenek `yaricap` kadar patlar
## iyilestir (güçlenmede): azami canın bu payı süreye yayılır, `hemen` ise bir anda · iyilestir_sn: alanın içinde saniyede · mana_sn: iyilesirken saniyede kaynak · yansit_mermi: yaklaşan mermi sahibine döner
## seker: mermi en yakın yeni hedefe seker · donmusa_carpan: donmuşa bu kat vurur, kırılan yanındakini keser.

const NEAR := 5.0 ## Sekmenin aradığı uzaklık.
const MIRROR := 1.7 ## Merminin çevrildiği uzaklık.
const SHARD := 1.9 ## Buz kıymığının değdiği yarıçap.
const SHARE := 0.4 ## Kıymığın hasar payı.
const BITE := 0.5 ## İyileşme lokmaları arası.

## Güçlenme başlarken.
static func arm(w: RefCounted, id: String, e: Dictionary) -> void:
	var s: Dictionary = w.book.skills[id]
	if s.has("azalt") or s.has("olmez") or s.has("dirilt"):
		w.Kinds.guarded(w)
	if s.has("iyilestir") and e["tur"] == "guclen":
		if s.has("hemen"):
			w.book.vitals.heal(w.book.vitals.max_hp * w.n(id, "iyilestir"))
		else:
			e["lokma"] = w.n(id, "iyilestir") * BITE / maxf(e["left"], BITE)
			e["lokma_an"] = 0.0

## Güçlenme sürerken: lokma lokma iyileşir, gelen mermiyi çevirir.
static func hold(w: RefCounted, e: Dictionary, delta: float) -> bool:
	if e.has("lokma"):
		e["lokma_an"] -= delta
		if e["lokma_an"] <= 0.0:
			e["lokma_an"] += BITE
			w.book.vitals.heal(w.book.vitals.max_hp * e["lokma"])
			w.book.vitals.mana = minf(w.book.vitals.mana + w.n(e["id"], "mana_sn") * BITE, w.book.vitals.max_mana)
			w.book.acted.emit("lokma", w.book.player.position if w.book.player else Vector3.ZERO, {"id": e["id"]})
	if w.book.skills[e["id"]].has("yansit_mermi") and w.book.player:
		_mirror(w, e["id"])
	return not (e["kalkan"] == 0 and w.book.skills[e["id"]].has("kalkan"))

static func _mirror(w: RefCounted, id: String) -> void:
	var shots: Array = w.book.swarm.shots
	var hero: Vector3 = w.book.player.position
	for k in range(shots.size() - 1, -1, -1):
		var at: Vector3 = shots[k]["pos"]
		if Vector2(at.x - hero.x, at.z - hero.z).length() > MIRROR:
			continue
		var back := -Vector3(shots[k]["dir"].x, 0, shots[k]["dir"].z).normalized()
		w.shoot(id, Vector3(at.x, 0.9, at.z), back, 1, w.damage(id) + float(shots[k]["damage"]) * w.n(id, "geri", 1.0))
		shots.remove_at(k)
		w.book.acted.emit("yansir", at, {"id": id, "yon": back})

## Süresi kendi biten güçlenmenin son sözü.
static func after(w: RefCounted, e: Dictionary, why: String) -> void:
	if e["tur"] != "guclen" or why != "bit" or not w.book.skills[e["id"]].has("bitince"):
		return
	if w.book.skills[e["id"]]["bitince"] is Dictionary:
		w.Kinds.Clock.pay(w, e["id"])
		return
	var at: Vector3 = w.book.player.position if w.book.player else Vector3.ZERO
	w.strike(e["id"], at, w.book.reach(e["id"]), w.damage(e["id"], e))
	w.book.acted.emit("bitince", at, {"id": e["id"], "yari": w.book.reach(e["id"])})
	w.book.landed.emit(at, w.book.reach(e["id"]), "patlama")

## Darbeden geriye kalan: azaltanlar toplanmaz, en büyüğü işler.
static func lessen(w: RefCounted, amount: float) -> float:
	var less := 0.0
	var alive := false
	var hero: Vector3 = w.book.player.position if w.book.player else Vector3.ZERO
	for e: Dictionary in w.live:
		var s: Dictionary = w.book.skills[e["id"]]
		if not s.has("azalt") or not e["tur"] in ["guclen", "aura", "alan"]:
			continue
		if e["tur"] == "alan" and (e["pos"] as Vector3).distance_to(hero) > w.book.reach(e["id"]) + 0.3:
			continue
		less = maxf(less, w.n(e["id"], "azalt"))
		alive = alive or s.has("olmez")
	var left := amount * (1.0 - minf(less, 0.9))
	return minf(left, maxf(w.book.vitals.hp - 1.0, 0.0)) if alive else left

## Alanın içinde duran iyileşir.
static func feast(w: RefCounted, e: Dictionary, hero: Vector3, beat: float) -> void:
	if w.book.skills[e["id"]].has("iyilestir_sn") and (e["pos"] as Vector3).distance_to(hero) <= w.book.reach(e["id"]) + 0.3 and w.book.vitals.hp > 0.0:
		w.book.vitals.heal(w.book.vitals.max_hp * w.n(e["id"], "iyilestir_sn") * beat)
		w.book.acted.emit("lokma", hero, {"id": e["id"]})

## Mermi vurdu: sekecek yeni hedef varsa oraya döner.
static func rebound(w: RefCounted, e: Dictionary) -> bool:
	var left: int = e.get("sek", int(w.n(e["id"], "seker")))
	if left <= 0:
		return false
	var swarm: RefCounted = w.book.swarm
	var best := -1
	var gap := NEAR
	for i: int in swarm.count():
		var far := Vector2(swarm.pos[i].x - e["pos"].x, swarm.pos[i].z - e["pos"].z).length()
		if far < gap and swarm.falling[i] <= 0.0 and not swarm.mind[i].has("gizli") and not (e["vurulan"] as Array).any(func(m: Dictionary) -> bool: return is_same(m, swarm.mind[i])):
			best = i
			gap = far
	if best < 0:
		return false
	var pace: float = (e["vel"] as Vector3).length()
	e["sek"] = left - 1
	e["delme"] = 0
	e["hasar"] *= 0.85
	e["vel"] = Vector3(swarm.pos[best].x - e["pos"].x, 0, swarm.pos[best].z - e["pos"].z).normalized() * pace
	e["left"] = (gap + 1.0) / pace
	w.book.acted.emit("seker", e["pos"], {"id": e["id"]})
	return true

## Donmuşa vurmanın katı; kırılanın yeri `shatter` için saklanır.
static func against(w: RefCounted, id: String, i: int) -> float:
	if not w.book.skills[id].has("donmusa_carpan") or not w.book.swarm.fx[i].has("donma"):
		return 1.0
	w.set_meta("kirik", w.get_meta("kirik", []) + [[w.book.swarm.mind[i], w.book.swarm.pos[i]]])
	return w.n(id, "donmusa_carpan")

## Kırılan her buz çevresine kıymık saçar; canlı kalanın buzu çözülür.
static func shatter(w: RefCounted, id: String) -> void:
	var broken: Array = w.get_meta("kirik", [])
	w.set_meta("kirik", [])
	var swarm: RefCounted = w.book.swarm
	for piece: Array in broken:
		for i in range(swarm.count() - 1, -1, -1):
			if is_same(swarm.mind[i], piece[0]):
				w.Harm.Status.end(swarm.fx[i], "donma")
			elif swarm.falling[i] <= 0.0 and swarm.pos[i].distance_to(piece[1]) < SHARD + swarm.girth(i):
				swarm.hit(i, w.damage(id) * SHARE, "buz")
		w.book.acted.emit("kirilir", piece[1], {"id": id})
