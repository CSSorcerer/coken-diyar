extends RefCounted
## Mezarcı Nine'nin yetenek kuralları (GDD 18). `tunel`: yerin altından geçer, çıktığı yerde savurur (mesafe, hiz, yaricap).
## Ek alanlar, hangi yetenekte yazılıysa orada işler: toprak_harcar (biriken toprağı harcar, hasarı o kat artar) · tek (alan bir kez vurur) · catlat (zayıf yer çöker)
## gom (alanda canı bu oranın altına düşen gömülür; boss değil) · engel (alanın ortasındaki taş bu kadar sn yolu ve mermiyi keser) · giremez "siradan" (şampiyon olmayan dışarıda kalır)
## olunce {iyilestir, toprak} (işaretlenen ölünce) · dirilt (süre içinde ölümcül darbe bu can oranıyla ayağa kaldırır) · desen "sira" (yandaşlar ikişerli önden yürür).

const STONE := 0.85 ## Taşın yarıçapı.
const PUSH := 7.0 ## Tuzun dışarı itme hızı.
const GRAVE_STEP := 0.2

## Yetenek başlarken: toprağı harcar, ölümü bekleyen işareti kurar. Yeteneğin verisini döndürür.
static func begin(w: RefCounted, id: String) -> Dictionary:
	var s: Dictionary = w.book.skills[id]
	if s.has("toprak_harcar") and w.has_meta("kaynak"):
		var res: RefCounted = w.get_meta("kaynak")
		var had: int = res.soil
		w.set_meta("gubre_" + id, res.take_soil())
		if had > 0:
			w.book.acted.emit("toprak", w.book.player.position if w.book.player else Vector3.ZERO, {"id": id, "adet": had})
	if s.has("olunce") and not w.has_meta("adlar"):
		w.set_meta("adlar", [])
		w.book.acted.connect(_named.bind(w))
		w.book.swarm.removed.connect(_laid.bind(w))
	return s

## Son kullanımda harcanan toprağın katı.
static func enrich(w: RefCounted, id: String) -> float:
	return float(w.get_meta("gubre_" + id, 1.0))

# --- Yerin altından ---

static func cast(w: RefCounted, id: String, _s: Dictionary, from: Vector3, _spot: Vector3, way: Vector3) -> void:
	var far: float = w.n(id, "mesafe", 6.0)
	var goal := from
	while far > 1.0:
		var at := from + way * far
		if w.book.room == null or (w.book.room.is_walkable(at) and not w.book.room.is_blocked(at)):
			goal = at
			break
		far -= 0.5
	var time := maxf(from.distance_to(goal) / w.n(id, "hiz", 13.0), 0.15)
	w.live.append({"tur": "tunel", "id": id, "pos": from, "bas": from, "son": goal, "left": time, "sure": time, "yas": 0.0, "sonraki": 0.0})
	w._carry(true)
	w.book.vitals.invulnerable = maxf(w.book.vitals.invulnerable, time + 0.25)

static func step(w: RefCounted, e: Dictionary, delta: float, _hero: Vector3) -> bool:
	e["yas"] += delta
	e["pos"] = (e["bas"] as Vector3).lerp(e["son"], clampf(e["yas"] / e["sure"], 0.0, 1.0))
	if w.book.player:
		w.book.player.position = e["pos"]
	e["sonraki"] -= delta
	if e["sonraki"] <= 0.0:
		e["sonraki"] = 0.05
		w.book.acted.emit("kazar", e["pos"], {"id": e["id"], "yon": (e["son"] - e["bas"] as Vector3).normalized()})
	return true

static func close(w: RefCounted, e: Dictionary, why: String) -> void:
	w._carry(false)
	if why != "bit":
		return
	var at: Vector3 = e["son"]
	if w.book.player:
		if w.book.room and not w.book.room.is_walkable(at): # Üstü bu arada çöktü.
			at = w.book.room.nearest_safe(at)
		w.book.player.position = at
	e["pos"] = at
	w.strike(e["id"], at, w.book.reach(e["id"]), w.damage(e["id"], e))
	w.book.acted.emit("cikar", at, {"id": e["id"], "yari": w.book.reach(e["id"])})
	w.book.landed.emit(at, w.book.reach(e["id"]), "patlama")

# --- Alanın ek huyları ---

## true: alanın kendi süreli vuruşu işlemez.
static func field(w: RefCounted, e: Dictionary, delta: float) -> bool:
	var s: Dictionary = w.book.skills[e["id"]]
	if s.has("engel"):
		_wall(w, e["pos"])
	if s.has("giremez"):
		_keep_out(w, e["pos"], w.book.reach(e["id"]) * 0.97, PUSH * delta, true)
	if not s.has("tek"):
		return false
	if not e.has("vurdu"):
		e["vurdu"] = true
		_once(w, e)
		heave(w, e["id"], e["pos"], w.book.reach(e["id"]))
	if s.has("gom"):
		e["sonraki"] -= delta
		if e["sonraki"] <= 0.0:
			e["sonraki"] = GRAVE_STEP
			_bury(w, e)
	return true

