extends RefCounted
## 4. bölümün canavarları (GDD 17): verideki `akil` alanı seçer; act3.gd buraya devreder. Boğulmuş Memur (damgalar), Sahte Fener (pusu, sahte altın),
## Midyeli Hamal (kabuk). Ateşliler act4_ash.gd'de, saatten çıkanlar act4_brass.gd'de. `s`: sürü, `i`: sıra.

const Ash := preload("res://game/scripts/enemies/act4_ash.gd")
const Brass := preload("res://game/scripts/enemies/act4_brass.gd")
const LAMP := 0.59 ## `hide` klibinin son karesi: sıradan bir sokak lambası.

static func act(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	match data["akil"]:
		"memur":
			_clerk(s, i, delta, hero, data)
		"sahte_fener":
			_lantern(s, i, delta, hero, data)
		"hamal":
			_porter(s, i, delta, hero, data)
		"kul_katip":
			Ash.scribe(s, i, delta, hero, data)
		"curuf":
			Ash.slag(s, i, delta, hero, data)
		"tik":
			Brass.ticker(s, i, delta, hero, data)
		"duellocu":
			Brass.duel(s, i, delta, hero, data)
		"imzasiz":
			Brass.unsigned(s, i, delta, hero, data)

## Bölgeye konurken (act3.gd settle): fener sokağa dağılır ve lambaya döner; hamalın kabuğu tamdır.
static func settle(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	match s.defs[s.kind[i]]["akil"]:
		"sahte_fener":
			if not m.has("yer_tuttu"):
				_spread(s, i)
			m["klip_an"] = LAMP
			m["boy"] = 1.0
			if s.rng.randf() < float(s.defs[s.kind[i]]["sahte_ganimet"]):
				m["sahte"] = s.pos[i] + Vector3(s.rng.randf_range(-0.5, 0.5), 0, 0.9)
		"hamal":
			_shell_up(s, i)

# --- Ortak ---

static func gap(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

## Uyarısı `share` sonra inen atış: nişan alınınca kilitlenir. Doğruysa bu karede ateş edildi.
static func aimed(s: RefCounted, i: int, delta: float) -> bool:
	var m: Dictionary = s.mind[i]
	if not m.has("nisan"):
		return false
	m["nisan"] -= delta
	if m["nisan"] > 0.0:
		return false
	m.erase("nisan")
	return true

## Sersemleyen ya da donan ne yapıyorsa bırakır: nişan, kılıç duruşu, atılma (harm.gd afflict).
static func stunned(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	if not MINE.has(s.defs[s.kind[i]].get("akil", "")) or m.has("gizli") or m.has("bolunur"):
		return
	for key: String in ["nisan", "klip", "klip_sn", "klip_an", "yon", "durur", "dokunulmaz", "atilir"]:
		m.erase(key)
	if m.has("hal"):
		m["hal"] = "acik"
		m["hal_sn"] = 0.4
	for list: Array in [s.signs, s.omens]:
		for n in range(list.size() - 1, -1, -1):
			if is_same(list[n].get("sahip"), m):
				list.remove_at(n)

const MINE := {"memur": true, "sahte_fener": true, "hamal": true, "kul_katip": true, "curuf": true, "tik": true, "duellocu": true, "imzasiz": true}

## Dokunulmaz canavara darbe geldi (swarm.gd wound): kılıç duruşundaki Saniye Kolu savuşturur.
static func refused(s: RefCounted, i: int) -> void:
	if s.mind[i].get("hal", "") == "durus":
		Brass.parry(s, i)

## Bölge sahibi: köz lekeleri ve kulenin tıkı (clouds.gd tick).
static func world(s: RefCounted, delta: float, hero: Vector3) -> void:
	Ash.tick(s, delta, hero)
	Brass.beat(s, delta, hero)

# --- Boğulmuş Memur ---

## Kuşatır; arada sicilini açıp damgayı basar: damgalı yaprak kısa menzilde uçar, değdiğini "RETURNED" diye işaretler (o süre daha çok hasar alır).
static func _clerk(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var rule: Dictionary = data["damga"]
	m["damga"] = float(m.get_or_add("damga", s.rng.randf_range(0.6, float(rule["bekleme"])))) - delta
	if aimed(s, i, delta):
		s.Brain.shoot(s, i, s.aim[i], {"tur": "fiziksel", "etki": rule["etki"]}, {"speed": float(rule["hiz"]), "left": float(rule["menzil"]) / float(rule["hiz"]),
			"damage": s.damage_of(i) * float(rule["hasar"]), "cizim": "damgali"})
		s.did.emit("damga_atar", s.pos[i], {"id": s.kind[i], "yon": s.aim[i]})
	if s.Moves.playing(m, delta):
		return
	m.erase("yon")
	var far := gap(s.pos[i], hero)
	if m["damga"] <= 0.0 and far <= float(rule["menzil"]) and far >= float(rule["en_az"]) and s.Brain.sees(s, s.pos[i], hero):
		m["damga"] = float(rule["bekleme"]) * s.rng.randf_range(0.85, 1.2)
		s.aim[i] = s.Moves.flat_way(s.pos[i], hero)
		m["yon"] = s.aim[i]
		m["nisan"] = float(rule["uyari"])
		s.Moves.play(m, "stamp", 0.75)
		s.Moves.path(s, s.pos[i] + s.aim[i] * 0.5, s.aim[i], float(rule["menzil"]), 0.55, m["nisan"], m)
		s.did.emit("damga_kalkar", s.pos[i], {"id": s.kind[i]})
		return
	s.Act3.close_in(s, i, delta, hero)

# --- Sahte Fener ---

## Lambalar yan yana durmaz: öbeğin yakınında birbirine en uzak boş yere geçer.
static func _spread(s: RefCounted, i: int) -> void:
	s.mind[i]["yer_tuttu"] = true
	var best: Vector3 = s.pos[i]
	var most := -1.0
	for n in 12:
		var spot: Vector3 = s.home[i] + Vector3.RIGHT.rotated(Vector3.UP, s.rng.randf() * TAU) * s.rng.randf_range(0.0, float(s.defs[s.kind[i]]["aralik_m"]))
		if not s.ground.is_walkable(spot) or s.ground.is_blocked(spot):
			continue
		var room := float(s.defs[s.kind[i]]["aralik_m"])
		for j: int in s.count():
			if j != i and s.mind[j].has("yer_tuttu"):
				room = minf(room, gap(s.pos[j], spot))
		if room > most:
			most = room
			best = spot
	s.pos[i] = best
	s.home[i] = best

## Kılıkta sabırlıdır: öbeği uyansa da kendi dibine gelinmeden ya da vurulmadan kıpırdamaz. Kalkarken ağzını kapar.
static func _lantern(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("gizli"):
		var far := gap(s.pos[i], hero)
		if far > float(data["uyanma_m"]) and s.hp[i] >= float(m["tam"]):
			return
		var bait: bool = m.has("sahte")
		for key: String in ["gizli", "klip_an", "sahte"]:
			m.erase(key)
		s.Moves.play(m, "rise", 0.75)
		m["yon"] = s.Moves.flat_way(s.pos[i], hero)
		if far < 3.4:
			s.Moves.area(s, i, m, "cene_kapar", s.pos[i] + (m["yon"] as Vector3) * 0.5, float(data["pusu"]["yaricap"]), float(data["pusu"]["hazirlik"]), float(data["pusu"]["hasar"]), data.get("vurus", {}))
		s.did.emit("kalk", s.pos[i], {"id": s.kind[i], "sahte": bait})
		return
	if s.Moves.playing(m, delta):
		return
	m.erase("yon")
	s.Act3.close_in(s, i, delta, hero)

# --- Midyeli Hamal ---

static func _shell_up(s: RefCounted, i: int) -> void:
	s.mind[i]["kabuk"] = float(s.mind[i]["tam"]) * float(s.defs[s.kind[i]]["kalkan"]["dayanim"])

## Önden gelen darbenin çoğu yükünde kalır (harm.gd dealt). Tek ağır darbe ya da birikenler kabuğu kırar.
static func shell(s: RefCounted, i: int, amount: float) -> float:
	var m: Dictionary = s.mind[i]
	if not m.has("on") or not s.packs.has(-9): # Uyuyan yükünü siper etmez.
		return amount
	var rule: Dictionary = s.defs[s.kind[i]]["kalkan"]
	if (m["on"] as Vector3).dot(s.Moves.flat_way(s.pos[i], s.packs[-9]["yer"])) < cos(deg_to_rad(float(rule["aci"]) * 0.5)):
		return amount
	m["kabuk"] -= amount
	if amount >= float(m["tam"]) * float(rule["kirilma"]) or m["kabuk"] <= 0.0:
		_crack(s, i)
	elif not m.has("hamle"):
		if not m.has("siper"):
			s.did.emit("kabuk_tutar", s.pos[i], {"id": s.kind[i], "yon": m["on"], "kalan": float(m["kabuk"]) / (float(m["tam"]) * float(rule["dayanim"]))})
		m["siper"] = 0.45
	return amount * (1.0 - float(rule["azalt"]))

static func _crack(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	s.Moves.cancel(s, i)
	for key: String in ["kabuk", "siper", "yon", "on"]:
		m.erase(key)
	m["ciplak"] = true
	m["vurus_kat"] = float(s.defs[s.kind[i]]["kalkan"]["ciplak_hasar"])
	s.look[i]["olum_an"] = 0.68 # Ölüm klibi kabuğun düştüğü andan sonrasını oynar.
	s.look[i]["ciplak"] = true
	s.Moves.play(m, "break", 0.9)
	s.did.emit("kabuk_kirilir", s.pos[i], {"id": s.kind[i]})

static func _porter(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("ciplak"):
		if s.Moves.playing(m, delta):
			return
		s.walk(i, delta, hero, float(data["kalkan"]["ciplak_hiz"]))
		m["klip"] = "bare_run" if float(s.look[i].get("speed", 0.0)) > 0.4 else "bare"
		return
	if not m.has("kabuk"):
		_shell_up(s, i)
	if s.Moves.step(s, i, delta, hero):
		return
	# Yavaş döner: yanından dolanan boş sırtını bulur.
	var to: Vector3 = s.Moves.flat_way(s.pos[i], hero)
	var on: Vector3 = m.get_or_add("on", to)
	var turn := float(data["kalkan"]["donus"]) * delta
	m["on"] = on.rotated(Vector3.UP, clampf(on.signed_angle_to(to, Vector3.UP), -turn, turn)).normalized()
	m["yon"] = m["on"]
	if m.has("siper"):
		m["siper"] -= delta
		m["klip"] = "guard"
		if m["siper"] <= 0.0:
			m.erase("siper")
			m.erase("klip")
	var move: Dictionary = data["hamleler"][0]
	m["sandik"] = float(m.get("sandik", 0.6)) - delta
	if m["sandik"] <= 0.0 and gap(s.pos[i], hero) <= float(move["menzil"]) * 0.9 and (m["on"] as Vector3).dot(to) > 0.75:
		m["sandik"] = float(move["bekleme"])
		m.erase("siper")
		s.Moves.begin(s, i, move, hero)
		return
	s.Act3.close_in(s, i, delta, hero)
