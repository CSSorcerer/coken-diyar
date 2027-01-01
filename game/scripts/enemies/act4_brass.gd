extends RefCounted
## Kulenin saatten çıkanları (GDD 17): Tıkırdak (hepsi aynı anda yürür, aynı anda durur), Saniye Kolu (kılıç duruşunda savuşturur, kırpılıp saplar), İmzasız (sarılır).

const Ash := preload("res://game/scripts/enemies/act4_ash.gd")

# --- Tıkırdak ---

## Kulenin tıkı: tek saat bütün sürü içindir. Vuruş değişince bir kez duyurulur.
static func beat(s: RefCounted, delta: float, hero: Vector3) -> void:
	if not s.packs.has(-7) or not s.packs[-7].has("tik"):
		return
	var b: Dictionary = s.packs[-7]
	var rule: Dictionary = b["tik"]
	var whole := float(rule["yuru"]) + float(rule["dur"])
	b["saat"] = float(b["saat"]) + delta
	var now := int(b["saat"] / whole) * 2 + int(fmod(b["saat"], whole) >= float(rule["yuru"]))
	if now == int(b.get("vurus", -1)):
		return
	b["vurus"] = now
	var near := -1
	for i: int in s.count():
		if s.awake[i] and s.defs[s.kind[i]].get("akil", "") == "tik" and (near < 0 or s.pos[i].distance_to(hero) < s.pos[near].distance_to(hero)):
			near = i
	if near >= 0:
		s.did.emit("tik" if now % 2 == 0 else "tak", s.pos[near], {"id": s.kind[near]})

