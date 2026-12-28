extends RefCounted
## 3. bölümün uzaktan dövüşenleri (GDD 17): Kanarya (şarkısı uyuyanı uyandırır, soğuk nefesi sersemletir), Sarkıt (tavandan iner, kule olur).

# --- Kanarya ---

## Ötmeyi kimse bitirtmedi: 1,4 saniyelik şarkı sürerken vurulursa susar. Uyuyan öbek yoksa boşuna ötmez.
static func canary(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var song: Dictionary = data["hamleler"][0]
	var gust: Dictionary = data["hamleler"][1]
	m["sarki"] = float(m.get("sarki", 1.2)) - delta
	m["nefes"] = float(m.get("nefes", 0.8)) - delta
	if s.Moves.step(s, i, delta, hero):
		return
	if m["sarki"] <= 0.0:
		var heard := sleepers(s, s.pos[i], float(song["yaricap"]))
		m["sarki"] = float(song["bekleme"]) if not heard.is_empty() else 1.0
		if not heard.is_empty():
			s.Moves.begin(s, i, song, hero)
			return
	if m["nefes"] <= 0.0 and s.pos[i].distance_to(hero) <= float(gust["menzil"]) * 0.85 and s.Brain.sees(s, s.pos[i], hero):
		m["nefes"] = float(gust["bekleme"])
		s.timer[i] = maxf(s.timer[i], 1.2)
		s.Moves.begin(s, i, gust, hero)
		return
	s.Brain._shooter(s, i, delta, hero, data)

## Yarıçapta uyuyan üyesi olan öbekler.
static func sleepers(s: RefCounted, at: Vector3, reach: float) -> Array[int]:
	var out: Array[int] = []
	for j: int in s.count():
		if s.awake[j] == 0 and s.pack[j] >= 0 and not out.has(s.pack[j]) and s.pos[j].distance_to(at) <= reach:
			out.append(s.pack[j])
	return out

# --- Sarkıt ---

enum { TAVAN, GOLGE, YER }

## Tavanda dua eder. Altından geçenin önüne iner: gölgesi büyür, düşer, orada kalır ve üçlü buz atar.
static func sister(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var rule: Dictionary = data["tavan"]
	if not m.has("gizli") and s.phase[i] == TAVAN: # Sonradan doğan (çağrılan, bölünen) zaten yerdedir.
		s.phase[i] = YER
	match s.phase[i]:
		TAVAN:
			if s.pos[i].distance_to(hero) <= float(rule["uyan"]):
				var spot: Vector3 = s.pos[i] + (hero - s.pos[i] as Vector3).limit_length(float(rule["kayma"]))
				if s.ground.is_walkable(spot) and not s.ground.is_blocked(spot):
					s.pos[i] = Vector3(spot.x, 0, spot.z)
					s.home[i] = s.pos[i]
				s.phase[i] = GOLGE
				m["evre"] = float(rule["uyari"])
				s.Moves.area(s, i, m, "sarkit_iner", s.pos[i], float(rule["yaricap"]), m["evre"], 1.0, {"tur": "buz", "etki": {"sersem": [1.0, 0.5]}})
				s.did.emit("tavan_catlar", s.pos[i], {"id": s.kind[i], "sure": m["evre"]})
		GOLGE:
			m["evre"] -= delta
			var fall := float(rule["dusus"])
			if m["evre"] <= fall:
				m["boy"] = 1.0
				m.erase("klip_an")
				s.pos[i].y = 9.0 * pow(maxf(m["evre"], 0.0) / fall, 2.0)
			if m["evre"] <= 0.0:
				s.pos[i].y = 0.0
				m.erase("gizli")
				m.erase("dokunulmaz")
				s.phase[i] = YER
				s.Moves.play(m, "fall", 0.35)
				s.timer[i] = 0.9
		YER:
			_triple(s, i, delta, hero, data)

static func _triple(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var spread := func(way: Vector3) -> Array:
		var out: Array = []
		for n in int(data["yelpaze"]):
			out.append(way.rotated(Vector3.UP, deg_to_rad(float(data["yelpaze_aci"])) * (float(n) / (int(data["yelpaze"]) - 1) - 0.5)))
		return out
	if m.has("nisan"):
		m["nisan"] -= delta
		if m["nisan"] <= 0.0:
			m.erase("nisan")
			for way: Vector3 in spread.call(s.aim[i]):
				s.Brain.shoot(s, i, way, {}, {"left": 1.2})
			s.did.emit("buz_atar", s.pos[i], {"id": s.kind[i]})
	if s.Moves.playing(m, delta) or m.has("nisan"):
		return
	m.erase("yon")
	if s.timer[i] <= 0.0 and s.pos[i].distance_to(hero) <= float(data["menzil"]) * 1.1 and s.Brain.sees(s, s.pos[i], hero):
		s.timer[i] = float(data["atis_bekleme"]) * s.rng.randf_range(0.9, 1.15)
		s.aim[i] = s.Moves.flat_way(s.pos[i], hero)
		m["yon"] = s.aim[i]
		m["nisan"] = float(data["nisan_sn"])
		s.Moves.play(m, "attack", 0.8)
		for way: Vector3 in spread.call(s.aim[i]):
			s.Moves.path(s, s.pos[i] + way * 0.5, way, float(data["menzil"]), 0.45, m["nisan"], m)
		s.did.emit("nisan_alir", s.pos[i], {"id": s.kind[i]})
