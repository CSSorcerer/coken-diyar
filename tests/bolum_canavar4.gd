extends RefCounted
## 4. bölümün canavarları (GDD 17): her davranışın kuralı, yolun 3. perdeden buraya bağlanması. Zamanın durması gerçek sahnede: tests/durus_oyun.gd.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Remains := preload("res://game/scripts/fx/remains.gd")
const Anim := preload("res://game/scripts/enemies/swarm_anim.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
const AshRain := preload("res://game/scripts/map/mechanics/ash.gd")
const Dead := preload("res://game/scripts/fx/deaths_act4.gd")
const STEP := 1.0 / 60.0
const IDS := ["ENM_030", "ENM_031", "ENM_032", "ENM_033", "ENM_034", "ENM_035", "ENM_036", "ENM_037"]

var t: SceneTree ## tests/run.gd
var said: Array = []

func _swarm() -> RefCounted:
	var db: Node = t._db()
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_").duplicate(true)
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

func _put(s: RefCounted, id: String, at: Vector3, rank := 0, pack := 0) -> int:
	s.spawn(id, at, 0.0, pack, rank)
	s.Act2.settle(s, s.count() - 1)
	return s.count() - 1

func test_memur_damgalar() -> void:
	var s := _swarm()
	_put(s, "ENM_030", Vector3(4, 0, 0))
	s.wake(0)
	s.mind[0]["damga"] = 0.0
	_run(s, 2, Vector3.ZERO)
	t.check(_heard("damga_kalkar") == 1 and s.signs.size() == 1 and s.shots.is_empty(), "önce yolu yerde görünmeli")
	_run(s, 31, Vector3.ZERO)
	t.check(s.shots.size() == 1 and s.shots[0]["cizim"] == "damgali", "yarım saniye sonra yaprak uçmalı")
	var hit := _run(s, 30, Vector3.ZERO)
	t.check(is_equal_approx(hit, float(s.defs["ENM_030"]["hasar"]) * 0.6) and s.blow["etki"].has("isaret"), "damga işaretlemeli: %f" % hit)
	# Nişan alırken sersemleyen atamaz.
	s = _swarm()
	_put(s, "ENM_030", Vector3(4, 0, 0))
	s.wake(0)
	s.mind[0]["damga"] = 0.0
	_run(s, 5, Vector3.ZERO)
	s.Harm.afflict(s, 0, "sersem", 1.0, 1.0)
	_run(s, 50, Vector3(-9, 0, 0))
	t.check(s.shots.is_empty() and s.signs.is_empty(), "sersemleyen damgasını düşürmeli, yerdeki işareti silinmeli")

func test_sahte_fener() -> void:
	var s := _swarm()
	s.defs["ENM_031"]["sahte_ganimet"] = 1.0
	for k in 3:
		_put(s, "ENM_031", Vector3(8, 0, 0))
	var near := INF
	for a in 3:
		for b in a:
			near = minf(near, s.pos[a].distance_to(s.pos[b]))
	t.check(near > 1.8, "lambalar yan yana durmamalı: %.1f" % near)
	t.check(s.mind[0].has("gizli") and s.mind[0]["klip"] == "hide" and s.mind[0].has("sahte") and s.nearest(s.pos[0], 9.0, 9).is_empty(), "kılıkta hedef olmamalı, yemi görünmeli")
	s.pos[0] = Vector3(8, 0, 0)
	s.pos[1] = Vector3(8, 0, 6)
	s.wake(0)
	_run(s, 60, Vector3(3, 0, 0))
	t.check(s.mind[0].has("gizli") and s.pos[0] == Vector3(8, 0, 0), "öbeği uyansa da uzaktakine kıpırdamamalı")
	_run(s, 2, Vector3(6, 0, 0))
	t.check(not s.mind[0].has("gizli") and s.mind[1].has("gizli") and _heard("kalk") == 1 and not s.mind[0].has("sahte"), "yalnız dibine gelinen kalkmalı, yemi kaybolmalı")
	t.check(_run(s, 40, Vector3(7.0, 0, 0)) >= float(s.defs["ENM_031"]["hasar"]), "ağzını kapamalı")
	s.damage_area(s.pos[1], 0.5, 1.0)
	_run(s, 2, Vector3(20, 0, 20))
	t.check(not s.mind[1].has("gizli"), "vurulan lamba açılmalı")

func test_hamal_kabugu() -> void:
	var s := _swarm()
	_put(s, "ENM_032", Vector3(3, 0, 0))
	s.wake(0)
	_run(s, 10, Vector3(1, 0, 0))
	var full: float = s.mind[0]["tam"]
	s.hit(0, 10.0)
	t.check(is_equal_approx(full - s.hp[0], 2.0), "önden darbenin beşte biri geçmeli: %f" % (full - s.hp[0]))
	t.check(_heard("kabuk_tutar") == 1, "siper olayı")
	s.packs[-9]["yer"] = s.pos[0] + Vector3(2, 0, 0)
	s.hit(0, 10.0)
	t.check(is_equal_approx(full - s.hp[0], 12.0), "arkadan darbe olduğu gibi geçmeli")
	# Yavaş döner: çevresini dolanan sırtını bulur.
	s.pos[0] = Vector3(3, 0, 0)
	_run(s, 6, Vector3(4.5, 0, 0))
	t.check((s.mind[0]["on"] as Vector3).x < 0.0, "bir anda dönmemeli")
	_run(s, 150, Vector3(9, 0, 0))
	t.check((s.mind[0]["on"] as Vector3).x > 0.9, "sonunda dönmeli")
	s.packs[-9]["yer"] = s.pos[0] + Vector3(2, 0, 0)
	s.hit(0, full * 0.4)
	t.check(_heard("kabuk_kirilir") == 1 and s.mind[0].has("ciplak") and s.count() == 1, "ağır darbe kabuğu kırmalı")
	t.check(s.mind[0]["klip"] == "break", "kırılma klibi")
	_run(s, 60, s.pos[0] + Vector3(6, 0, 0))
	t.check(s.mind[0]["klip"] in ["bare", "bare_run"] and is_equal_approx(s.damage_of(0), float(s.defs["ENM_032"]["hasar"]) * 0.5), "altındaki adam zayıf vurur")
	# Küçük darbeler de birikir.
	s = _swarm()
	_put(s, "ENM_032", Vector3(3, 0, 0))
	s.wake(0)
	_run(s, 5, Vector3(1, 0, 0))
	for k in 14:
		s.hit(0, 10.0)
	t.check(_heard("kabuk_kirilir") == 1 and s.count() == 1, "birikenler de kırmalı")

func test_hamal_sandigi() -> void:
	var s := _swarm()
	_put(s, "ENM_032", Vector3(2, 0, 0))
	s.wake(0)
	s.mind[0]["sandik"] = 0.0
	_run(s, 3, Vector3.ZERO)
	t.check(s.signs.size() == 1 and s.mind[0]["klip"] == "slam", "koni önceden belli olmalı")
	var hit := 0.0
	for n in 60:
		s.pos[0] = Vector3(2, 0, 0)
		hit = maxf(hit, s.tick(STEP, Vector3.ZERO, 0.0))
	t.check(is_equal_approx(hit, float(s.defs["ENM_032"]["hasar"])) and s.blow["etki"].has("sersem") and _heard("sandik_carpar") == 1, "sandık sersemletmeli")

func test_kul_katibi() -> void:
	var s := _swarm()
	_put(s, "ENM_033", Vector3(6, 0, 0))
	s.wake(0)
	s.mind[0]["okur_sn"] = 0.0
	_run(s, 2, Vector3.ZERO)
	t.check(s.signs.size() == 5 and s.shots.is_empty(), "beş yol önceden yanmalı: %d" % s.signs.size())
	_run(s, 31, Vector3.ZERO)
	t.check(s.shots.size() == 5 and s.shots.all(func(x: Dictionary) -> bool: return x["cizim"] == "kul_mektup"), "beş mektup: %d" % s.shots.size())
	t.check(_run(s, 70, Vector3.ZERO) > 0.0 and s.blow["tur"] == "ates" and s.blow["etki"].has("yanik"), "yanan mektup yakmalı")
	for id: String in IDS:
		t.check(AshRain.burns(s.defs[id]) == (id in ["ENM_033", "ENM_034"]), id + ": külün içinden yalnız ateşliler parlar")

func test_curuf_koz_ve_bolunme() -> void:
	var s := _swarm()
	_put(s, "ENM_034", Vector3(6, 0, 0))
	s.wake(0)
	_run(s, 170, Vector3.ZERO)
	var list: Array = s.packs[-7]["koz"]
	t.check(list.size() >= 2 and list.size() <= 4, "saniyede bir köz: %d" % list.size())
	s.tick(STEP, list[-1]["pos"], 0.0)
	t.check(s.breath.size() == 1 and s.breath[0].has("yanik"), "közde duran yanmalı")
	s.breath.clear()
	_run(s, 10, list[-1]["pos"])
	t.check(s.breath.is_empty(), "her karede yeniden yanmamalı")
	var gone: Array = []
	s.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: gone.append(d))
	var full: float = s.mind[0]["tam"]
	s.hit(0, 1e5)
	t.check(s.count() == 1 and s.mind[0]["klip"] == "split" and gone.is_empty(), "ölmeden ayrılmalı")
	s.hit(0, 1e5)
	t.check(s.count() == 1 and _run(s, 20, s.pos[0]) == 0.0, "ayrılırken dokunulmaz ve zararsız")
	_run(s, 30, Vector3(-9, 0, 0))
	t.check(s.count() == 2 and gone.size() == 1 and gone[0]["look"].has("bolundu"), "iki yarı kalkmalı: %d" % s.count())
	t.check(s.mind.all(func(m: Dictionary) -> bool: return is_equal_approx(m["tam"], full * 0.35) and is_equal_approx(m["boy"], 0.6)), "yarının canı ve boyu")
	for k in 2:
		s.hit(0, 1e5)
	t.check(s.count() == 0, "yarılar yeniden bölünmemeli")
	# Yanarak ölen de, ayrılırken ateşe değen de takılıp kalmaz.
	_put(s, "ENM_034", Vector3(2, 0, 0))
	s.Harm.afflict(s, 0, "zehir", 1e6, 5.0)
	for k in 150:
		_run(s, 1, Vector3(-9, 0, 0))
		if s.count() == 1:
			s.Harm.afflict(s, 0, "zehir", 10.0, 5.0)
	t.check(s.count() == 2, "zehirlenirken de ikiye ayrılmalı: %d" % s.count())
	s.clear()
	# Yarıkta ayrılırken karosu düşen, düşer.
	_put(s, "ENM_034", Vector3(2, 0, 0))
	s.hit(0, 1e5)
	s._remove(0, true)
	t.check(s.count() == 0, "boşluğa düşen bölünmemeli")

