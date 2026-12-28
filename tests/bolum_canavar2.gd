extends RefCounted
## 2. bölümün canavarları ve Parşömen Ana (GDD 17): her davranışın kuralı. Oyun içi boss dövüşü: tests/boss2_oyun.gd.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Oku := preload("res://game/scripts/enemies/moves/oku.gd")
const LogMind := preload("res://game/scripts/enemies/act2_log.gd")
const Remains := preload("res://game/scripts/fx/remains.gd")
const STEP := 1.0 / 60.0

var t: SceneTree ## tests/run.gd
var said: Array = []

func _swarm() -> RefCounted:
	var db: Node = t._db()
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	s.defs.merge(db.all("BOS_"))
	db.free()
	s.ground = Kit.Yard.new()
	s.rng.seed = 7
	said = []
	s.did.connect(func(what: String, at: Vector3, data: Dictionary) -> void: said.append([what, at, data]))
	return s

func _heard(what: String) -> int:
	return said.filter(func(x: Array) -> bool: return x[0] == what).size()

func _run(s: RefCounted, frames: int, hero: Vector3) -> float:
	var worst := 0.0
	for n in frames:
		worst = maxf(worst, s.tick(STEP, hero, 0.0))
	return worst

func _put(s: RefCounted, id: String, at: Vector3, rank := 0) -> int:
	s.spawn(id, at, 0.0, 0, rank)
	s.Act2.settle(s, s.count() - 1)
	return s.count() - 1

func test_sapkacik_pusuda_bekler_ve_firlar() -> void:
	var s := _swarm()
	for k in 3:
		_put(s, "ENM_010", Vector3(8 + k * 0.7, 0, 0))
	_run(s, 60, Vector3.ZERO)
	t.check(s.mind.all(func(m: Dictionary) -> bool: return m.has("gizli") and m["klip"] == "hide") and s.nearest(Vector3.ZERO, 20.0, 5).is_empty(), "uyuyan mantar hedef alınmamalı")
	_run(s, 90, Vector3(6.4, 0, 0))
	t.check(_heard("kalk") == 3 and _heard("firla") >= 1 and not s.mind[0].has("gizli"), "yaklaşınca kalkmalı: %d" % _heard("kalk"))
	s.hit(0, 1e5)
	t.check(s.clouds.size() == 1 and s.count() == 2, "ölünce bulut bırakmalı")

func test_can_mantari_iyilestirir_ve_susar() -> void:
	var s := _swarm()
	_put(s, "ENM_011", Vector3(6, 0, 0))
	s.spawn("ENM_010", Vector3(5, 0, 1), 0.0, 0)
	s.wake(0)
	s.hp[1] = 4.0
	s.mind[1]["klip_sn"] = 99.0 # Yerinde dursun.
	_run(s, 200, Vector3(-6, 0, 0))
	t.check(_heard("iyilestir") >= 1 and s.hp[1] > 4.0, "yaralı arkadaşını iyileştirmeli")
	s.hp[1] = 4.0
	for n in 400:
		s.tick(STEP, Vector3(-6, 0, 0), 0.0)
		if s.mind[0].has("cal"):
			break
	s.wound(0, float(s.mind[0]["tam"]) * 0.3)
	_run(s, 3, Vector3(-6, 0, 0))
	t.check(_heard("sustu") == 1 and not s.mind[0].has("cal"), "ağır darbede susmalı")
	s.pos[0] = Vector3(1.4, 0, 0)
	t.check(_run(s, 260, Vector3.ZERO) > 0.0 and _heard("spor_halka") >= 1 and s.blow["etki"].has("zehir"), "dibindekine spor halkası")

func test_kokayak_alttan_gelir() -> void:
	var s := _swarm()
	_put(s, "ENM_012", Vector3(6, 0, 0))
	t.check(s.mind[0].has("gizli") and s.mind[0].has("klip_an"), "gömülü beklemeli")
	var hero := Vector3(0.5, 0, 0)
	var struck := 0.0
	var warned := -1.0
	for n in 420:
		var hit: float = s.tick(STEP, hero, 0.0)
		if warned < 0.0 and _heard("kok_titrer") == 1:
			warned = n * STEP
		if _heard("kok_fiskir") == 1 and struck == 0.0:
			struck = n * STEP
			t.check(hit >= 18.0, "fışkırma vurmalı: %f" % hit)
	t.check(warned > 0.0 and absf(struck - warned - 0.8) < 0.05, "uyarı 0,8 sn olmalı: %f" % (struck - warned))
	t.check(_heard("dal") >= 1, "yeniden dalmalı")
	# Kaçan vurulmaz.
	s = _swarm()
	_put(s, "ENM_012", Vector3(6, 0, 0))
	var hurt := 0.0
	for n in 300:
		if _heard("kok_titrer") == 1:
			hero = Vector3(-4, 0, 0)
		if _heard("kok_fiskir") == 0:
			hurt = maxf(hurt, s.tick(STEP, hero, 0.0))
	t.check(hurt == 0.0, "uyarıdan kaçan vurulmamalı")

