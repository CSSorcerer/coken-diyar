extends RefCounted
## 3. bölümün ağırları (GDD 17): Başıboş Vagon (hücum; rayda hızlanır, kömürü saçılır), Ocak Atı (sıçrar, ardında buz bırakır).

enum { YURU, HAZIRLIK, HUCUM } ## brain.gd ile aynı.
const RAIL_TURN := 0.6 ## Rayın yönü kahramana bu açıdan (radyan) yakınsa ray boyunca hücum eder.

# --- Başıboş Vagon ---

static func on_rail(s: RefCounted, at: Vector3) -> Vector3:
	return s.land.affects(at).get("ray", Vector3.ZERO) if s.land else Vector3.ZERO

static func tub(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	match s.phase[i]:
		YURU:
			m["rayda_ara"] = float(m.get("rayda_ara", 0.0)) - delta
			if m["rayda_ara"] <= 0.0:
				m["rayda_ara"] = 0.3
				m["rayda"] = on_rail(s, s.pos[i])
			s.walk(i, delta, hero, float(data["ray_hizi"]) if m["rayda"] != Vector3.ZERO else 1.0)
			if s.timer[i] <= 0.0 and s.pos[i].distance_to(hero) <= float(data["hucum_menzil"]) and s.Brain.sees(s, s.pos[i], hero):
				m["tekrar"] = int(data["benzersiz_tekrar"]) if s.champion[i] == 2 else 0
				_wind_up(s, i, hero, data, float(data["hazirlik"]))
		HAZIRLIK:
			if s.timer[i] <= 0.0:
				s.phase[i] = HUCUM
				s.timer[i] = float(data["hucum_sure"])
				s.did.emit("hucum", s.pos[i], {"id": s.kind[i], "ray": m["hizli"] > 1.0})
		HUCUM:
			var next: Vector3 = s.pos[i] + s.aim[i] * float(data["hucum_hizi"]) * float(m["hizli"]) * delta * (s.land.drag(s.pos[i]) if s.land else 1.0)
			next = s.Moves.sweep(s.ground, s.pos[i], next)
			if s.ground.is_blocked(next):
				s.rammed.emit(s.pos[i], s.aim[i])
				s.did.emit("carp", s.pos[i], {"id": s.kind[i]})
				if m["tekrar"] > 0: # Fazla Mesai: duvarda biter bitmez yeniden başlar.
					m["tekrar"] -= 1
					_wind_up(s, i, hero, data, float(data["hazirlik"]) * 0.7)
					return
				s.phase[i] = YURU
				s.timer[i] = float(data["hucum_bekleme"])
				s.Harm.afflict(s, i, "sersem", 1.0, float(data["carpma_sersem"]))
				return
			s.pos[i] = next
			s.Brain._shove(s, i, delta)
			if s.timer[i] <= 0.0:
				s.phase[i] = YURU
				s.timer[i] = float(data["hucum_bekleme"])

## Yönü kilitlenir ve yolu yere çizilir; tekerleği raydaysa ve kahraman hatta yakınsa rayı seçer.
static func _wind_up(s: RefCounted, i: int, hero: Vector3, data: Dictionary, time: float) -> void:
	var m: Dictionary = s.mind[i]
	var way: Vector3 = s.Moves.flat_way(s.pos[i], hero)
	var rail := on_rail(s, s.pos[i])
	m["hizli"] = 1.0
	if rail != Vector3.ZERO and absf(rail.dot(way)) > cos(RAIL_TURN):
		way = rail * signf(rail.dot(way))
		m["hizli"] = float(data["ray_hizi"])
	s.aim[i] = way
	s.phase[i] = HAZIRLIK
	s.timer[i] = time
	var far := reach(s, s.pos[i], way, float(data["hucum_hizi"]) * float(m["hizli"]) * float(data["hucum_sure"]))
	s.Moves.path(s, s.pos[i], way, maxf(far, 1.0), 1.5, time + float(data["hucum_sure"]) * 0.5, m)
	s.did.emit("hazirlan", s.pos[i], {"id": s.kind[i]})

## O yönde duvara kadar gidilecek yol.
static func reach(s: RefCounted, from: Vector3, way: Vector3, most: float) -> float:
	var far := 0.0
	while far < most and not s.ground.is_blocked(from + way * (far + 0.4)):
		far += 0.4
	return minf(far, most)

## Kırılan vagonun kömürü: kısa menzilli, halka biçiminde.
static func spill(s: RefCounted, i: int, rule: Dictionary) -> void:
	var turn: float = s.rng.randf() * TAU
	for n in int(rule["adet"]):
		s.Brain.shoot(s, i, Vector3.RIGHT.rotated(Vector3.UP, turn + TAU * n / float(rule["adet"])), {"tur": "fiziksel"},
			{"speed": float(rule["hiz"]), "left": float(rule["sure"]), "damage": s.damage_of(i) * float(rule["hasar"]), "cizim": "komur"})

# --- Ocak Atı ---

static func pony(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var rule: Dictionary = data["sicra"]
	m["bakti"] = maxf(float(m.get("bakti", 0.0)) - delta, 0.0)
	if m.has("sicrar"):
		_fly(s, i, delta, data)
		return
	if m.has("bakar"): # Işığa bakar: bir an her şeyi unutur.
		m["bakar"] -= delta
		if m["bakar"] <= 0.0:
			m.erase("bakar")
		return
	if s.Moves.playing(m, delta):
		return
	var gap: float = s.pos[i].distance_to(hero)
	if s.timer[i] <= 0.0 and gap <= float(rule["menzil"]) and gap >= float(rule["en_az"]) and s.Brain.sees(s, s.pos[i], hero):
		var to: Vector3 = s.pos[i] + (hero + s.hero_way * 0.3 - s.pos[i] as Vector3).limit_length(float(rule["menzil"]))
		for step in 6: # Suya ya da duvara atlamaz: yolun son sağlam yerine iner.
			if s.ground.is_walkable(to) and not s.ground.is_blocked(to):
				break
			to = to.lerp(s.pos[i], 0.25)
		s.timer[i] = float(rule["bekleme"]) + float(rule["uyari"])
		m["sicrar"] = float(rule["uyari"])
		m["nereden"] = s.pos[i]
		m["nereye"] = Vector3(to.x, 0, to.z)
		m["yon"] = s.Moves.flat_way(s.pos[i], to)
		s.Moves.play(m, "leap", 99.0)
		s.Moves.area(s, i, m, "cifte", to, float(rule["yaricap"]), m["sicrar"], 1.0, data.get("vurus", {}))
		s.did.emit("sicra", s.pos[i], {"id": s.kind[i], "yer": to})
		return
	s.Act3.close_in(s, i, delta, hero)
	m["iz"] = float(m.get("iz", 0.0)) - delta
	if m["iz"] <= 0.0 and gap < 12.0:
		m["iz"] = float(data["buz_izi"]["ara"])
		s.Act3.slick(s, s.pos[i], float(data["buz_izi"]["genislik"]), float(data["buz_izi"]["sure"]))

static func _fly(s: RefCounted, i: int, delta: float, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var rule: Dictionary = data["sicra"]
	m["sicrar"] -= delta
	var t := 1.0 - clampf(float(m["sicrar"]) / float(rule["ucus"]), 0.0, 1.0)
	s.pos[i] = (m["nereden"] as Vector3).lerp(m["nereye"], t) + Vector3(0, sin(t * PI) * float(rule["tepe"]), 0)
	if m["sicrar"] <= 0.0:
		s.pos[i] = m["nereye"]
		for key: String in ["sicrar", "nereden", "nereye", "yon"]:
			m.erase(key)
		s.Moves.play(m, "land", 0.6)
		s.Act3.slick(s, s.pos[i], float(data["buz_izi"]["inis"]), float(data["buz_izi"]["sure"]))