func test_tikirdak_es_zamanli() -> void:
	var s := _swarm()
	for k in 4:
		_put(s, "ENM_035", Vector3(9, 0, k * 3.0), 0, k)
		s.wake(k)
	var hero := Vector3(-3, 0, 0)
	_run(s, 100, hero)
	var moved := 0
	var together := true
	for n in 170:
		var before: Array = s.pos.duplicate()
		s.tick(STEP, hero, 0.0)
		var goes := 0
		for k in 4:
			goes += int((s.pos[k] as Vector3).distance_to(before[k]) > 0.03)
		together = together and (goes == 0 or goes >= 3)
		moved += int(goes >= 3)
		if s.pos.any(func(p: Vector3) -> bool: return p.distance_to(hero) < 2.0):
			break
	t.check(together and moved > 20, "bütün sürü aynı anda yürür, aynı anda durur (%d)" % moved)
	t.check(_heard("tik") >= 2 and absi(_heard("tik") - _heard("tak")) <= 1, "tık ve tak birer kez duyulur")
	# Dururken ısırmaz.
	while not s.mind[0].has("durur"):
		s.tick(STEP, hero, 0.0)
	t.check(s.tick(STEP, s.pos[0], 0.0) == 0.0, "duran tazı ısırmamalı")
	# Çeyrek Kala: üç adımı birden.
	s = _swarm()
	_put(s, "ENM_035", Vector3(9, 0, 0), 2)
	s.wake(0)
	_run(s, 420, Vector3.ZERO)
	t.check(_heard("uc_adim") >= 1, "benzersiz üç adım atmalı")