func test_guvercin_isigin_cevresinde_doner_ve_sondurur() -> void:
	var s := _swarm()
	var site := Kit.Site.new()
	site.lamp = {"yer": Vector3(6, 2, 0), "acik": true}
	s.world = site
	_put(s, "ENM_013", Vector3(6, 0, 2))
	s.wake(0)
	_run(s, 500, Vector3(1, 0, 0))
	t.check(site.smothered >= 1 and _heard("fener_sondur") >= 1, "feneri söndürmeli")
	t.check(_heard("nisan_alir") >= 1 and _heard("zarf_atar") >= 1, "nişan alıp atmalı")
	t.check(s.shots.all(func(x: Dictionary) -> bool: return x["cizim"] == "zarf"), "mermisi zarf olmalı")

func test_kutuk_cizdigi_yoldan_seker() -> void:
	var s := _swarm()
	for z in range(-12, 12):
		s.ground.walls[Vector2i(-7, z)] = true
	for x in range(-12, 12):
		s.ground.walls[Vector2i(x, 5)] = true
	s.spawn("ENM_014", Vector3(1, 0, 0), 0.0) # Öbeksiz: uzaktaki kahraman onu uyutmaz.
	s.timer[0] = 0.0
	s.tick(STEP, Vector3(-3, 0, 2.2), 0.0)
	t.check(s.phase[0] == 1 and s.signs.size() >= 2, "yolu önceden çizilmeli: %d" % s.signs.size())
	var path: Array = s.mind[0]["yol"]
	var stops: Array[Vector3] = []
	s.rammed.connect(func(at: Vector3, _w: Vector3) -> void: stops.append(at))
	for n in 420:
		s.tick(STEP, Vector3(40, 0, 40), 0.0)
		if s.phase[0] == 0 and n > 80:
			break
	t.check(_heard("seker") == 2 and stops.size() >= 2, "iki kez sekmeli: %d" % _heard("seker"))
	for n in mini(stops.size(), path.size()):
		t.check(stops[n].distance_to(path[n][1]) < 0.3, "sekme yeri çizilenden farklı: %s / %s" % [stops[n], path[n][1]])
	s.springs.append(Vector3(3, 0, 0))
	t.check(LogMind.bounce(s, Vector3(1, 0, 0), Vector3(2.2, 0, 0), Vector3.RIGHT).x < 0.0, "zıplatan şapkadan sekmeli")

func test_odunc_ses_ceker_ve_susturulur() -> void:
	var s := _swarm()
	_put(s, "ENM_015", Vector3(5, 0, 0))
	t.check(s.mind[0].has("arkadan"), "sırtı dönük beklemeli")
	s.wake(0)
	var hero := Vector3.ZERO
	var pulled := 0
	for n in 260:
		s.tick(STEP, hero, 0.0)
		pulled += int(s.tug.x > 1.0)
	t.check(pulled > 20 and _heard("cekme") >= 1 and s.tug.length() < 20.0, "çekmeli: %d kare" % pulled)
	for n in 900:
		s.tick(STEP, hero, 0.0)
		if s.mind[0].has("hamle"):
			break
	s.wound(0, float(s.mind[0]["tam"]) * 0.4)
	s.tick(STEP, hero, 0.0)
	t.check(_heard("sustu") == 1 and s.signs.is_empty(), "ağır darbede susmalı, uyarısı silinmeli")
	# Benzersizin yankıları vuramaz, ganimet bırakmaz.
	s = _swarm()
	_put(s, "ENM_015", Vector3(5, 0, 0), 2)
	s.wake(0)
	s.tick(STEP, hero, 0.0)
	s.tick(STEP, hero, 0.0)
	t.check(s.count() == 3 and s.damage_of(1) == 0.0, "iki yankı: %d" % s.count())
	var got: Array = []
	s.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: got.append(d))
	_run(s, 700, Vector3(-3, 0, 0))
	t.check(got.size() == 2 and got.all(func(d: Dictionary) -> bool: return d.has("ganimetsiz") and d["tecrube"] == 0.0), "yankı solmalı")
	t.check(t._loot().drops(got[0] if not got.is_empty() else {}, 0.0).is_empty(), "yankı ganimet bırakmamalı")

