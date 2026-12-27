extends RefCounted
## 1. bölümün yeni canavarları (GDD 03): Geri Dönen (gomulu), Yasçı (canci), Mektup Güveleri (guve).

const Mind := preload("res://game/scripts/enemies/mind.gd")
const Harm := preload("res://game/scripts/enemies/harm.gd")
const KNOWN := {"gomulu": true, "canci": true, "guve": true}
enum { YER, CIK, YURU, GOM, ALT }

static func act(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	match data["davranis"]:
		"gomulu":
			_returned(s, i, delta, hero, data)
		"canci":
			_mourner(s, i, delta, hero, data)
		"guve":
			_moths(s, i, delta, hero, data)

## Doğarken toprağın altındadır: hedef alınmaz, yalnız eli görünür. Mezar varsa onun önüne gömülür.
static func bury(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	m["gizli"] = true
	m["klip"] = "yer"
	if s.world:
		var grave: Vector3 = s.world.grave_near(s.pos[i], 9.0)
		if grave != Vector3.INF and s.ground.is_walkable(grave) and not s.ground.is_blocked(grave):
			s.pos[i] = grave
			s.home[i] = grave

## Geri Dönen: gömülü bekler, adım sesine çıkar. Canı azalınca bir kez gömülür, kahramanın dibinden yeniden çıkar.
static func _returned(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("gizli") and s.phase[i] == YER:
		_rise(s, i, data)
	elif not m.has("gizli") and s.phase[i] == YER:
		s.phase[i] = YURU
	m["evre"] = float(m.get("evre", 0.0)) - delta
	match s.phase[i]:
		CIK:
			if m["evre"] <= float(data["cikma_sn"]) * 0.35:
				m.erase("gizli")
			if m["evre"] <= 0.0:
				m.erase("klip")
				s.phase[i] = YURU
		YURU:
			if s.hp[i] < m["tam"] * float(data["gomulme_can"]) and not m.has("gomuldu") and s.world != null:
				m["gomuldu"] = true
				m["klip"] = "gom"
				m["evre"] = float(data["gomme_sn"])
				s.phase[i] = GOM
				s.did.emit("gomul", s.pos[i], {"id": s.kind[i]})
			else:
				# Sekerek yaklaşır: her atılışta kısa bir soluk.
				var pulse: float = 1.0 if fmod(m["evre"] + 100.0, 1.6) > 0.5 else 0.45
				s.walk(i, delta, hero, pulse)
		GOM:
			if m["evre"] <= 0.0:
				m["gizli"] = true
				m["klip"] = "yer"
				m["evre"] = float(data["yeralti_sn"])
				s.phase[i] = ALT
		ALT:
			# Toprağın altından gelir: kabaran toprak yerini belli eder.
			var to := hero - s.pos[i] as Vector3
			to.y = 0.0
			var next: Vector3 = s.pos[i] + to.normalized() * float(data["hiz"]) * 1.7 * delta
			if to.length() > 0.8 and s.ground.is_walkable(next) and not s.ground.is_blocked(next):
				s.pos[i] = next
			m["iz"] = float(m.get("iz", 0.0)) - delta
			if m["iz"] <= 0.0:
				m["iz"] = 0.14
				s.did.emit("kabar", s.pos[i], {})
			if m["evre"] <= 0.0:
				_rise(s, i, data)

static func _rise(s: RefCounted, i: int, data: Dictionary) -> void:
	s.phase[i] = CIK
	s.mind[i]["klip"] = "cik"
	s.mind[i]["evre"] = float(data["cikma_sn"])
	s.did.emit("cik", s.pos[i], {"id": s.kind[i]})
	Mind.omen(s, "toprak", s.pos[i], 1.15, float(data["cikma_sn"]) * 0.6, s.damage_of(i), {"tur": "fiziksel", "etki": {"kanama": [2.0, 3.0]}})

## Yasçı: dövüşmez, çalar. Çan arkadaşlarını coşturur, uyuyanı uyandırır; üçüncü çalışta mezardan birini çağırır.
## Çalarken ağır darbe alırsa ya da sersemlerse çan susar.
static func _mourner(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var to := hero - s.pos[i] as Vector3
	to.y = 0.0
	if m.has("cal"):
		m["cal"] -= delta
		if s.hp[i] < m["cal_can"] - m["tam"] * float(data["susma_can"]):
			m.erase("cal")
			m.erase("klip")
			s.timer[i] = float(data["cal_bekleme"]) * 0.6
			s.did.emit("sustu", s.pos[i], {"id": s.kind[i]})
		elif m["cal"] <= 0.0:
			m.erase("cal")
			m.erase("klip")
			_toll(s, i, data)
		return
	if to.length() < 2.6 and float(m.get("vur", 0.0)) <= 0.0:
		m["vur"] = 2.6
		m["klip_sn"] = 0.8
		m["klip"] = "attack"
		Mind.omen(s, "can_ses", s.pos[i], 2.3, 0.5, s.damage_of(i), {"tur": "buz", "etki": {"yavas": [0.35, 2.0]}})
	m["vur"] = float(m.get("vur", 0.0)) - delta
	if m.has("klip_sn"):
		m["klip_sn"] -= delta
		if m["klip_sn"] <= 0.0:
			m.erase("klip_sn")
			m.erase("klip")
		return
	if s.timer[i] <= 0.0 and to.length() < 14.0:
		s.timer[i] = float(data["cal_bekleme"])
		m["cal"] = float(data["cal_sn"])
		m["cal_can"] = s.hp[i]
		m["klip"] = "cal"
		s.did.emit("can_basla", s.pos[i], {"id": s.kind[i], "sure": m["cal"], "yari": float(data["can_m"])})
		return
	var hold: float = data["uzak_m"]
	if to.length() < hold * 0.75:
		s.walk(i, delta, s.pos[i] - to.normalized() * 3.0, 1.0)
	elif to.length() > hold * 1.25:
		s.walk(i, delta, hero, 0.9)
	else:
		s.walk(i, delta, s.pos[i], 1.0)

static func _toll(s: RefCounted, i: int, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	m["sayi"] = int(m.get("sayi", 0)) + 1
	s.did.emit("can", s.pos[i], {"id": s.kind[i], "yari": float(data["can_m"])})
	for j: int in s.count():
		var gap: float = s.pos[j].distance_to(s.pos[i])
		if j != i and gap <= float(data["can_m"]) and s.awake[j]:
			s.mind[j]["cosku"] = float(data["cosku_sn"])
		elif s.awake[j] == 0 and gap <= float(data["uyandirma_m"]):
			Mind.wake(s, s.pack[j], false)
	if m["sayi"] % 3 == 0 and int(m.get("cagirdi", 0)) < int(data["cagri_sinir"]) and s.defs.has(data["cagri"]):
		var at: Vector3 = s.world.grave_near(s.pos[i], 8.0) if s.world else Vector3.INF
		if at == Vector3.INF or not s.ground.is_walkable(at):
			at = s.pos[i] + Vector3(1.6, 0, 0)
		if s.ground.is_walkable(at) and s.spawn(data["cagri"], at, 0.0, s.pack[i]):
			m["cagirdi"] = int(m.get("cagirdi", 0)) + 1
			s.awake[s.count() - 1] = 1
			bury(s, s.count() - 1)
			s.did.emit("adini_okudu", at, {})

## Mektup Güveleri: düzensiz uçar, değince kaçar, kahramandan uzakken fenere çekilir ve onu boğar.
static func _moths(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	m["ucus"] = float(m.get("ucus", s.rng.randf() * 9.0)) + delta
	var gap: float = s.pos[i].distance_to(hero)
	m["ara"] = float(m.get("ara", 0.0)) - delta
	if m["ara"] <= 0.0:
		m["ara"] = 0.6
		m["isik"] = s.world.light_near(s.pos[i], float(data["isik_m"])) if s.world and gap > 3.2 else {}
	var lamp: Dictionary = m.get("isik", {})
	if not lamp.is_empty() and gap > 2.4:
		var at: Vector3 = lamp["yer"]
		m["pervane"] = float(m.get("pervane", 0.0)) + delta
		m["klip"] = "pervane"
		s.walk(i, delta, Vector3(at.x, 0, at.z) + Vector3.RIGHT.rotated(Vector3.UP, m["ucus"] * 2.4) * 0.9, 1.1)
		if m["pervane"] >= float(data["bogma_sn"]):
			m["pervane"] = 0.0
			m["isik"] = {}
			s.world.smother(lamp)
			s.did.emit("isik_boguldu", at, {"id": s.kind[i]})
		return
	m.erase("klip")
	if m.has("degdi"):
		m.erase("degdi")
		m["cekil"] = 0.9
	if m.get("cekil", 0.0) > 0.0:
		m["cekil"] -= delta
		s.walk(i, delta, s.pos[i] * 2.0 - hero, 1.3)
		return
	var side: Vector3 = (hero - s.pos[i] as Vector3).normalized().rotated(Vector3.UP, PI / 2.0)
	s.walk(i, delta, hero + side * sin(m["ucus"] * 3.7 + i) * minf(gap * 0.7, 2.4), 1.0)
