extends RefCounted
## Öbeğin ortak aklı (GDD 03): sıra, kuşatma, tek kalınca haber verme, uyanma zinciri, tuzaktan sakınma. Sayılar `denge.json: akil`. `s`: sürü, `i`: sıra.

const Harm := preload("res://game/scripts/enemies/harm.gd")
const Status := preload("res://game/scripts/skills/status.gd")

static var _rules := {}

static func rules() -> Dictionary:
	if _rules.is_empty():
		_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["akil"]
	return _rules

static func pack_of(s: RefCounted, id: int) -> Dictionary:
	if not s.packs.has(id):
		s.packs[id] = {"ilk": 0, "sag": 0, "uyuyan": 1, "sira": 0.0, "tuzak": {}, "nisan": 0}
	return s.packs[id]

## Kare başında bir kez: öbeklerin sayımı, saldırı sırası, haber zinciri.
static func survey(s: RefCounted, delta: float, hero: Vector3) -> void:
	if s.packs.has(-9): # -9: kahramanın son yeri.
		s.hero_way = s.hero_way.lerp((hero - s.packs[-9]["yer"] as Vector3) / maxf(delta, 0.001), minf(delta * 8.0, 1.0)).limit_length(9.0)
	s.packs[-9] = {"yer": hero, "sag": 0, "uyuyan": 0}
	for id: int in s.packs:
		s.packs[id]["sag"] = 0
		s.packs[id]["uyuyan"] = 0
	var near := {} ## Öbek -> uyanık dövüşçüler.
	for i: int in s.count():
		var m: Dictionary = s.mind[i]
		if not m.is_empty():
			_fade(s, i, m, delta)
		if s.pack[i] < 0 or s.falling[i] > 0.0:
			continue
		var p := pack_of(s, s.pack[i])
		p["sag"] += 1
		if s.awake[i] == 0:
			p["uyuyan"] += 1
		elif s.defs[s.kind[i]].get("taktik", "") == "kusat":
			near.get_or_add(s.pack[i], []).append(i)
	for id: int in near:
		_deal(s, s.packs[id], near[id], delta, hero)
	for id: int in s.packs.keys():
		var p: Dictionary = s.packs[id]
		if id < 0:
			continue
		p["ilk"] = maxi(p["ilk"], p["sag"])
		p["ofke"] = maxf(float(p.get("ofke", 0.0)) - delta, 0.0)
		p["yaylim"] = maxf(float(p.get("yaylim", 0.0)) - delta, 0.0)
		if p.has("haber"):
			p["haber"] -= delta
			if p["haber"] <= 0.0:
				p.erase("haber")
				wake(s, id, false)

## Geçici haller: coşku, vampirin emdiği can.
static func _fade(s: RefCounted, i: int, m: Dictionary, delta: float) -> void:
	if m.has("cosku"):
		m["cosku"] -= delta
		if m["cosku"] <= 0.0:
			m.erase("cosku")
	if m.has("sifa"):
		s.hp[i] = minf(s.hp[i] + m["sifa"], m["tam"])
		m.erase("sifa")
		s.did.emit("emdi", s.pos[i], {})

## Sıra dağıtır: birkaçı saldırır, ötekiler çevrede halka kurup kaçış yolunu tutar.
static func _deal(s: RefCounted, p: Dictionary, who: Array, delta: float, hero: Vector3) -> void:
	p["sira"] -= delta
	if who.any(func(i: int) -> bool: return s.mind[i].has("degdi")):
		p["sira"] = minf(p["sira"], float(rules()["vurus_sonrasi_sn"]))
	if p["sira"] > 0.0:
		return
	p["sira"] = float(rules()["sira_sn"])
	# Az önce vuran sıranın sonuna geçer; yoksa yakındaki öne.
	who.sort_custom(func(a: int, b: int) -> bool:
		return s.pos[a].distance_squared_to(hero) + (400.0 if s.mind[a].has("degdi") else 0.0) < s.pos[b].distance_squared_to(hero) + (400.0 if s.mind[b].has("degdi") else 0.0))
	var most := int(rules()["saldiran"])
	for n in who.size():
		var m: Dictionary = s.mind[who[n]]
		m.erase("degdi")
		m["sira"] = n < most or s.champion[who[n]] > 0
	# Halkadakiler şimdiki açılarına göre eşit aralıkla dizilir: yer değiştirip durmazlar.
	var ring := who.filter(func(i: int) -> bool: return not s.mind[i]["sira"])
	var turn := func(i: int) -> float: return atan2(-(s.pos[i].z - hero.z), s.pos[i].x - hero.x)
	ring.sort_custom(func(a: int, b: int) -> bool: return turn.call(a) < turn.call(b))
	for n in ring.size():
		s.mind[ring[n]]["yer"] = turn.call(ring[0]) + TAU * n / ring.size()