func test_saniye_kolu() -> void:
	var s := _swarm()
	s.defs["ENM_036"]["savustur"]["sans"] = 1.0
	_put(s, "ENM_036", Vector3(3, 0, 0))
	s.wake(0)
	for n in 300:
		s.tick(STEP, Vector3.ZERO, 0.0)
		if s.mind[0].get("hal", "") == "durus":
			break
	t.check(s.mind[0].get("hal", "") == "durus" and _heard("kilic_kalkar") == 1, "kılıç duruşuna geçmeli")
	var life: float = s.hp[0]
	s.hit(0, 1e5)
	t.check(s.count() == 1 and s.hp[0] == life and _heard("savustur") == 1, "duruşta vurulan savuşturulur")
	var hit := 0.0
	for n in 80:
		hit = maxf(hit, s.tick(STEP, Vector3.ZERO, 0.0))
	t.check(_heard("belirir") == 1 and _heard("sapladi") == 1 and is_equal_approx(hit, float(s.defs["ENM_036"]["hasar"])), "kırpılıp yerinde duranı saplamalı: %f" % hit)
	t.check(s.mind[0]["hal"] == "acik" and not s.mind[0].has("dokunulmaz"), "ardından açık kalmalı")
	life = s.hp[0]
	s.hit(0, 5.0)
	t.check(s.hp[0] < life, "açıkken vurulur")
	# Hattından çekilen kurtulur.
	while s.mind[0]["hal"] != "sapla":
		s.tick(STEP, Vector3.ZERO, 0.0)
	var way: Vector3 = s.aim[0]
	var aside: Vector3 = Vector3(-way.z, 0, way.x) * 2.0
	hit = 0.0
	while s.mind[0]["hal"] == "sapla":
		hit = maxf(hit, s.tick(STEP, aside, 0.0))
	t.check(hit == 0.0, "yana çekilen vurulmamalı")
	# Sersemletme savuşturmayı bozar.
	while s.mind[0]["hal"] != "durus":
		s.tick(STEP, Vector3.ZERO, 0.0)
	s.Harm.afflict(s, 0, "sersem", 1.0, 1.0)
	s.hit(0, 1e5)
	t.check(s.count() == 0, "sersemken savuşturamaz")

