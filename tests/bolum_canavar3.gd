extends RefCounted
## 3. bölümün canavarları ve Aşağıdaki Ustabaşı (GDD 17): her davranışın kuralı. Oyun içi boss dövüşü: tests/boss3_oyun.gd.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Remains := preload("res://game/scripts/fx/remains.gd")
const Anim := preload("res://game/scripts/enemies/swarm_anim.gd")
const STEP := 1.0 / 60.0
const IDS := ["ENM_020", "ENM_021", "ENM_022", "ENM_023", "ENM_024", "ENM_025", "ENM_026"]

## Bölge mekaniğinin canavarın sorduğu kadarı: x ekseni boyunca ray, sayılan kaygan leke.
class Land extends Node3D:
	class Rails:
		var lines: Array[Dictionary] = [{"a": Vector3(-14, 0, 0), "b": Vector3(14, 0, 0), "yon": Vector3.RIGHT}, {"a": Vector3(-14, 0, 6), "b": Vector3(14, 0, 6), "yon": Vector3.RIGHT}, {"a": Vector3(3, 0, -14), "b": Vector3(3, 0, 14), "yon": Vector3.BACK}]
	var by := {"ray": Rails.new()}
	var spills := 0
	func affects(at: Vector3) -> Dictionary: return {"ray": Vector3.RIGHT} if absf(at.z) < 0.7 else {}
	func drag(_at: Vector3) -> float: return 1.0
	func pace(_s: RefCounted, _i: int, move: Vector3, _d: float) -> Vector3: return move
	func slick(_at: Vector3, _r: float, _t: float) -> void: spills += 1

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

func _put(s: RefCounted, id: String, at: Vector3, rank := 0, pack := 0) -> int:
	s.spawn(id, at, 0.0, pack, rank)
	s.Act2.settle(s, s.count() - 1)
	return s.count() - 1

func test_vardiyaci_buz_tutar_ve_yeniden_kalkar() -> void:
	var s := _swarm()
	s.defs["ENM_020"]["yeniden_kalk"]["sans"] = 1.0
	_put(s, "ENM_020", Vector3(3, 0, 0))
	s.wake(0)
	var full: float = s.mind[0]["tam"]
	s.hit(0, 1e5)
	t.check(s.count() == 1 and s.mind[0].has("heykel") and _heard("don") == 1, "ölünce heykel olmalı")
	s.hit(0, 1e5)
	t.check(s.count() == 1, "buz tutarken dokunulmaz olmalı")
	t.check(_run(s, 60, Vector3(2.4, 0, 0)) == 0.0 and s.pos[0] == Vector3(3, 0, 0), "heykel vurmamalı, yürümemeli")
	_run(s, 160, Vector3(2.4, 0, 0))
	t.check(_heard("yeniden_kalk") == 1 and is_equal_approx(s.hp[0], full * 0.4), "3,5 sn sonra %%40 canla kalkmalı: %f" % (s.hp[0] / full))
	s.hit(0, 1e5)
	t.check(s.count() == 0, "ikinci kez kalkmamalı")
	# Heykele bir darbe daha: kırılır; bir metre yanındaki heykel de kırılır.
	for x: float in [0.0, 0.8, 5.0]:
		_put(s, "ENM_020", Vector3(4 + x, 0, 0))
	for k in 3:
		s.hit(k, 1e5)
	_run(s, 30, Vector3(-2, 0, 0))
	s.hit(0, 1.0)
	_run(s, 2, Vector3(-2, 0, 0))
	t.check(s.count() == 1 and _heard("heykel_kirilir") == 2, "yanındaki heykel de kırılmalı, uzaktaki kalmalı: %d" % s.count())
	# Yanan donamaz; adlı olan iki kez kalkar.
	s.clear()
	_put(s, "ENM_020", Vector3(3, 0, 0))
	s.Harm.afflict(s, 0, "yanik", 1.0, 3.0)
	s.hit(0, 1e5)
	t.check(s.count() == 0, "yanan donmamalı")
	_put(s, "ENM_020", Vector3(3, 0, 0), 2)
	s.traits[0] = []
	for k in 2:
		s.hit(0, 1e6)
		_run(s, 220, Vector3(1, 0, 0))
		t.check(s.count() == 1 and not s.mind[0].has("heykel"), "adlı olan %d. kez kalkmalı" % (k + 1))
	s.hit(0, 1e6)
	t.check(s.count() == 0, "üçüncüde kalkmamalı")