## Yakın dövüşçü: sırası gelen atılır, gelmeyen halkada bekler.
static func melee(s: RefCounted, i: int, delta: float, hero: Vector3) -> void:
	var m: Dictionary = s.mind[i]
	var p := pack_of(s, s.pack[i])
	if m.has("fener") and _spite(s, i, delta, hero):
		return
	if p["sag"] == 1 and p["ilk"] >= int(rules()["kacan_obek"]) and not m.has("cesur") and s.champion[i] == 0:
		if _flee(s, i, delta, hero):
			return
	if m.get("sira", true):
		s.walk(i, delta, hero, float(rules()["atilma_hizi"]))
		return
	var gap: float = s.pos[i].distance_to(hero)
	var goal: Vector3 = hero + Vector3.RIGHT.rotated(Vector3.UP, m["yer"]) * float(rules()["halka_m"])
	if gap > float(rules()["halka_m"]) + 3.0:
		s.walk(i, delta, hero, 1.0)
	elif s.pos[i].distance_to(goal) > 0.5:
		# Kahramanın içinden değil, çevresinden dolaşır.
		var way: Vector3 = goal - s.pos[i]
		var out: Vector3 = s.pos[i] - hero
		if gap < float(rules()["halka_m"]) * 0.8 and way.dot(out) < 0.0:
			goal = s.pos[i] + out.normalized().rotated(Vector3.UP, 1.1 if out.cross(way).y > 0.0 else -1.1) * 2.0
		s.walk(i, delta, goal, 0.9)
	else:
		s.walk(i, delta, s.pos[i], 1.0)

## Tek kalan en yakın öbeğe koşar ve onu uyandırır; başka öbek yoksa köşeye sıkışmış gibi dövüşür.
static func _flee(s: RefCounted, i: int, delta: float, hero: Vector3) -> bool:
	var m: Dictionary = s.mind[i]
	if not m.has("kac"):
		var best := -1
		var reach := float(rules()["yardim_m"])
		for j: int in s.count():
			if s.pack[j] != s.pack[i] and s.pack[j] >= 0 and s.home[j].distance_to(s.pos[i]) < reach:
				reach = s.home[j].distance_to(s.pos[i])
				best = s.pack[j]
		if best < 0:
			m["cesur"] = true
			return false
		m["kac"] = best
		m["kac_sn"] = float(rules()["kacis_sn"])
		s.did.emit("kac", s.pos[i], {"id": s.kind[i]})
	m["kac_sn"] -= delta
	for j: int in s.count():
		if s.pack[j] == m["kac"]:
			if s.pos[i].distance_to(s.pos[j]) <= 4.0:
				s.did.emit("cagir", s.pos[i], {"id": s.kind[i]})
				s.pack[i] = m["kac"]
				wake(s, m["kac"], false)
				pack_of(s, m["kac"])["ofke"] = float(rules()["ofke_sn"])
				break
			if m["kac_sn"] > 0.0:
				s.walk(i, delta, s.pos[j], 1.35)
				return true
			break
	m.erase("kac")
	m["cesur"] = true
	return false

## Işığı sevmeyen Tümsek, uyanınca yakındaki feneri devirir: karanlık onların tarafındadır.
static func _spite(s: RefCounted, i: int, delta: float, hero: Vector3) -> bool:
	var m: Dictionary = s.mind[i]
	var lamp: Dictionary = m["fener"]
	var at: Vector3 = lamp["at"]
	if s.world == null or lamp.has("kirik") or lamp.has("sonuk") or s.pos[i].distance_to(hero) < 2.2:
		m.erase("fener")
		return false
	if s.pos[i].distance_to(at) < 0.95:
		s.world.topple(lamp, at - s.pos[i])
		s.did.emit("fener", at, {"id": s.kind[i]})
		m.erase("fener")
		return false
	s.walk(i, delta, at, 1.2)
	return true

## Uzaklaşan kahramanın peşini bırakır mı? Yardıma çağrılan öbek bir süre bırakmaz.
static func forgets(s: RefCounted, i: int) -> bool:
	return not s.defs[s.kind[i]].has("unutmaz") and not s.mind[i].has("gizli") and not s.mind[i].has("kac") and not s.mind[i].has("heykel") and not s.mind[i].has("sicrar") and pack_of(s, s.pack[i]).get("ofke", 0.0) <= 0.0

static func sleep(s: RefCounted, i: int, delta: float, distance: float) -> void:
	var data: Dictionary = s.defs[s.kind[i]]
	if distance <= float(data.get("uyanma_m", s.WAKE)):
		wake(s, s.pack[i])
	elif data.get("davranis", "") != "gomulu":
		if s.look[i].get("gorunmez", false): # Ekran dışında uyuyan seyrek yürür; uyanma her karede sınanır.
			var gap := int(rules()["uyku_aralik"])
			if (s.beat + i) % gap != 0:
				return
			delta *= gap
		if not s.Act2.rests(s, i, delta):
			s.walk(i, minf(delta, float(rules()["uyku_adim_sn"])), s.home[i], 0.6)