## Aynı çizgideki parçalar aynı canavara bir kez vurur (`grup`).
static func _once(w: RefCounted, e: Dictionary) -> void:
	var swarm: RefCounted = w.book.swarm
	var struck: Array = e.get("grup", [])
	var hits := 0
	for i in range(swarm.count() - 1, -1, -1):
		var gap := Vector2(swarm.pos[i].x - e["pos"].x, swarm.pos[i].z - e["pos"].z).length()
		if swarm.falling[i] > 0.0 or gap > w.book.reach(e["id"]) + swarm.girth(i) or struck.any(func(m: Dictionary) -> bool: return is_same(m, swarm.mind[i])):
			continue
		struck.append(swarm.mind[i])
		w.touch(e["id"], i, w.damage(e["id"], e), e["pos"])
		hits += 1
	if hits > 0:
		w.book.acted.emit("alan_vur", e["pos"], {"id": e["id"], "yari": w.book.reach(e["id"])})

## Zemini kırabilen yetenek: çöken bölgede karolar uyarı verir, sonra düşer.
static func heave(w: RefCounted, id: String, at: Vector3, radius: float) -> void:
	if w.book.skills[id].has("catlat") and w.book.room and w.book.room.has_method("crack"):
		w.book.room.crack(at, radius)

static func _bury(w: RefCounted, e: Dictionary) -> void:
	var swarm: RefCounted = w.book.swarm
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.falling[i] > 0.0 or swarm.boss_index() == i or swarm.mind[i].has("dokunulmaz") or swarm.pos[i].distance_to(e["pos"]) > w.book.reach(e["id"]):
			continue
		if swarm.hp[i] <= swarm.full_hp(swarm.kind[i], swarm.champion[i]) * w.n(e["id"], "gom"):
			w.book.acted.emit("gomulur", swarm.pos[i], {"id": e["id"]})
			swarm.wound(i, swarm.hp[i] + 1.0)

## Mezar taşı: canavar içinden geçemez, gelen mermi taşta kalır.
static func _wall(w: RefCounted, at: Vector3) -> void:
	_keep_out(w, at, STONE, 9.0, false)
	var shots: Array = w.book.swarm.shots
	for k in range(shots.size() - 1, -1, -1):
		var gap: Vector3 = shots[k]["pos"] - at
		if Vector2(gap.x, gap.z).length() < STONE and gap.y < 1.5:
			w.book.acted.emit("carpma", shots[k]["pos"], {"id": "", "tas": true})
			shots.remove_at(k)

static func _keep_out(w: RefCounted, at: Vector3, radius: float, most: float, common: bool) -> void:
	var swarm: RefCounted = w.book.swarm
	for i: int in swarm.count():
		if swarm.falling[i] > 0.0 or swarm.boss_index() == i or (common and swarm.champion[i] > 0):
			continue
		var off := Vector3(swarm.pos[i].x - at.x, 0, swarm.pos[i].z - at.z)
		if off.length() >= radius:
			continue
		var next: Vector3 = swarm.pos[i] + (off.normalized() if off.length() > 0.02 else Vector3.RIGHT) * minf(radius - off.length(), most)
		if swarm.ground.is_walkable(next) and not swarm.ground.is_blocked(next):
			swarm.pos[i] = next

# --- İşaretlenenin ardından ---

static func _named(what: String, _at: Vector3, data: Dictionary, w: RefCounted) -> void:
	if what != "kullan" or not w.book.skills.get(data.get("id", ""), {}).has("olunce"):
		return
	var swarm: RefCounted = w.book.swarm
	var names: Array = w.get_meta("adlar")
	for i: int in swarm.count():
		if swarm.fx[i].has("isaret") and swarm.pos[i].distance_to(data["yer"]) <= w.book.reach(data["id"]) + swarm.girth(i):
			names.append(swarm.mind[i])
	w.set_meta("ad_veren", data["id"])

static func _laid(at: Vector3, data: Dictionary, _fell: bool, w: RefCounted) -> void:
	var names: Array = w.get_meta("adlar")
	for k in range(names.size() - 1, -1, -1):
		if w.book.swarm.mind.any(func(m: Dictionary) -> bool: return is_same(m, names[k])):
			continue
		names.remove_at(k)
		if not "isaret" in data.get("etkiler", []):
			continue
		var id: String = w.get_meta("ad_veren")
		var gift: Dictionary = w.book.skills[id]["olunce"]
		w.book.vitals.heal(w.book.vitals.max_hp * float(gift["iyilestir"]))
		if w.has_meta("kaynak"):
			w.get_meta("kaynak").add_soil(int(gift["toprak"]))
		w.book.acted.emit("yatar", at, {"id": id})

# --- Daha Değil ---

## Ölümcül darbe: `dirilt` süren güçlenme biter, kahraman kalkar. Karşılanan miktarı döndürür.
static func defy(w: RefCounted, amount: float, held: float) -> float:
	if amount - held < w.book.vitals.hp:
		return held
	for e: Dictionary in w.live:
		if e["tur"] == "guclen" and w.book.skills[e["id"]].has("dirilt") and e["left"] > 0.0:
			e["left"] = 0.0
			w.book.vitals.hp = maxf(w.book.vitals.hp, w.book.vitals.max_hp * w.n(e["id"], "dirilt"))
			w.book.vitals.invulnerable = 1.4
			w.book.acted.emit("kalkar", w.book.player.position if w.book.player else Vector3.ZERO, {"id": e["id"]})
			return amount
	return held

## Alay: ikişerli iki sıra, kahramanın önünde, adım adım.
static func march(w: RefCounted, e: Dictionary, hero: Vector3) -> Vector3:
	var face: Vector2 = w.book.player.facing if w.book.player else Vector2.DOWN
	var way := Vector3(face.x, 0, face.y)
	return hero + way * (2.7 - 1.3 * (int(e["sira"]) / 2)) + way.cross(Vector3.UP) * (0.75 if int(e["sira"]) % 2 == 0 else -0.75)
