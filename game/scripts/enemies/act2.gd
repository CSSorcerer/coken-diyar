extends RefCounted
## 2. bölümün canavarları (GDD 17): Şapkacık (pusu), Çan Mantarı (destek), Kökayak (dalgic), Kütük Yuvarlayan (hucum).
## Uçan ve çağıranlar act2_far.gd'de, kütük act2_log.gd'de. Hamleleri boss'unkiyle aynı motordan geçer (boss_moves.gd). `s`: sürü, `i`: sıra.

const Drover := preload("res://game/scripts/enemies/act2_log.gd")
const Far := preload("res://game/scripts/enemies/act2_far.gd")
const KNOWN := {"pusu": true, "destek": true, "dalgic": true, "nisan": true, "hucum": true}
enum { UST, DAL, ALT, CIK } ## Kökayak.
const TIP := 0.36 ## Kökayak pusuda: yalnız kök uçları görünen an; yerdeki kök yıldızı süsüne benzer (burst klibi, sn).

static func act(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	match data["davranis"]:
		"pusu":
			_capling(s, i, delta, hero, data)
		"destek":
			_bellcap(s, i, delta, hero, data)
		"dalgic":
			_root(s, i, delta, hero, data)
		"hucum":
			Drover.roll(s, i, delta, hero, data)
		"nisan":
			if data.has("hamleler"):
				Far.voice(s, i, delta, hero, data)
			else:
				Far.pigeon(s, i, delta, hero, data)

# --- Pusu: uyuyan ne kılıkta durur ---

## Bölgeye konurken ve yerine dönünce: Şapkacık yere oturup mantar, Kökayak gömülür, yalnız kök uçları görünür; Ödünç Ses sırtını döner.
static func settle(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	if s.defs[s.kind[i]].has("akil"):
		s.Act3.settle(s, i)
	match s.defs[s.kind[i]].get("davranis", ""):
		"pusu":
			m["gizli"] = true
			m["klip"] = "hide"
		"dalgic":
			m["gizli"] = true
			m["klip"] = "burst"
			m["klip_an"] = TIP
		"nisan":
			if s.defs[s.kind[i]].has("arkadan"):
				m["arkadan"] = true

## Uyuyan yerinde mi? Evine varınca, varamazsa `donus_sn` sonra olduğu yerde, yeniden kılığa girer.
static func rests(s: RefCounted, i: int, delta: float) -> bool:
	var m: Dictionary = s.mind[i]
	if m.has("gizli") or m.has("arkadan"):
		return true
	if not s.defs[s.kind[i]].get("davranis", "") in ["pusu", "dalgic", "nisan"] or m.has("yavru"):
		return false
	m["donus"] = float(m.get("donus", 0.0)) + delta
	if s.pos[i].distance_to(s.home[i]) < 0.8 or m["donus"] > float(s.Mind.rules()["donus_sn"]):
		m.erase("donus")
		settle(s, i)
		return true
	return false

## Ölürken arkasında bıraktığı bulut. Küf Hanım'ınki (benzersiz Çan Mantarı) yakınındakileri iyileştirir.
static func dying(s: RefCounted, i: int) -> void:
	s.Act3.dying(s, i)
	var cloud: Dictionary = (s.defs[s.kind[i]].get("olum", {}) as Dictionary).get("bulut", {})
	if cloud.is_empty():
		return
	var how := cloud.duplicate()
	if s.champion[i] == 2 and s.defs[s.kind[i]].has("benzersiz_sifa"):
		how["sifa"] = float(s.defs[s.kind[i]]["benzersiz_sifa"])
	s.Clouds.add(s, s.pos[i], float(cloud["yaricap"]) * (1.3 if s.champion[i] else 1.0), float(cloud["sure"]), how)

# --- Şapkacık: yerdeki mantar kalkar, tapa gibi fırlar, sonra öbekle kuşatır ---

static func _capling(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("gizli"):
		# Yakındaki önce kalkar: dalga gibi yayılır.
		m["kalk"] = float(m.get_or_add("kalk", minf(s.pos[i].distance_to(hero) * 0.07, 0.8))) - delta
		if m["kalk"] <= 0.0:
			m.erase("gizli")
			m.erase("kalk")
			s.Moves.play(m, "rise", 0.8)
			if s.pos[i].distance_to(hero) < 2.8:
				s.Mind.omen(s, "firla", s.pos[i], float(data["pusu"]["yaricap"]), float(data["pusu"]["hazirlik"]), s.damage_of(i) * float(data["pusu"]["hasar"]))
			s.did.emit("kalk", s.pos[i], {"id": s.kind[i]})
		return
	if s.Moves.playing(m, delta):
		return
	if s.pack[i] >= 0:
		s.Mind.melee(s, i, delta, hero)
	else:
		s.walk(i, delta, hero, 1.0)

# --- Çan Mantarı: arkadaşlarının arkasında durur, sessiz çalıp iyileştirir; dibine gireni spor halkasıyla iter ---

static func _bellcap(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var care: Dictionary = data["destek"]
	var ring: Dictionary = data["hamleler"][0]
	m["halka"] = float(m.get("halka", 0.8)) - delta
	m["sifa_ara"] = float(m.get("sifa_ara", 1.2)) - delta
	if s.Moves.step(s, i, delta, hero):
		return
	if m.has("cal"):
		m["cal"] -= delta
		if s.hp[i] < float(m["cal_can"]) - float(m["tam"]) * float(care["susma_can"]):
			_hush(s, i, care)
		elif m["cal"] <= 0.0:
			m.erase("cal")
			_mend(s, i, care)
		s.Moves.playing(m, delta)
		return
	if s.Moves.playing(m, delta):
		return
	var gap: float = s.pos[i].distance_to(hero)
	if m["halka"] <= 0.0 and gap <= float(ring["yaricap"]) * 0.95:
		m["halka"] = float(ring["bekleme"])
		s.Moves.begin(s, i, ring, hero)
		return
	var weak := _weakest(s, i, 11.0)
	if m["sifa_ara"] <= 0.0 and weak >= 0 and s.pos[weak].distance_to(s.pos[i]) <= float(care["yaricap"]):
		m["sifa_ara"] = float(care["bekleme"])
		m["cal"] = float(care["uyari"])
		m["cal_can"] = s.hp[i]
		s.Moves.play(m, "heal", 1.6)
		s.did.emit("sessiz_can", s.pos[i], {"id": s.kind[i], "sure": m["cal"], "yari": float(care["yaricap"])})
		return
	# Yaralının kahramana uzak yanına geçer; yaralı yoksa ağır ağır kahramana gider.
	s.walk(i, delta, s.pos[weak] + s.Moves.flat_way(hero, s.pos[weak]) * 1.6 if weak >= 0 else hero, 1.0)

static func _weakest(s: RefCounted, i: int, reach: float) -> int:
	var best := -1
	var least := 0.95
	for j: int in s.count():
		if j == i or not s.awake[j] or s.mind[j].has("gizli") or s.pos[j].distance_to(s.pos[i]) > reach:
			continue
		var share: float = s.hp[j] / float(s.mind[j]["tam"])
		if share < least:
			least = share
			best = j
	return best

static func _hush(s: RefCounted, i: int, care: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	for key: String in ["cal", "klip", "klip_sn"]:
		m.erase(key)
	m["sifa_ara"] = float(care["bekleme"]) * 0.7
	s.did.emit("sustu", s.pos[i], {"id": s.kind[i]})

static func _mend(s: RefCounted, i: int, care: Dictionary) -> void:
	var where: Array[Vector3] = []
	for j: int in s.count():
		if j != i and s.awake[j] and s.falling[j] <= 0.0 and s.hp[j] < s.mind[j]["tam"] and s.pos[j].distance_to(s.pos[i]) <= float(care["yaricap"]):
			s.hp[j] = minf(s.hp[j] + float(s.mind[j]["tam"]) * float(care["oran"]), s.mind[j]["tam"])
			where.append(s.pos[j])
	s.did.emit("iyilestir", s.pos[i], {"id": s.kind[i], "yari": float(care["yaricap"]), "yerler": where})

# --- Kökayak: gömülür, toprağın altından gelir, kahramanın durduğu yerden fışkırır; sonra bir süre yer üstündedir ---

static func _root(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var rule: Dictionary = data["dalgic"]
	m["evre"] = float(m.get("evre", 0.6)) - delta
	var gap: float = s.pos[i].distance_to(hero)
	match s.phase[i]:
		UST:
			if m.has("gizli"):
				_under(s, i, rule)
			elif not s.Moves.playing(m, delta):
				s.walk(i, delta, hero, 1.0)
				if m["evre"] <= 0.0 and not s.fx[i].has("bagli"):
					s.phase[i] = DAL
					m["evre"] = 0.85
					s.Moves.play(m, "dive", 0.9)
					s.did.emit("dal", s.pos[i], {"id": s.kind[i]})
		DAL:
			if m["evre"] <= 0.0:
				_under(s, i, rule)
		ALT:
			s.walk(i, delta, hero, float(rule["yeralti_hiz"]))
			m["iz"] = float(m.get("iz", 0.0)) - delta
			if m["iz"] <= 0.0:
				m["iz"] = 0.12
				s.did.emit("kok_yolu", s.pos[i], {})
			if gap <= 0.9 or m["evre"] <= 0.0:
				var at: Vector3 = hero + s.hero_way * 0.2 if gap <= float(rule["menzil"]) * 0.35 else s.pos[i]
				if s.ground.is_walkable(at) and not s.ground.is_blocked(at):
					s.pos[i] = at
				s.phase[i] = CIK
				m["evre"] = float(rule["uyari"]) + 0.6
				s.Mind.omen(s, "kok_fiskir", s.pos[i], float(rule["yaricap"]), float(rule["uyari"]), s.damage_of(i), {"tur": "fiziksel", "etki": {"yavas": [0.3, 1.2]}})
				s.did.emit("kok_titrer", s.pos[i], {"id": s.kind[i], "sure": rule["uyari"]})
		CIK:
			# Fışkırma klibin 0,5. saniyesindedir: uyarının sonuna denk gelir.
			if m.has("klip_an") and m["evre"] <= 1.1:
				s.Moves.play(m, "burst", 1.1)
			if m["evre"] <= 0.62:
				m.erase("gizli")
			if m["evre"] <= 0.0:
				s.Moves.playing(m, 9.0)
				s.phase[i] = UST
				m["evre"] = float(rule["yer_ustu"])

static func _under(s: RefCounted, i: int, rule: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	s.phase[i] = ALT
	m.erase("klip_sn")
	m["gizli"] = true
	m["klip"] = "burst"
	m["klip_an"] = 0.0
	m["evre"] = float(rule["bekleme"])