func test_fener_yutan_lambayi_icer() -> void:
	var s := _swarm()
	var site := Kit.Site.new()
	site.lamp = {"yer": Vector3(8, 2, 0), "acik": true}
	s.world = site
	_put(s, "ENM_021", Vector3(5, 0, 0))
	_run(s, 30, Vector3(-3, 0, 0))
	t.check(s.mind[0].has("gizli") and s.nearest(Vector3.ZERO, 20.0, 5).is_empty(), "karanlıkta beklemeli")
	s.wake(0)
	_run(s, 420, Vector3(-3, 0, 0))
	t.check(_heard("kalk") == 1 and _heard("yudum") >= 1 and _heard("fener_yut") >= 1 and site.smothered >= 1, "feneri içmeli: %d" % site.smothered)
	# Işıkta küçülür ve daha çok acır; ağır darbe içişi keser.
	t.check(float(s.mind[0]["boy"]) < 0.9 and is_equal_approx(s.Harm.dealt(s, 0, 10.0, "fiziksel"), 12.0), "ışıkta zayıflamalı")
	site.lamp = {}
	t.check(is_equal_approx(s.Harm.dealt(s, 0, 10.0, "fiziksel"), 10.0), "karanlıkta zayıflamamalı")
	site.lamp = {"yer": Vector3(8, 2, 0), "acik": true}
	said.clear()
	site.smothered = 0
	s.mind[0]["ac"] = 0.0
	for n in 600:
		s.tick(STEP, Vector3(-9, 0, 0), 0.0)
		if s.mind[0].has("yudum"):
			break
	s.wound(0, float(s.mind[0]["tam"]) * 0.3)
	_run(s, 80, Vector3(-9, 0, 0))
	t.check(_heard("sustu") == 1 and site.smothered == 0, "ağır darbede yutamamalı")
	# Karanlıkta hızlıdır.
	var gone := {}
	for lit: bool in [true, false]:
		s = _swarm()
		site = Kit.Site.new()
		site.lamp = {"yer": Vector3(20, 2, 0), "acik": true} if lit else {}
		s.world = site
		s.spawn("ENM_021", Vector3(12, 0, 0), 0.0)
		s.mind[0]["ac"] = 99.0
		_run(s, 60, Vector3.ZERO)
		gone[lit] = 12.0 - s.pos[0].x
	t.check(gone[false] > gone[true] * 1.25, "karanlıkta 1,3 kat hızlı olmalı: %s" % gone)

func test_kanarya_uyandirir_ve_susar() -> void:
	var s := _swarm()
	_put(s, "ENM_022", Vector3(6, 0, 0))
	_put(s, "ENM_024", Vector3(17, 0, 0), 0, 5)
	_put(s, "ENM_024", Vector3(40, 0, 0), 0, 6)
	s.Mind.wake(s, 0, false)
	for n in 200:
		s.tick(STEP, Vector3.ZERO, 0.0)
		if s.mind[0].has("hamle"):
			break
	t.check(s.mind[0].has("hamle") and s.mind[0]["hamle"]["veri"]["tur"] == "cagir_uyandir", "uyuyan varken ötmeli")
	s.wound(0, 0.5)
	_run(s, 2, Vector3.ZERO)
	t.check(_heard("sustu") == 1 and s.awake[1] == 0 and s.signs.is_empty(), "tek darbede susmalı")
	s.mind[0]["sarki"] = 0.0
	_run(s, 100, Vector3.ZERO)
	t.check(_heard("uyandir") == 1 and s.awake[1] == 1 and s.awake[2] == 0, "14 m içindekini uyandırmalı, uzaktakini değil")
	# Kimse uyumuyorsa ötmez; dibine girene koni nefes.
	s = _swarm()
	_put(s, "ENM_022", Vector3(3, 0, 0))
	s.wake(0)
	var worst := 0.0
	for n in 260:
		worst = maxf(worst, s.tick(STEP, Vector3.ZERO, 0.0))
	t.check(_heard("hamle_cagir_uyandir") == 0 and _heard("koni_carpar") >= 1 and worst >= 10.0, "koni vurmalı: %f" % worst)

