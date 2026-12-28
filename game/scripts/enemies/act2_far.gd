extends RefCounted
## 2. bölümün uzaktan dövüşenleri (GDD 17): Yitik Güvercin (ışığın çevresinde döner, feneri söndürür), Ödünç Ses (sırtı dönük bekler, çağırıp çeker).

# --- Yitik Güvercin ---

## Tek işareti ışıktır: yakındaki fenerin, yoksa kahramanın fenerinin çevresinde döner. Işıkta duranı daha iyi görür.
static func pigeon(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var reach: float = data["menzil"]
	var gap: float = s.pos[i].distance_to(hero)
	m["ara"] = float(m.get("ara", 0.0)) - delta
	if m["ara"] <= 0.0:
		m["ara"] = 0.5
		m["isik"] = s.world.light_near(s.pos[i], float(data["isik_m"])) if s.world else {}
		m["isikta"] = s.world != null and not (s.world.light_near(hero, float(data["isikta_m"])) as Dictionary).is_empty()
		m["gorur"] = s.Brain.sees(s, s.pos[i], hero)
	if m.has("nisan"):
		m["nisan"] -= delta
		if m["nisan"] <= 0.0:
			m.erase("nisan")
			s.Brain.shoot(s, i, s.aim[i], data.get("vurus", {"tur": "fiziksel"}), {"speed": float(data["mermi_hizi"]) * (1.25 if m["isikta"] else 1.0), "cizim": "zarf"})
			s.did.emit("zarf_atar", s.pos[i], {"id": s.kind[i]})
		s.Moves.playing(m, delta)
		s.walk(i, delta, s.pos[i], 1.0)
		return
	if s.Moves.playing(m, delta):
		return
	var lamp: Dictionary = m["isik"]
	var center: Vector3 = lamp["yer"] if not lamp.is_empty() else hero
	var wide := 1.7 if not lamp.is_empty() else reach * 0.68
	var turn: float = m.get_or_add("yon_d", 1.0 if s.rng.randf() < 0.5 else -1.0)
	var out: Vector3 = s.Moves.flat_way(center, s.pos[i])
	s.walk(i, delta, Vector3(center.x, 0, center.z) + out.rotated(Vector3.UP, 0.7 * turn) * wide, 1.15)
	if not m.has("klip"):
		m["klip"] = "circle"
	if not lamp.is_empty() and s.pos[i].distance_to(Vector3(center.x, 0, center.z)) < 2.6:
		m["pervane"] = float(m.get("pervane", 0.0)) + delta
		if m["pervane"] >= float(data["bogma_sn"]):
			m["pervane"] = 0.0
			m["isik"] = {}
			s.world.smother(lamp)
			s.did.emit("fener_sondur", center, {"id": s.kind[i]})
	if s.timer[i] <= 0.0 and gap <= reach * 1.1 and m["gorur"]:
		s.timer[i] = float(data["atis_bekleme"]) * s.rng.randf_range(0.85, 1.15) * (0.75 if m["isikta"] else 1.0)
		var lead: Vector3 = s.hero_way * gap / float(data["mermi_hizi"]) * (0.7 if m["isikta"] else 0.0)
		s.aim[i] = s.Moves.flat_way(s.pos[i], hero + lead)
		m["nisan"] = float(data["nisan_sn"])
		s.Moves.play(m, "attack", 0.8)
		s.Moves.path(s, s.pos[i] + s.aim[i] * 0.5, s.aim[i], reach + 2.0, 0.5, m["nisan"], m)
		s.did.emit("nisan_alir", s.pos[i], {"id": s.kind[i]})

# --- Ödünç Ses ---

## Uzaktan ses atar; arada durur, tanıdığın birinin sesiyle çağırır ve kendine çeker. Çağırırken ağır darbe alırsa susar.
static func voice(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("kopya"):
		m["kopya"] -= delta
		if m["kopya"] <= 0.0:
			m["sil"] = true
			return
	if m.has("arkadan"): # Yüzünü döner: önü boştur.
		m.erase("arkadan")
		m["cagri"] = 0.5
		s.did.emit("yuzunu_doner", s.pos[i], {"id": s.kind[i]})
	if s.champion[i] == 2 and not m.has("yanki"):
		m["yanki"] = true
		_echo(s, i, data)
	if s.Moves.step(s, i, delta, hero):
		return
	var call: Dictionary = data["hamleler"][0]
	m["cagri"] = float(m.get("cagri", 2.0)) - delta
	if m["cagri"] <= 0.0 and s.pos[i].distance_to(hero) <= float(call["menzil"]) and s.Brain.sees(s, s.pos[i], hero):
		m["cagri"] = float(call["bekleme"]) * s.rng.randf_range(0.9, 1.2)
		s.timer[i] = maxf(s.timer[i], 1.0) # Çağırırken atmaz.
		s.Moves.begin(s, i, call, hero)
		s.did.emit("cagri_sozu", s.pos[i], {"id": s.kind[i], "sure": call["uyari"]})
		return
	s.Brain._shooter(s, i, delta, hero, data)

## Yankı Emine: iki yanıltıcı kopya. Tek darbede dağılırlar, vuramazlar, bir süre sonra solarlar.
static func _echo(s: RefCounted, i: int, data: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		var at: Vector3 = s.pos[i] + Vector3(side * 2.4, 0, 0.6)
		if s.ground.is_walkable(at) and not s.ground.is_blocked(at) and s.spawn(s.kind[i], at, 0.0, s.pack[i]):
			var j: int = s.count() - 1
			s.awake[j] = 1
			s.hp[j] = 1.0
			s.mind[j].merge({"tam": 1.0, "kopya": float(data["yanki_sn"]), "efendi": s.title[i], "cagri": 1.0 + side}, true)
	s.did.emit("yanki", s.pos[i], {"id": s.kind[i]})