func test_imzasiz_sarilir() -> void:
	var s := _swarm()
	_put(s, "ENM_037", Vector3(3.6, 0, 0))
	s.wake(0)
	s.mind[0]["atil"] = 0.0
	_run(s, 2, Vector3.ZERO)
	t.check(s.signs.size() == 1 and _heard("kollar_acilir") == 1, "atılacağı yol belli olmalı")
	var hit := _run(s, 60, Vector3.ZERO)
	t.check(hit >= float(s.defs["ENM_037"]["hasar"]) and _heard("sarilir") == 1 and s.mind[0].get("atil", 0.0) > 0.0, "sarılmalı")
	t.check(s.defs["ENM_037"]["dogus_klip"] == "rise" and s.defs["ENM_037"]["ganimetsiz"], "çağrılan ulak kumaştan kalkar, ganimet bırakmaz")

## Modelde olmayan klip istenmemeli, kesilen parça boş çıkmamalı; ölüm ve vuruş tablosu tam olmalı.
func test_klip_parca_ses() -> void:
	var s := _swarm()
	var wanted := {"ENM_030": ["stamp"], "ENM_031": ["hide", "rise"], "ENM_032": ["slam", "guard", "break", "bare", "bare_run"], "ENM_034": ["split"], "ENM_035": ["pause"], "ENM_036": ["lunge", "parry", "blink"], "ENM_037": ["dash", "rise"]}
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))
	var looks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/olay.json"))["beden"]
	for id: String in IDS:
		var clips: Dictionary = Anim.PoseBank.of(s.defs[id]["model"])["clips"]
		for clip: String in wanted.get(id, []):
			t.check(clips.has(clip), "%s: %s klibi yok" % [id, clip])
		for part: String in Remains.cuts(s.defs[id]["model"]):
			t.check((Remains.of(s.defs[id]["model"])[part]["ag"] as Mesh).get_surface_count() > 0, "%s: %s boş kesildi" % [id, part])
		t.check(Dead.BODIES.has(looks.get(id, "")) and Dead.kit(looks[id]) == Dead, id + ": bedeni yok")
		t.check(rules["canavarlar"].has(id) and rules["olaylar"].has(String(rules["canavarlar"][id]["ad"]) + "_olur"), id + ": sesi yok")
	t.check(Dead.kit("madenci") == Dead.Act3 and Dead.kit("mantar") == Dead.Act2, "eski gövdeler kendi perdesinde")

## Yol: 3. perde bitince 4. açılır; konak yoksa doğrudan şehre. Henüz verisi olmayan yere merdiven konmaz.
func test_yol_dorduncu_perdeye() -> void:
	var db: Node = t._db()
	t.check(Acts.is_open(db, 4) and Acts.door(db, 4) == ("MAP_019" if db.has_id("MAP_019") else "MAP_004"), "4. perdenin kapısı")
	t.check(Acts.stops(db, 4).slice(-3) == ["MAP_004", "MAP_006", "MAP_005"], "geçit taşları: %s" % str(Acts.stops(db, 4)))
	for pair: Array in [["MAP_004", "MAP_006"], ["MAP_006", "MAP_005"], ["MAP_005", "MAP_021" if db.has_id("MAP_021") else ""]]:
		t.check(Acts.leads(db, db.get_data(pair[0])) == pair[1], "%s çıkışı" % pair[0])
		var map: Dictionary = db.get_data(pair[0])
		t.check(Acts.living(db, map, "dusmanlar") == map["dusmanlar"] and Acts.living(db, map, "tuzaklar") == map["tuzaklar"], pair[0] + ": canavarı ve tuzağı veride")
	var hidden: Node = t._db()
	hidden._items.erase("MAP_019")
	t.check(Acts.is_open(hidden, 4) and Acts.door(hidden, 4) == "MAP_004" and not Acts.stops(hidden, 4).has("MAP_019"), "konaksız yol")
	hidden._items.erase("MAP_004")
	t.check(not Acts.is_open(hidden, 4), "ilk bölgesiz perde kapalı")
	hidden.free()
	db.free()