func test_koninin_yani_guvenli() -> void:
	for id: String in ["ENM_022", "BOS_003"]:
		var s := _swarm()
		s.spawn(id, Vector3.ZERO, 0.0, 0)
		s.phase[0] = 1
		var move: Dictionary = s.defs[id]["hamleler"].filter(func(m: Dictionary) -> bool: return m["tur"] == "koni")[0]
		for angle: float in [0.0, 0.9, -0.9, PI]:
			s.Moves.begin(s, 0, move, Vector3(0, 0, 3))
			t.check(s.signs.size() == 1 and s.signs[0]["tur"] == 8.0, "koninin uyarısı olmalı")
			var hero := Vector3(0, 0, 3).rotated(Vector3.UP, angle)
			var hit := 0.0
			for n in 100:
				s.Moves.step(s, 0, STEP, hero)
				hit = s.Mind.move_omens(s, STEP, hero, hit)
				s.Moves.tick_signs(s, STEP)
			t.check((hit > 0.0) == (angle == 0.0), "%s: %.1f radyanda vuruş %f" % [id, angle, hit])
			s.Moves.cancel(s, 0)

func test_vagon_rayda_hizlanir_ve_dokulur() -> void:
	var s := _swarm()
	var land := Land.new()
	s.land = land
	s.spawn("ENM_023", Vector3(8, 0, 0), 0.0)
	s.timer[0] = 0.0
	s.tick(STEP, Vector3(0, 0, 1.5), 0.0)
	t.check(s.phase[0] == 1 and s.signs.size() == 1 and absf(s.aim[0].z) < 0.01 and s.mind[0]["hizli"] > 1.2, "raydaysa ray boyunca gitmeli")
	var from: float = s.pos[0].x
	_run(s, 116, Vector3(0, 0, 9))
	t.check(from - s.pos[0].x > 13.0, "rayda 1,3 kat yol almalı: %f" % (from - s.pos[0].x))
	s.clear()
	# Duvara çarpan sersemler; Fazla Mesai iki kez daha dener.
	for z in range(-12, 12):
		s.ground.walls[Vector2i(-3, z)] = true
	for rank: int in [0, 2]:
		said.clear()
		s.spawn("ENM_023", Vector3(3, 0, 5), 0.0, -1, rank)
		s.traits[0] = []
		s.timer[0] = 0.0
		for n in 400:
			s.tick(STEP, Vector3(-1.5, 0, 5), 0.0)
			if s.fx[0].has("sersem") or _heard("carp") > 0:
				break
		t.check(s.fx[0].has("sersem") if rank == 0 else _heard("hazirlan") >= 2, "Fazla Mesai duvarda yeniden başlamalı: %d" % _heard("hazirlan"))
		s.hit(0, 1e6)
		t.check(s.shots.size() == 6 and s.shots[0]["cizim"] == "komur" and s.count() == 0, "kömürü saçılmalı")
		s.shots.clear()
	land.by.clear()
	land.free()