func test_bulut_zehirler_ve_atesle_zincirleme_patlar() -> void:
	var s := _swarm()
	s.Clouds.add(s, Vector3.ZERO, 2.0, 9.0, {"etki": {"zehir": [3.0, 2.0]}})
	s.Clouds.add(s, Vector3(3.5, 0, 0), 2.0, 9.0, {})
	s.Clouds.add(s, Vector3(20, 0, 0), 2.0, 9.0, {})
	var p: Node = t._player()
	_run(s, 25, Vector3.ZERO)
	s.Harm.strike_hero(p, s, 0.0, 0.5)
	t.check(p.fx.has("zehir") and p.health.hp == p.health.max_hp, "içindeki zehirlenmeli")
	p.free()
	s.spawn("ENM_014", Vector3(1, 0, 0), 0.0, 0)
	var full: float = s.hp[0]
	s.damage_area(Vector3(-2.5, 0, 0), 1.0, 1.0, "ates")
	t.check(s.clouds.size() == 3 and s.clouds[0].has("fitil"), "patlamadan önce fitil yanmalı")
	_run(s, 70, Vector3(-9, 0, 0))
	t.check(_heard("spor_patla") == 2 and s.clouds.size() == 1, "yakındakiler patlamalı, uzaktaki kalmalı: %d" % _heard("spor_patla"))
	t.check(s.hp[0] < full * 0.8, "patlama canavarı yakmalı")

func test_her_ozellikle_calisir() -> void:
	for id: String in ["ENM_010", "ENM_011", "ENM_012", "ENM_013", "ENM_014", "ENM_015", "ENM_016"]:
		for gift: String in ["hizli", "zirhli", "atesli", "cagiran", "isinlanan", "aura", "vampir", "tas", "bolunen"]:
			var s := _swarm()
			_put(s, id, Vector3(4, 0, 0), 2)
			t.check(s.traits[0].all(func(g: String) -> bool: return not g in s.defs[id].get("yasak_ozellik", [])), id + " yasak özellik almış")
			s.traits[0] = [gift]
			s.wake(0)
			_run(s, 200, Vector3(sin(id.length()), 0, 1))
			while s.count() > 0:
				s.hit(s.count() - 1, 1e6)
			_run(s, 200, Vector3.ZERO)
			t.check(s.signs.is_empty(), "%s %s: ölenin uyarısı kaldı" % [id, gift])

func test_ana_satirinda_gecilecek_yer_var() -> void:
	var s := _swarm()
	for n in 30:
		s.clear()
		s.rng.seed = n
		s.spawn("BOS_002", Vector3.ZERO, 0.0, 0)
		var move: Dictionary = s.defs["BOS_002"]["hamleler"].filter(func(m: Dictionary) -> bool: return m["tur"] == "oku")[0]
		s.Moves.begin(s, 0, move, Vector3(0, 0, 7))
		var now: Dictionary = s.mind[0]["hamle"]
		var gold: Array = s.signs.filter(func(x: Dictionary) -> bool: return x["ton"] != Color.WHITE)
		t.check(gold.size() == 2 and s.signs.size() == 14, "altın yer 2 kelime olmalı")
		var spot: Vector3 = (Oku.word_at(s, 0, now, now["bos"]) + Oku.word_at(s, 0, now, now["bos"] + 1)) * 0.5
		var stand := Vector3(spot.x, 0, 7)
		t.check(absf(spot.x) < 6.0 * 1.4, "boşluğa 1,4 sn'de yetişilebilmeli: %f" % spot.x)
		s.awake[0] = 0 # Yalnız mermiler yürüsün.
		s.Moves.KINDS["oku"].strike(s, 0, now, stand)
		var hit := 0.0
		for k in 200:
			hit = s.Brain.move_shots(s, STEP, stand, hit)
		t.check(s.shots.is_empty() and hit == 0.0, "altın yerde duran vurulmamalı")
	# Okurken arkasından vuran daha çok acıtır.
	s.packs[-9] = {"yer": Vector3(0, 0, -5), "sag": 0, "uyuyan": 0}
	t.check(is_equal_approx(s.Harm.dealt(s, 0, 10.0, "fiziksel"), 15.0), "arkadan 1,5 kat")