## Öbek uyanır. `loud`: sesi yakın öbekler de duyar; zincir bir halkadan öteye gitmez.
static func wake(s: RefCounted, id: int, loud := true) -> void:
	if id < 0 or pack_of(s, id)["uyuyan"] == 0:
		return
	s.packs[id]["uyuyan"] = 0
	var first := -1
	for i: int in s.count():
		if s.pack[i] == id and s.awake[i] == 0:
			s.awake[i] = 1
			first = i if first < 0 else first
	if first < 0: return
	s.did.emit("uyan", s.pos[first], {"id": s.kind[first]})
	_pick_lamp(s, id, first)
	if not loud:
		return
	for i: int in s.count():
		var other: int = s.pack[i]
		if other >= 0 and other != id and s.awake[i] == 0 and s.pos[i].distance_to(s.pos[first]) <= float(rules()["haber_m"]):
			var p := pack_of(s, other)
			if not p.has("haber"):
				p["haber"] = float(rules()["haber_sn"]) * s.rng.randf_range(0.8, 1.4)

static func _pick_lamp(s: RefCounted, id: int, first: int) -> void:
	var likes: bool = s.world != null and s.defs[s.kind[first]].get("taktik", "") == "kusat" and s.rng.randf() < float(rules()["fener_sans"])
	var lamp: Dictionary = s.world.lamp_near(s.pos[first], float(rules()["fener_m"])) if likes else {}
	if lamp.is_empty():
		return
	var best := first
	for i: int in s.count():
		if s.pack[i] == id and s.pos[i].distance_to(lamp["at"]) < s.pos[best].distance_to(lamp["at"]):
			best = i
	s.mind[best]["fener"] = lamp

## Önü kapalıysa (sütun, boşluk, bildiği tuzak) yana sapar; tarafını hatırlar, titremez.
static func around(s: RefCounted, i: int, way: Vector3) -> Vector3:
	if s.defs[s.kind[i]].has("ucar") or _free(s, i, way):
		return way
	var m: Dictionary = s.mind[i]
	var side: float = m.get_or_add("yan", 1.0 if s.rng.randf() < 0.5 else -1.0)
	for sign: float in [side, -side]:
		for turn: float in [0.6, 1.2, 1.8]:
			var other := way.rotated(Vector3.UP, turn * sign)
			if _free(s, i, other):
				m["yan"] = sign
				return other
	return Vector3.ZERO

static func _free(s: RefCounted, i: int, way: Vector3) -> bool:
	var at: Vector3 = s.pos[i] + way * 0.85
	if not s.ground.is_walkable(at) or not s.ground.is_walkable(s.pos[i] + way * 0.4):
		return false
	return s.world == null or not s.packs.has(s.pack[i]) or not s.packs[s.pack[i]]["tuzak"].has(s.world.tile_at(at))

## Çalıştığını gören öbek o tuzağın yerini öğrenir.
static func learn_trap(s: RefCounted, tile: int, at: Vector3) -> void:
	for i: int in s.count():
		if s.pack[i] >= 0 and s.awake[i] and s.pos[i].distance_to(at) <= float(rules()["tuzak_gorme_m"]):
			pack_of(s, s.pack[i])["tuzak"][tile] = true

## Yeri ve anı önceden belli darbe. `what`: olay adı (görüntü uyarıyı çizer).
static func omen(s: RefCounted, what: String, at: Vector3, radius: float, time: float, damage: float, how := {}) -> void:
	s.omens.append({"ad": what, "pos": Vector3(at.x, 0, at.z), "yari": radius, "left": time, "hasar": damage, "nasil": how})
	s.did.emit("uyari", at, {"ad": what, "yari": radius, "sure": time})

static func move_omens(s: RefCounted, delta: float, hero: Vector3, best: float) -> float:
	for n in range(s.omens.size() - 1, -1, -1):
		var o: Dictionary = s.omens[n]
		o["left"] -= delta
		if o["left"] <= 0.0:
			s.omens.remove_at(n)
			if Vector2(o["pos"].x - hero.x, o["pos"].z - hero.z).length() <= o["yari"]:
				best = Harm.heavier(s, best, o["hasar"], o["nasil"])
			if o["ad"] in ["kok_darbe", "balyoz", "kazik"]: # Boss darbesi: yıkım ve sarsıntı da duyar.
				s.slammed.emit(o["pos"], o["yari"])
			s.did.emit(o["ad"], o["pos"], {"yari": o["yari"], "id": o.get("id", "")})
	return best