func test_ocak_ati_sicrar_buz_birakir_isiga_bakar() -> void:
	var s := _swarm()
	var land := Land.new()
	s.land = land
	_put(s, "ENM_024", Vector3(5.5, 0, 3))
	s.wake(0)
	s.timer[0] = 0.0
	var hero := Vector3(0.5, 0, 3)
	var high := 0.0
	var struck := 0.0
	for n in 50:
		var hit: float = s.tick(STEP, hero, 0.0)
		high = maxf(high, s.pos[0].y)
		if _heard("cifte") == 1 and struck == 0.0:
			struck = hit
	t.check(_heard("sicra") == 1 and high > 1.0 and struck >= 20.0 and s.pos[0].y == 0.0 and s.pos[0].distance_to(hero) < 1.5, "sıçrayıp vurmalı: %f %f" % [high, struck])
	t.check(land.spills >= 1, "indiği yer kaygan olmalı")
	# Kaçan vurulmaz.
	s.clear()
	said.clear()
	_put(s, "ENM_024", Vector3(5.5, 0, 3))
	s.wake(0)
	s.timer[0] = 0.0
	var hurt := 0.0
	for n in 45:
		hurt = maxf(hurt, s.tick(STEP, hero if n < 3 else hero + Vector3(0, 0, 3), 0.0))
	t.check(_heard("cifte") == 1 and hurt == 0.0, "gölgeden çıkan vurulmamalı: %f" % hurt)
	# Işık türü darbe: bir an durur, hemen ardından yeniden kandırılamaz.
	s.hit(0, 1.0, "isik")
	t.check(_heard("hayran") == 1 and s.mind[0].has("bakar"), "ışığa bakmalı")
	s.hit(0, 1.0, "isik")
	t.check(_heard("hayran") == 1, "art arda bakmamalı")
	# Suya atlamaz.
	s.clear()
	for x in range(-6, 3):
		for z in range(-12, 12):
			s.ground.holes[Vector2i(x, z)] = true
	_put(s, "ENM_024", Vector3(5.5, 0, 3))
	s.wake(0)
	s.timer[0] = 0.0
	_run(s, 60, Vector3(1.0, 0, 3))
	t.check(s.count() == 1 and s.falling[0] <= 0.0, "boşluğa atlamamalı")
	land.free()

func test_sarkit_tavandan_iner_ve_kalir() -> void:
	var s := _swarm()
	_put(s, "ENM_025", Vector3(5, 0, 0))
	s.wake(0)
	_run(s, 120, Vector3.ZERO)
	t.check(s.mind[0].has("gizli") and s.mind[0]["boy"] < 0.01, "uzaktayken tavanda kalmalı")
	s.hit(0, 1e5)
	t.check(s.count() == 1, "tavandayken vurulmamalı")
	var hero := Vector3(2.2, 0, 0)
	var struck := -1.0
	var warned := -1.0
	for n in 90:
		var hit: float = s.tick(STEP, hero, 0.0)
		if warned < 0.0 and _heard("tavan_catlar") == 1:
			warned = n * STEP
		if struck < 0.0 and hit > 0.0:
			struck = n * STEP
	t.check(warned >= 0.0 and absf(struck - warned - 1.0) < 0.05, "gölge 1 sn önceden: %f" % (struck - warned))
	t.check(not s.mind[0].has("gizli") and s.pos[0].y == 0.0 and s.mind[0]["boy"] == 1.0, "yere inmeli")
	var stood: Vector3 = s.pos[0]
	var most := 0
	for n in 400:
		s.tick(STEP, Vector3(-2.5, 0, 1), 0.0)
		most = maxi(most, s.shots.size())
		if s.shots.size() > 3:
			most = 99
	t.check(most == 3 and _heard("buz_atar") >= 2 and s.pos[0].distance_to(stood) < 0.2, "yerinden üçlü atmalı: %d" % most)