func test_ana_evreleri_ve_olumu() -> void:
	var s := _swarm()
	s.spawn("BOS_002", Vector3(0, 0, -4), 0.0, 0)
	s.wake(0)
	var stages: Array = []
	s.boss_stage.connect(func(n: int) -> void: stages.append(n))
	var last := ""
	for part in 3:
		for n in 60 * 45:
			s.tick(STEP, Vector3(sin(n * 0.01) * 5.0, 0, 3), 0.0)
		if part < 2:
			s.hp[0] = float(s.mind[0]["tam"]) * [0.69, 0.39][part]
			s.tick(STEP, Vector3.ZERO, 0.0)
			var before: float = s.hp[0]
			s.hit(0, 100.0)
			t.check(s.hp[0] == before and s.mind[0]["klip"] == "stage", "evre geçişinde dokunulmaz olmalı")
	t.check(stages == [2, 3], "evreler: %s" % str(stages))
	for x: Array in said:
		if String(x[0]).begins_with("hamle_") and x[2]["id"] == "BOS_002":
			t.check(x[0] != last, "aynı hamle art arda: " + last)
			last = x[0]
	for move: Dictionary in s.defs["BOS_002"]["hamleler"]:
		t.check(_heard("hamle_" + move["tur"]) >= 1, "hiç yapılmadı: " + move["tur"])
		t.check(s.Moves.KINDS.has(move["tur"]), "hamle türü yok")
	t.check(_heard("arena") == 2 and s.count() <= 17, "arena olayı ve çağrı sınırı: %d canavar" % s.count())
	var got: Array = []
	s.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: got.append(d))
	s.hit(s.boss_index(), 1e9)
	s.tick(STEP, Vector3.ZERO, 0.0)
	t.check(s.boss_index() < 0 and s.count() == 0 and s.shots.is_empty() and s.signs.is_empty(), "ölünce harfleri de dağılmalı")
	var drops: Array = t._loot().drops(got[0], 0.0)
	t.check(drops.any(func(d: Dictionary) -> bool: return d["tur"] == "esya" and d["esya"]["nadirlik"] in ["benzersiz", "set", "nadir"]), "boss adlı eşya bırakmalı")

func test_perde2_verisi_ve_kesimleri() -> void:
	var s := _swarm()
	var text := FileAccess.get_file_as_string("res://localization/metin.csv")
	for id: String in s.defs:
		if not id in ["BOS_002"] and not (id > "ENM_009" and id < "ENM_017"):
			continue
		var data: Dictionary = s.defs[id]
		var bank: Dictionary = load("res://game/scripts/enemies/pose_bank.gd").of(data["model"])["clips"]
		for move: Dictionary in data.get("hamleler", []):
			t.check(bank.has(move["klip"]), "%s klibi yok: %s" % [id, move["klip"]])
			t.check(float(move["klip_sn"]) <= bank[move["klip"]]["length"] + 0.01, "%s %s: süre klipten uzun" % [id, move["klip"]])
		for n in int(data.get("adlar", 0)):
			t.check(text.contains("%s_TITLE_%d," % [id, n + 1]), id + " adı yok")
		t.check(text.contains(id + "_NAME,"), id + " ismi yok")
		var cut := Remains.of(data["model"])
		for part: String in cut:
			t.check(cut[part]["ag"].get_surface_count() > 0, "%s:%s boş kesildi" % [data["model"], part])

## Uyanık 60 canavarla mantık süresi (GDD 11): 6 ms. Paylaşılan makinede oynar, sınır geniş tutulur.
func test_perde2_mantik_suresi() -> void:
	var s := _swarm()
	for k in 60:
		s.spawn("ENM_0%d" % (10 + k % 7), Vector3(cos(k), 0, sin(k)) * (4.0 + k * 0.1), 0.0, k / 6)
		s.awake[k] = 1
	_run(s, 30, Vector3.ZERO)
	var from := Time.get_ticks_usec()
	_run(s, 240, Vector3.ZERO)
	var ms := (Time.get_ticks_usec() - from) / 240000.0
	print("     60 uyanık canavar: %.2f ms" % ms)
	t.check(ms < 12.0, "mantık ağır: %.2f ms" % ms)
