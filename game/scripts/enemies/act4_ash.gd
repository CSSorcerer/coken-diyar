extends RefCounted
## 4. bölümün yananları (GDD 17): Kül Kâtibi (beş mektupluk yelpaze), Cüruf (ardında köz bırakır, ölünce iki yarısı ayrılır).
## Köz lekeleri bölge defterindedir: `s.packs[-7]["koz"]`; act4_view.gd çizer.

const Status := preload("res://game/scripts/skills/status.gd")
const MOST := 36 ## Aynı anda yanan leke.

## Bölgenin 4. perde defteri: köz lekeleri, kulenin tıkı. Bölge değişince `packs` ile birlikte silinir.
static func book(s: RefCounted) -> Dictionary:
	if not s.packs.has(-7):
		s.packs[-7] = {"koz": [], "saat": 0.0, "yak": 0.0}
	return s.packs[-7]

# --- Kül Kâtibi ---

## Ezberinden okur: beş mektubun yolu önce yerde yanar, sonra hepsi birden uçar. Siperini ve yer değiştirmesini Gözcü'nün aklından alır (brain.gd).
static func scribe(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	m["okur_sn"] = float(m.get_or_add("okur_sn", s.rng.randf_range(0.7, 1.8))) - delta
	if s.Act3.Act4.aimed(s, i, delta):
		for way in fan(s.aim[i], data):
			s.Brain.shoot(s, i, way, {}, {"left": float(data["menzil"]) * 1.15 / float(data["mermi_hizi"]), "cizim": "kul_mektup"})
		s.did.emit("yelpaze_atar", s.pos[i], {"id": s.kind[i], "yon": s.aim[i]})
	if s.Moves.playing(m, delta):
		return
	m.erase("yon")
	if m["okur_sn"] <= 0.0 and s.pos[i].distance_to(hero) <= float(data["menzil"]) and s.Brain.sees(s, s.pos[i], hero):
		m["okur_sn"] = float(data["atis_bekleme"]) * s.rng.randf_range(0.9, 1.15)
		s.aim[i] = s.Moves.flat_way(s.pos[i], hero)
		m["yon"] = s.aim[i]
		m["nisan"] = float(data["nisan_sn"])
		s.Moves.play(m, "attack", 0.75)
		for way in fan(s.aim[i], data):
			s.Moves.path(s, s.pos[i] + way * 0.5, way, float(data["menzil"]), 0.42, m["nisan"], m)
		s.did.emit("nisan_alir", s.pos[i], {"id": s.kind[i]})
		return
	s.timer[i] = 1.0 # Atışı kendi yapar; yalnız yürüyüş ve siper buradan.
	s.Brain._shooter(s, i, delta, hero, data)

static func fan(way: Vector3, data: Dictionary) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for n in int(data["yelpaze"]):
		out.append(way.rotated(Vector3.UP, deg_to_rad(float(data["yelpaze_aci"])) * (float(n) / (int(data["yelpaze"]) - 1) - 0.5)))
	return out

# --- Cüruf ---

static func slag(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("bolunur"):
		m["bolunur"] -= delta
		if m["bolunur"] <= 0.0:
			_halves(s, i, data["olunce_bol"])
		return
	if s.Moves.playing(m, delta):
		return
	s.Act3.close_in(s, i, delta, hero)
	var rule: Dictionary = data["iz_birak"]
	m["iz"] = float(m.get_or_add("iz", float(rule["ara"]))) - delta
	if m["iz"] <= 0.0 and s.pos[i].distance_to(hero) < 14.0:
		m["iz"] = float(rule["ara"])
		ember(s, s.pos[i], float(rule["yaricap"]) * float(m.get("boy", 1.0)), float(rule["sure"]), rule["etki"])

static func ember(s: RefCounted, at: Vector3, wide: float, time: float, how: Dictionary) -> void:
	var list: Array = book(s)["koz"]
	if list.size() >= MOST:
		list.pop_front()
	list.append({"pos": Vector3(at.x, 0, at.z), "yari": wide, "left": time, "tam": time, "etki": how, "tohum": s.rng.randf()})

## Közler söner; üstünde duran yanar. Altındaki karo düşen köz de düşer.
static func tick(s: RefCounted, delta: float, hero: Vector3) -> void:
	if not s.packs.has(-7):
		return
	var b := book(s)
	b["yak"] = float(b["yak"]) - delta
	for n in range(b["koz"].size() - 1, -1, -1):
		var k: Dictionary = b["koz"][n]
		k["left"] -= delta
		if k["left"] <= 0.0 or not s.ground.is_walkable(k["pos"]):
			b["koz"].remove_at(n)
		elif b["yak"] <= 0.0 and Vector2(k["pos"].x - hero.x, k["pos"].z - hero.z).length() <= float(k["yari"]) + 0.15:
			b["yak"] = 0.7 # Üst üste yığılmasın: adımını çeken az yanar.
			s.breath.append(k["etki"])
			s.did.emit("koz_yakar", hero, {"id": "ENM_034"})

## Ölmez, ayrılır: iki yarı kopana dek dokunulmaz (`split` klibi), sonra her yarı kendi gözüyle kalkar. Yalnız ilk nesil bölünür.
static func parts(s: RefCounted, i: int) -> bool:
	var rule: Dictionary = s.defs[s.kind[i]].get("olunce_bol", {})
	var m: Dictionary = s.mind[i]
	if rule.is_empty() or m.has("sil") or int(m.get("nesil", 0)) >= int(rule["nesil"]) or m.has("kopya"):
		return false
	if m.has("bolunur"):
		return true
	s.fx[i].clear()
	s.awake[i] = 1 # Uykusunda yanan da ayrılır.
	s.hp[i] = 1.0
	m.merge({"bolunur": float(rule["sure"]), "gizli": true, "dokunulmaz": true}, true)
	s.Moves.play(m, "split", 99.0)
	s.did.emit("ayrilir", s.pos[i], {"id": s.kind[i], "yuz": s.look[i].get("face", 0.0), "boy": s.look[i].get("size", 1.0)})
	return true

static func _halves(s: RefCounted, i: int, rule: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var side := Vector3.RIGHT.rotated(Vector3.UP, float(s.look[i].get("face", 0.0)))
	var size: float = float(m.get("boy", 1.0)) * float(rule["olcek"])
	var pay: Dictionary = s.Traits.estate(s, i)
	for n in int(rule["adet"]):
		var at: Vector3 = s.pos[i] + side * float(rule["ara_m"]) * float(s.look[i].get("size", 1.0)) * (2.0 * n / maxf(int(rule["adet"]) - 1, 1.0) - 1.0)
		if not s.ground.is_walkable(at) or s.ground.is_blocked(at):
			at = s.pos[i]
		if s.spawn(s.kind[i], at, 0.0, s.pack[i]):
			var j: int = s.count() - 1
			s.awake[j] = 1
			s.hp[j] = float(m["tam"]) * float(rule["can"])
			s.mind[j].merge({"tam": s.hp[j], "boy": size, "nesil": int(m.get("nesil", 0)) + 1, "cesur": true, "vurus_kat": float(rule["hasar"])}, true)
			s.Traits.inherit(s, j, pay)
			if s.look[i].has("face"):
				s.look[j]["face"] = s.look[i]["face"]
	if pay["adet"] > 0:
		m["dagitti"] = true
	s.look[i]["bolundu"] = true
	s.look[i]["sakla"] = 0.0 # Geriye gövde kalmaz: iki yarısı yürür.
	m["sil"] = true
	s.did.emit("bolun", s.pos[i], {"id": s.kind[i]})