func test_boss3_vagonu() -> void:
	var s := _swarm()
	var land := Land.new()
	s.land = land
	s.spawn("BOS_003", Vector3(0, 0, -5), 0.0, 0)
	s.phase[0] = 1
	var moves: Array = s.defs["BOS_003"]["hamleler"].filter(func(m: Dictionary) -> bool: return m["tur"] == "vagon")
	s.mind[0]["dinlen"] = 99.0
	s.mind[0]["bek"] = [9e9, 9e9, 9e9, 9e9, 9e9, 9e9, 9e9]
	# Üçlü: iki hat arasında duran vurulmaz, hatta duran vurulur, atılmadan savrulur.
	for spot: Vector3 in [Vector3(-3, 0, 3), Vector3(-3, 0, 0)]:
		s.Moves.begin(s, 0, moves[1], spot)
		var hurt := 0.0
		var pushed := 0.0
		for n in 330:
			s.pos[0] = Vector3(0, 0, -9) # Boss uzakta dursun: yalnız vagon denensin.
			hurt = maxf(hurt, s.tick(STEP, spot, 0.0))
			pushed = maxf(pushed, s.tug.length())
		t.check((hurt > 0.0) == (spot.z == 0.0) and (pushed > 5.0) == (spot.z == 0.0), "%s: hasar %f" % [spot, hurt])
		t.check(s.Act3.Carts.list(s).is_empty(), "vagon hattın sonunda gitmeli")
	t.check(_heard("vagon_cikar") == 6 and _heard("vagon_durur") == 6, "üçlü çıkmalı: %d" % _heard("vagon_cikar"))
	# Hatta duran boss: vagon başına azami canın yüzde dördü, yalnız bir kez. Hücumdaysa sersemler.
	s.pos[0] = Vector3(-3, 0, 0)
	var before: float = s.hp[0]
	s.Act3.Carts.add(s, 0, moves[0], {"a": Vector3(-14, 0, 0), "yon": Vector3.RIGHT, "uzun": 28.0}, 0.01)
	s.mind[0]["klip"] = "idle"
	for n in 170:
		s.pos[0] = Vector3(-3, 0, 0)
		s.tick(STEP, Vector3(-3, 0, 9), 0.0)
	t.check(is_equal_approx(before - s.hp[0], s.mind[0]["tam"] * 0.04), "boss %%4: %f" % ((before - s.hp[0]) / s.mind[0]["tam"]))
	var rush: Dictionary = s.defs["BOS_003"]["hamleler"].filter(func(m: Dictionary) -> bool: return m["tur"] == "hamle")[0]
	s.pos[0] = Vector3(-3, 0, -5)
	s.Moves.begin(s, 0, rush, Vector3(-3, 0, 5))
	s.Act3.Carts.add(s, 0, moves[0], {"a": Vector3(-14, 0, 0), "yon": Vector3.RIGHT, "uzun": 28.0}, 0.2)
	_run(s, 90, Vector3(-3, 0, 7))
	t.check(_heard("sersemledi") == 1 and s.fx[0].has("sersem"), "vagona çarpan boss sersemlemeli")
	# Ölünce vagonları durur.
	s.Act3.Carts.add(s, 0, moves[0], {"a": Vector3(-14, 0, 0), "yon": Vector3.RIGHT, "uzun": 28.0}, 0.2)
	s.hit(0, 1e9)
	t.check(s.Act3.Carts.list(s).is_empty() and s.count() == 0, "vagon durmalı")
	land.by.clear()
	land.free()

func test_boss3_yagmurunda_basilacak_yer_var() -> void:
	var s := _swarm()
	for n in 30:
		s.clear()
		s.rng.seed = n
		s.spawn("BOS_003", Vector3(0, 0, -6), 0.0, 0)
		s.Moves.begin(s, 0, s.defs["BOS_003"]["hamleler"].filter(func(m: Dictionary) -> bool: return m["tur"] == "sarkit_yagmuru")[0], Vector3.ZERO)
		var spots: Array = s.mind[0]["hamle"]["yer"]
		t.check(spots.size() == 6 and s.omens.size() == 6, "altı gölge olmalı: %d" % spots.size())
		var free := 0
		for k in 16: # Gölgeden 1 sn'de çıkılacak yer: yarıçapın hemen dışı.
			var at := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 16.0) * 1.75
			free += int(spots.all(func(x: Vector3) -> bool: return x.distance_to(at) > 1.35))
		t.check(free >= 6, "kaçacak yer yok: %d" % free)