## Tek vuruşlar yürüyüş, çiftler duruş. Yönü adımın başında kilitlenir: yandan kaçılır. Dururken ısırmaz: vurma zamanıdır.
## Benzersiz (Çeyrek Kala) dört saniyede bir üç adımı birden atar; yolu önceki duruşta yanar.
static func ticker(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var b := Ash.book(s)
	if not b.has("tik"):
		b["tik"] = data["tik"]
		b["vurus"] = 1
	var turn: int = b.get("vurus", 1)
	var leap: Dictionary = data["tik"]["uclu"]
	m["uclu"] = float(m.get("uclu", leap["bekleme"])) - delta
	if turn != int(m.get("vurus", -1)):
		m["vurus"] = turn
		m.erase("klip_sn")
		var to: Vector3 = s.Moves.flat_way(s.pos[i], hero + s.hero_way * 0.25)
		if turn % 2 == 0:
			m.erase("durur")
			m["adim"] = 1.0
			if m.has("atilir"):
				m.erase("atilir")
				m["adim"] = float(leap["kat"])
				s.did.emit("uc_adim", s.pos[i], {"id": s.kind[i], "yon": s.aim[i]})
			else:
				s.aim[i] = to
			m["yon"] = s.aim[i]
			s.Moves.play(m, "attack" if s.pos[i].distance_to(hero) < 1.5 else "run", 9.0)
		else:
			m["durur"] = true
			m["yon"] = to
			s.Moves.play(m, "pause", 9.0)
			if s.champion[i] == 2 and m["uclu"] <= 0.0 and s.pos[i].distance_to(hero) < 11.0:
				m["uclu"] = float(leap["bekleme"])
				m["atilir"] = true
				s.aim[i] = to
				s.Moves.path(s, s.pos[i], to, float(data["hiz"]) * float(data["tik"]["yuru"]) * float(leap["kat"]), 1.1, float(data["tik"]["dur"]), m)
	if turn % 2 == 0:
		s.walk(i, delta, s.pos[i] + s.aim[i] * 4.0, m.get("adim", 1.0))
	else:
		s.walk(i, delta, s.pos[i], 1.0) # Yalnız birbirlerinden ayrılırlar.

# --- Saniye Kolu ---

## Çevrede yürür; kimi kez durup kılıcını kadranına çeker: o an vurulan darbe geri döner. Sonra kırpılır, yanında belirir ve saplar; ardından açıktır.
static func duel(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var lunge: Dictionary = data["sapla"]
	var guard: Dictionary = data["savustur"]
	if not m.has("hal"):
		_to(m, "yuru", s.rng.randf_range(0.5, float(lunge["bekleme"]) * 0.6))
	s.Moves.playing(m, delta)
	m["hal_sn"] -= delta
	var done: bool = m["hal_sn"] <= 0.0
	match m["hal"]:
		"yuru":
			m.erase("yon")
			var side: float = m.get_or_add("yan_d", 1.0 if s.rng.randf() < 0.5 else -1.0)
			var out: Vector3 = s.Moves.flat_way(hero, s.pos[i])
			s.walk(i, delta, hero + out.rotated(Vector3.UP, 0.6 * side) * float(data["halka_m"]), 1.0)
			if done and s.pos[i].distance_to(hero) <= float(lunge["menzil"]):
				m["yan_d"] = -side
				m["seri"] = int(data["benzersiz_seri"]) if s.champion[i] == 2 else 1
				if s.rng.randf() < float(guard["sans"]):
					_to(m, "durus", float(guard["sure"]))
					m["dokunulmaz"] = true
					m["yon"] = s.Moves.flat_way(s.pos[i], hero)
					m["klip"] = "parry"
					m["klip_an"] = 0.12
					s.did.emit("kilic_kalkar", s.pos[i], {"id": s.kind[i], "sure": guard["sure"]})
				else:
					_wink(s, i)
		"durus":
			m["yon"] = s.Moves.flat_way(s.pos[i], hero)
			if done:
				m.erase("dokunulmaz")
				_wink(s, i)
		"kirp":
			if done:
				_appear(s, i, hero, lunge)
		"sapla":
			if done:
				_stab(s, i, hero, lunge, data)
		"acik":
			if done:
				if int(m.get("seri", 1)) > 1:
					m["seri"] -= 1
					_wink(s, i)
				else:
					_to(m, "yuru", float(lunge["bekleme"]) * s.rng.randf_range(0.6, 1.0))

static func _to(m: Dictionary, what: String, time: float) -> void:
	m["hal"] = what
	m["hal_sn"] = time

## Savuşturma: çelik çınlar; karşılığı beklemeden gelir.
static func parry(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("savurdu"):
		return
	m["savurdu"] = true
	m["hal_sn"] = minf(m["hal_sn"], 0.22)
	s.Moves.play(m, "parry", 0.6)
	s.did.emit("savustur", s.pos[i], {"id": s.kind[i], "yon": m["yon"]})

static func _wink(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	m.erase("savurdu")
	_to(m, "kirp", 0.4)
	s.Moves.play(m, "blink", 0.6)
	s.did.emit("goz_kirpar", s.pos[i], {"id": s.kind[i]})

## Kahramanın yanındaki boş yerde belirir; hattı turuncu yanar, süre dolunca saplar.
static func _appear(s: RefCounted, i: int, hero: Vector3, lunge: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var back: Vector3 = s.Moves.flat_way(s.pos[i], hero).rotated(Vector3.UP, s.rng.randf_range(-1.2, 1.2))
	for turn: float in [0.0, 0.8, -0.8, 1.6, -1.6, 2.4, -2.4, PI]:
		var spot: Vector3 = hero + back.rotated(Vector3.UP, turn) * float(lunge["yer_m"])
		if s.ground.is_walkable(spot) and not s.ground.is_blocked(spot) and s.Brain.sees(s, spot, hero) and (s.solids == null or s.solids.hit(spot, 0.25).is_empty()):
			s.did.emit("belirir", spot, {"id": s.kind[i], "eski": s.pos[i]})
			s.pos[i] = Vector3(spot.x, 0, spot.z)
			break
	var time := float(lunge["uyari"])
	_to(m, "sapla", time)
	s.aim[i] = s.Moves.flat_way(s.pos[i], hero)
	m["yon"] = s.aim[i]
	s.look[i]["face"] = atan2(s.aim[i].x, s.aim[i].z)
	s.look[i]["at"] = s.pos[i] # Koşmadı: ayak izi ve hız sayılmasın.
	s.Moves.play(m, "lunge", 0.9)
	s.Moves.path(s, s.pos[i], s.aim[i], float(lunge["boy"]), float(lunge["en"]), time, m)

static func _stab(s: RefCounted, i: int, hero: Vector3, lunge: Dictionary, data: Dictionary) -> void:
	var way: Vector3 = s.aim[i]
	var off := Vector3(hero.x - s.pos[i].x, 0, hero.z - s.pos[i].z)
	if off.dot(way) > -0.3 and off.dot(way) < float(lunge["boy"]) and absf(off.dot(Vector3(-way.z, 0, way.x))) < float(lunge["en"]) * 0.5 + 0.25:
		s.Act3.strike(s, hero, s.damage_of(i) * float(lunge["hasar"]), data.get("vurus", {}))
	s.did.emit("sapladi", s.pos[i], {"id": s.kind[i], "yon": way, "boy": lunge["boy"]})
	_to(s.mind[i], "acik", float(lunge["acik_sn"]) * (0.35 if int(s.mind[i].get("seri", 1)) > 1 else 1.0))

# --- İmzasız ---

## Müdür çağırır; işi bilmeden gelir. Koşar, sonra düz bir çizgide atılıp sarılır: sarıldığını bir an tutar.
static func unsigned(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var rule: Dictionary = data["atil"]
	m["atil"] = float(m.get_or_add("atil", s.rng.randf_range(0.8, float(rule["bekleme"])))) - delta
	if s.Act3.Act4.aimed(s, i, delta):
		m["atilir"] = float(rule["sure"])
		s.Moves.play(m, "dash", 0.72)
		s.did.emit("atilir", s.pos[i], {"id": s.kind[i], "yon": s.aim[i]})
	if m.has("atilir"):
		_rush(s, i, delta, hero, rule, data)
		return
	if m.has("nisan") or s.Moves.playing(m, delta):
		return
	m.erase("yon")
	var far: float = s.pos[i].distance_to(hero)
	if m["atil"] <= 0.0 and far <= float(rule["menzil"]) and far > 1.2 and s.Brain.sees(s, s.pos[i], hero):
		m["atil"] = float(rule["bekleme"])
		s.aim[i] = s.Moves.flat_way(s.pos[i], hero)
		m["yon"] = s.aim[i]
		m["nisan"] = float(rule["uyari"])
		s.Moves.path(s, s.pos[i], s.aim[i], float(rule["hiz"]) * float(rule["sure"]), 1.0, m["nisan"] + 0.15, m)
		s.did.emit("kollar_acilir", s.pos[i], {"id": s.kind[i]})
		return
	s.Act3.close_in(s, i, delta, hero)

static func _rush(s: RefCounted, i: int, delta: float, hero: Vector3, rule: Dictionary, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	m["atilir"] -= delta
	var next: Vector3 = s.pos[i] + s.aim[i] * float(rule["hiz"]) * delta * (s.land.drag(s.pos[i]) if s.land else 1.0)
	next = s.Moves.sweep(s.ground, s.pos[i], next)
	var reach: bool = Vector2(hero.x - next.x, hero.z - next.z).length() <= s.TOUCH + 0.2
	if reach:
		s.Act3.strike(s, hero, s.damage_of(i) * float(rule["hasar"]), {"tur": "fiziksel", "etki": rule["etki"]})
		s.did.emit("sarilir", hero, {"id": s.kind[i]})
	if reach or m["atilir"] <= 0.0 or s.ground.is_blocked(next) or not s.ground.is_walkable(next):
		m.erase("atilir")
	else:
		s.pos[i] = next