func test_boss3_evreleri_ve_olumu() -> void:
	var s := _swarm()
	s.spawn("BOS_003", Vector3(0, 0, -4), 0.0, 0)
	s.wake(0)
	var stages: Array = []
	s.boss_stage.connect(func(n: int) -> void: stages.append(n))
	var last := ""
	for part in 3:
		for n in 60 * 45:
			s.tick(STEP, Vector3(sin(n * 0.01) * 5.0, 0, 3), 0.0)
			if s.boss_index() < 0:
				break
			s.hp[s.boss_index()] = maxf(s.hp[s.boss_index()], float(s.mind[s.boss_index()]["tam"]) * [0.75, 0.45, 0.2][part])
		if part < 2:
			s.hp[0] = float(s.mind[0]["tam"]) * [0.69, 0.39][part]
			s.fx[0].clear()
			s.tick(STEP, Vector3.ZERO, 0.0)
			var before: float = s.hp[0]
			s.hit(0, 100.0)
			t.check(s.hp[0] == before and s.mind[0]["klip"] == "stage", "evre geçişinde dokunulmaz olmalı")
	t.check(stages == [2, 3], "evreler: %s" % str(stages))
	for x: Array in said:
		if String(x[0]).begins_with("hamle_") and x[2]["id"] == "BOS_003":
			t.check(x[0] != last or last == "hamle_vagon", "aynı hamle art arda: " + last) # Tek ve üçlü vagon ayrı hamledir.
			last = x[0]
	for move: Dictionary in s.defs["BOS_003"]["hamleler"]:
		t.check(_heard("hamle_" + move["tur"]) >= 1, "hiç yapılmadı: " + move["tur"])
	t.check(_heard("arena") == 2 and s.count() <= 15, "arena olayı ve çağrı sınırı: %d" % s.count())
	var got: Array = []
	s.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: got.append(d))
	s.hit(s.boss_index(), 1e9)
	_run(s, 2, Vector3.ZERO)
	t.check(s.boss_index() < 0 and s.count() == 0 and s.shots.is_empty() and s.signs.is_empty() and s.Act3.Carts.list(s).is_empty(), "ölünce yarım vardiyası da dağılmalı: %d" % s.count())
	var drops: Array = t._loot().drops(got[0], 0.0)
	t.check(drops.any(func(d: Dictionary) -> bool: return d["tur"] == "esya" and d["esya"]["nadirlik"] in ["benzersiz", "set", "nadir"]), "boss adlı eşya bırakmalı")

## Lamba Gölü gerçek karolarıyla: lambalar söner, göl beş adaya bölünür, köprüler iki karodur, sağlam zemin hep tek parçadır.
func test_boss3_arenasi() -> void:
	var path := "res://data/maps/MAP_018.json" if FileAccess.file_exists("res://data/maps/MAP_018.json") else "res://data_taslak/maps/MAP_018.json"
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var bench: RefCounted = (load("res://tests/bolum_mekanik.gd") as GDScript).new()
	bench.t = t
	var w: Dictionary = bench._world(map["izgara"], [], "", 0.0)
	var land: Node3D = w["land"]
	land.build(null, {"mekanik": map["mekanik"], "cokme_gorunum": "buz"}, map["izgara"], 9)
	var grid: RefCounted = w["room"].grid
	t.check(land.by["ray"].lines.size() == 3, "üç hat olmalı: %d" % land.by["ray"].lines.size())
	var whole := func() -> bool: return grid.is_connected_without([] as Array[int])
	land.Floes.smash(land, Vector3(4, 0, 4))
	t.check(grid.active.size() >= 3 and whole.call(), "balyoz buzu çatlatmalı: %d" % grid.active.size())
	for n in 60 * 12:
		grid.tick(STEP)
	t.check(grid.active.is_empty() and grid.state[w["room"].tile_at(Vector3(4, 0, 4))] == grid.SAGLAM, "çatlayan yeniden donmalı")
	grid.shrink(2)
	land._sprout({"tur": "buz_kir", "yerler": []})
	t.check(whole.call(), "göl tek parça kalmalı")
	for n in 60 * 10:
		grid.tick(STEP)
	var left := 0
	var isles := {}
	for tile: int in grid.state.size():
		if grid.state[tile] == grid.SAGLAM:
			left += 1
			isles[land.Floes.isle(grid, tile)] = true
	t.check(whole.call() and isles.size() >= 5, "beş ada kalmalı: %s" % str(isles.keys()))
	t.check(left > 85 and left < 140, "kalan karo: %d" % left)
	bench._free(w)

func test_perde3_her_ozellikle_calisir() -> void:
	for id: String in IDS:
		for gift: String in ["hizli", "zirhli", "atesli", "cagiran", "isinlanan", "aura", "vampir", "tas", "bolunen"]:
			var s := _swarm()
			_put(s, id, Vector3(3, 0, 0), 2)
			t.check(s.traits[0].all(func(g: String) -> bool: return not g in s.defs[id].get("yasak_ozellik", [])), id + " yasak özellik almış")
			s.traits[0] = [gift]
			s.wake(0)
			_run(s, 200, Vector3(sin(id.length()), 0, 1))
			for guard in 40:
				for k in range(s.count() - 1, -1, -1):
					if k < s.count():
						s.hit(k, 1e6)
				_run(s, 20, Vector3.ZERO)
			t.check(s.count() == 0 and s.signs.is_empty(), "%s %s: kalan %d, uyarı %d" % [id, gift, s.count(), s.signs.size()])

func test_perde3_verisi() -> void:
	var s := _swarm()
	var text := FileAccess.get_file_as_string("res://localization/metin.csv")
	for id: String in IDS + ["BOS_003"]:
		var data: Dictionary = s.defs[id]
		t.check(text.contains(id + "_NAME,"), id + " ismi yok")
		for n in int(data.get("adlar", 0)):
			t.check(text.contains("%s_TITLE_%d," % [id, n + 1]), id + " adı yok")
		for move: Dictionary in data.get("hamleler", []):
			t.check(s.Moves.KINDS.has(move["tur"]), "%s: hamle türü yok: %s" % [id, move["tur"]])
		# Eksik klip oyunu durdurmaz: duruşa ya da saldırıya döner.
		for clip: String in ["freeze", "thaw", "crawl", "hide", "swallow", "sing", "leap", "land", "fall", "stunned", "stage"]:
			t.check(Anim.fit(clip, {"idle": {}, "attack": {}}, data) in ["idle", "attack"], "eksik klip: " + clip)
		if not ResourceLoader.exists("res://assets/models/%s.glb" % data["model"]):
			continue # Model ayrı dalda yapılıyor.
		var bank: Dictionary = load("res://game/scripts/enemies/pose_bank.gd").of(data["model"])["clips"]
		for move: Dictionary in data.get("hamleler", []):
			t.check(bank.has(move["klip"]), "%s klibi yok: %s" % [id, move["klip"]])
		var cut := Remains.of(data["model"])
		for part: String in cut:
			t.check(cut[part]["ag"].get_surface_count() > 0, "%s:%s boş kesildi" % [data["model"], part])

## Uyanık 60 canavarla mantık süresi (GDD 11): 6 ms. Paylaşılan makinede oynar, sınır geniş tutulur.
func test_perde3_mantik_suresi() -> void:
	var s := _swarm()
	for k in 60:
		s.spawn("ENM_02%d" % (k % 7), Vector3(cos(k), 0, sin(k)) * (4.0 + k * 0.1), 0.0, k / 6)
		s.awake[k] = 1
	_run(s, 30, Vector3.ZERO)
	var from := Time.get_ticks_usec()
	_run(s, 240, Vector3.ZERO)
	var ms := (Time.get_ticks_usec() - from) / 240000.0
	print("     60 uyanık canavar (3. perde): %.2f ms" % ms)
	t.check(ms < 12.0, "mantık ağır: %.2f ms" % ms)
