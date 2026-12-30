extends RefCounted
## T-F11 sınamaları: durum etkileri, yetenek motoru, öbek aklı, özellikler, yeni canavarlar ve tuzaklar. run.gd kendisi yükler.

const Status := preload("res://game/scripts/skills/status.gd")
const Mind := preload("res://game/scripts/enemies/mind.gd")
const Traits := preload("res://game/scripts/enemies/traits.gd")
const Act1 := preload("res://game/scripts/enemies/act1.gd")
const Harm := preload("res://game/scripts/enemies/harm.gd")
const Text := preload("res://game/scripts/skills/skill_text.gd")
const STEP := 1.0 / 60.0

var t: SceneTree
var db: Node

## Boş alan; `walls` ve `holes` 1 m'lik karelerdir. room gibi de davranır.
class Yard:
	var walls := {}
	var holes := {}
	func key(p: Vector3) -> Vector2i: return Vector2i(floori(p.x), floori(p.z))
	func is_walkable(p: Vector3) -> bool: return not holes.has(key(p)) and not walls.has(key(p))
	func is_blocked(p: Vector3) -> bool: return walls.has(key(p))
	func is_solid(p: Vector3) -> bool: return is_walkable(p)
	func nearest_safe(p: Vector3) -> Vector3: return p
	func spawn_point(_r: RandomNumberGenerator, _f: Vector3, _d: float) -> Vector3: return Vector3(12, 0, 0)
	func crack(_a: Vector3, _r: float) -> void: pass

## Çevre: tek mezar, tek fener.
class Site:
	var grave := Vector3.INF
	var lamp := {}
	var fallen := 0
	var beacons: Array = []
	var smothered := 0
	func tile_at(p: Vector3) -> int: return floori(p.x / 2.0) * 1000 + floori(p.z / 2.0)
	func grave_near(_p: Vector3, _r: float) -> Vector3: return grave
	func lamp_near(_p: Vector3, _r: float) -> Dictionary: return lamp
	func topple(prop: Dictionary, _w: Vector3) -> void:
		prop["kirik"] = true
		fallen += 1
	func light_near(_p: Vector3, _r: float) -> Dictionary: return lamp if not lamp.has("kirik") else {}
	func lights_within(_p: Vector3, _r: float) -> Array[Dictionary]:
		var out: Array[Dictionary] = [{}, {}]
		return out
	func smother(_l: Dictionary) -> void: smothered += 1

func run(tree: SceneTree) -> void:
	t = tree
	db = t._db()
	for m in get_method_list():
		if str(m.name).begins_with("test_"):
			var before: int = t.fails
			call(m.name)
			print(("OK   " if t.fails == before else "HATA ") + "yetenek: " + str(m.name))
	db.free()

func check(ok: bool, msg: String) -> void:
	t.check(ok, msg)

func _swarm() -> RefCounted:
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	s.defs.merge(db.all("BOS_"))
	s.ground = Yard.new()
	s.rng.seed = 7
	return s

func _book(s: RefCounted) -> RefCounted:
	var b: RefCounted = t._book()
	b.swarm = s
	b.room = s.ground
	b.hero.level = 36
	b.hero.skill_points = 99
	b.vitals.max_mana = 999.0
	b.vitals.mana = 999.0
	return b

func _walker(b: RefCounted) -> Node3D:
	var p: Node3D = load("res://game/scripts/player/player.gd").new()
	p.setup(db.get_data("CHR_001"), 200.0)
	b.player = p
	b.vitals = p.health
	b.vitals.setup_mana(999.0, 0.0)
	return p

func _learn(b: RefCounted, id: String, rank := 1) -> void:
	b.raise(id, rank)
	b.slots[0] = id

# --- Durum etkileri

func test_etki_yigilir_biter_bagisiklik_birakir() -> void:
	var bag := {}
	for k in 5:
		Status.apply(bag, "yanik", 4.0, 2.0)
	check(bag["yanik"]["yigin"] == 3, "yanma en çok 3 yığın: %s" % str(bag))
	var total := 0.0
	for k in 130:
		total += float(Status.tick(bag, STEP).get("ates", 0.0))
	check(absf(total - 24.0) < 1.0 and bag.is_empty(), "2 sn x 4 x 3 yığın: %f" % total)
	check(Status.apply(bag, "sersem", 1.0, 1.0) and Status.stopped(bag), "sersemletmeli")
	for k in 62:
		Status.tick(bag, STEP)
	check(not Status.stopped(bag) and not Status.apply(bag, "sersem", 1.0, 1.0), "ardından bağışık olmalı")
	for k in 100:
		Status.tick(bag, STEP)
	check(Status.apply(bag, "sersem", 1.0, 1.0), "bağışıklık bitmeli")

func test_soguk_birikip_dondurur() -> void:
	var bag := {}
	Status.apply(bag, "yavas", 0.5, 3.0)
	check(is_equal_approx(Status.pace(bag), 0.5), "yarı hız")
	Status.apply(bag, "yavas", 0.5, 3.0)
	Status.apply(bag, "yavas", 0.5, 3.0)
	check(bag.has("donma") and not bag.has("yavas") and Status.pace(bag) == 0.0, "donmalı: %s" % str(bag))
	var boss := {}
	check(not Status.apply(boss, "donma", 1.0, 2.0, "boss") and not Status.apply(boss, "korku", 1.0, 2.0, "boss"), "boss donmaz, korkmaz")

func test_isaret_ve_direnc_hasari_degistirir() -> void:
	var s := _swarm()
	s.spawn("ENM_004", Vector3.ZERO, 0.0)
	s.hp[0] = 1000.0
	s.hit(0, 100.0, "isik")
	check(is_equal_approx(s.hp[0], 875.0), "ışığa %%25 zayıf: %f" % s.hp[0])
	s.hit(0, 100.0, "zehir")
	check(is_equal_approx(s.hp[0], 835.0), "zehre %%60 dirençli: %f" % s.hp[0])
	Harm.afflict(s, 0, "isaret", 0.5, 5.0)
	s.hit(0, 100.0)
	check(is_equal_approx(s.hp[0], 685.0), "damgalı yarı fazla alır: %f" % s.hp[0])

func test_kahraman_etkisi_ve_direnci() -> void:
	var b := _book(_swarm())
	var p := _walker(b)
	p.afflict("yavas", 0.5, 2.0)
	var x := p.position.x
	for k in 30:
		p.step(STEP, Vector2.RIGHT, false)
	check(absf(p.position.x - x - p.speed * 0.25) < 0.05, "yavaşlayan yarı yol gider: %f" % p.position.x)
	p.fx.clear()
	p.afflict("bagli", 1.0, 2.0)
	x = p.position.x
	p.step(STEP, Vector2.RIGHT, false)
	check(p.position.x == x, "tutulan yürüyemez")
	p.step(STEP, Vector2.RIGHT, true)
	check(p.position.x > x and not p.fx.has("bagli"), "atılan kurtulur")
	p.health.setup(100.0)
	p.health.armor = 4.0
	p.health.resist = {"ates": 0.5}
	p.health.damage(20.0, 0.0, false, "ates")
	check(is_equal_approx(p.health.hp, 92.0), "ateş direnci yarıya, zırh yarım: %f" % p.health.hp)
	p.free()

# --- Yetenek motoru

func test_butun_yetenekler_calisir() -> void:
	var trees := {}
	for id: String in t._book().skills:
		var s := _swarm()
		var b := _book(s)
		var p := _walker(b)
		s.world = Site.new()
		var d: Dictionary = b.skills[id]
		trees[d["agac"]] = trees.get(d["agac"], 0) + 1
		check(int(d["gerekli_seviye"]) in [1, 6, 12, 18, 24, 30] and int(d["satir"]) < 5, id + ": satır ya da kapı")
		for key: String in ["UI_ACT", "tr", "en"]:
			TranslationServer.set_locale("en" if key != "tr" else "tr")
			check(TranslationServer.translate(id + "_NAME") != id + "_NAME" and TranslationServer.translate(id + "_DESC") != id + "_DESC", id + ": metin yok")
		_learn(b, id, 3)
		check(not Text.lines(b, id, 3).is_empty() and not (Text.next_lines(b, id).is_empty() and int(d["en_cok"]) > 3), id + ": sayılar yazılmalı")
		for line in Text.lines(b, id, 3) + Text.synergies(b, id):
			check(not "UI_" in line, "%s: çevirisiz satır %s" % [id, line])
		for k in 6:
			s.spawn("ENM_001", Vector3(1.5 + k * 0.7, 0, 0.3 * (k % 3)), 0.0)
			s.hp[k] = 5000.0
		if d["tur"] == "aktif":
			check(b.use(0, Vector3.ZERO, Vector3.RIGHT), id + " kullanılamadı")
			check(b.wait_of(id) > 0.0 and b.vitals.mana < 999.0, id + ": bekleme ve mana")
		for k in 300:
			b.tick(STEP, p.position)
			for i: int in s.count():
				Harm.tick(s, i, STEP)
		var harmed := false
		for i: int in s.count():
			harmed = harmed or s.hp[i] < 4999.0
		if d["tur"] == "aktif" and not id in ["SKL_040", "SKL_043", "SKL_053", "SKL_002"] or id == "SKL_035":
			check(harmed, id + " hasar vermedi")
		for k in 1500:
			b.tick(STEP, p.position)
		check(b.engine.live.is_empty() and not p.carried and absf(p.haste) < 0.001 and not p.guard.is_valid(), "%s arkasında kalan: %s" % [id, str(b.engine.live)])
		p.free()
	check(trees == {"fener": 10, "teslimat": 10, "yol": 10}, "ağaç başına 10: %s" % str(trees))

func test_sinerji_ve_seviye() -> void:
	var b := _book(_swarm())
	_learn(b, "SKL_030", 1)
	var plain: float = b.damage_of("SKL_030")
	b.raise("SKL_019", 4)
	check(is_equal_approx(b.damage_of("SKL_030"), plain * (1.0 + 4.0 * float(b.skills["SKL_030"]["sinerji"]["SKL_019"]))), "4 puanın sinerjisi")
	b.raise("SKL_030", 1)
	check(b.damage_of("SKL_030") > plain * 1.1, "seviye güçlendirmeli")
	check(is_equal_approx(b.engine.num({"x": 10, "x_seviye": -1, "x_tavan": 7}, "x", 9), 7.0), "tavan")

func test_on_kosul_listesi() -> void:
	var b := _book(_swarm())
	check(b.blocked("SKL_036") == "kosul" and b.missing("SKL_036") == "SKL_031", "iki ön koşul")
	b.raise("SKL_031", 1)
	check(b.missing("SKL_036") == "SKL_033", "ikincisi eksik")
	b.raise("SKL_033", 1)
	check(b.blocked("SKL_036") == "", "ikisi de tamam")

func test_kapida_odeme_oder() -> void:
	var s := _swarm()
	var b := _book(s)
	_learn(b, "SKL_040", 2)
	var paid := [0]
	b.acted.connect(func(what: String, _a: Vector3, d: Dictionary) -> void: paid[0] += int(d.get("altin", 0)) if what == "tahsil" else 0)
	b.tick(STEP, Vector3.ZERO)
	s.spawn("ENM_001", Vector3(3, 0, 0), 0.0)
	b.use(0, Vector3.ZERO, Vector3.RIGHT)
	b.vitals.mana = 100.0
	check(s.fx[0].has("isaret"), "damga vurulmalı")
	s.hit(0, 999.0)
	check(paid[0] == 8 and b.vitals.mana > 103.0, "altın %d, mana %f" % [paid[0], b.vitals.mana])

func test_iade_darbeyi_geri_yollar() -> void:
	var s := _swarm()
	var b := _book(s)
	var p := _walker(b)
	_learn(b, "SKL_043", 1)
	b.use(0, Vector3.ZERO, Vector3.RIGHT)
	s.spawn("ENM_001", Vector3(4, 0, 0), 0.0)
	s.hp[0] = 500.0
	s.blow = {"tur": "fiziksel", "etki": {"kanama": [2.0, 3.0]}, "kim": {}}
	for k in 2:
		p.health.invulnerable = 0.0
		Harm.strike_hero(p, s, 20.0, 0.5)
	check(p.health.hp == p.health.max_hp and p.fx.is_empty(), "karşılanan darbe can götürmez")
	for k in 60:
		b.tick(STEP, p.position)
	check(s.hp[0] <= 500.0 - 2.0 * (b.damage_of("SKL_043") + 20.0) + 1.0, "iade hasarı: %f" % s.hp[0])
	p.health.invulnerable = 0.0
	Harm.strike_hero(p, s, 20.0, 0.5)
	check(p.health.hp < p.health.max_hp and p.fx.has("kanama"), "hak bitince darbe işler")
	p.free()

func test_isin_sutunda_durur() -> void:
	var s := _swarm()
	s.ground.walls[Vector2i(3, 0)] = true
	var b := _book(s)
	_learn(b, "SKL_030", 1)
	for x: float in [2.0, 5.0]:
		s.spawn("ENM_003", Vector3(x, 0, 0.4), 0.0)
		s.hp[-1] = 500.0
	b.aim = Vector3(6, 0, 0.4)
	b.use(0, Vector3(0, 0, 0.4), Vector3.RIGHT)
	for k in 90:
		b.tick(STEP, Vector3(0, 0, 0.4))
	check(s.hp[0] < 480.0 and s.hp[1] == 500.0, "önü yanar, arkası yanmaz: %f %f" % [s.hp[0], s.hp[1]])

## Kurye'nin kullanmadığı türler de veriden çalışır: yelpaze ve güdümlü mermi (sonraki kahramanlar için).
func test_yelpaze_ve_gudum() -> void:
	var s := _swarm()
	var b := _book(s)
	b.skills["X"] = {"id": "X", "agac": "deneme", "tur": "aktif", "davranis": "mermi", "mana": 1, "bekleme": 1, "hasar": 10, "adet": 5, "yay": 0.3, "hiz": 12, "menzil": 8, "hasar_turu": "buz"}
	_learn(b, "X")
	b.use(0, Vector3.ZERO, Vector3.RIGHT)
	check(b.engine.live.size() == 5 and b.engine.live[0]["vel"].angle_to(b.engine.live[4]["vel"]) > 1.1, "5 mermi yelpaze")
	b.clear()
	b.skills["X"].merge({"adet": 1, "gudum": 6}, true)
	b.cooldowns.clear()
	s.spawn("ENM_003", Vector3(5, 0, 3), 0.0)
	b.aim = Vector3(6, 0, 0)
	b.use(0, Vector3.ZERO, Vector3.RIGHT)
	for k in 60:
		b.tick(STEP, Vector3.ZERO)
	check(s.hp[0] < 40.0, "güdümlü mermi hedefe dönmeli")

func test_yuva_ve_sifirlama() -> void:
	var b := _book(_swarm())
	for id: String in ["SKL_019", "SKL_001", "SKL_002", "SKL_030", "SKL_024"]:
		check(b.learn(id), id + " öğrenilemedi: " + b.blocked(id))
	check(b.slots == ["SKL_019", "SKL_001", "SKL_002", "SKL_030"], "4 yuva: %s" % str(b.slots))
	b.reset()
	check(b.hero.skill_points == 99 and b.slots == ["", "", "", ""] and is_zero_approx(b.stats.total("hiz")) and b.auras.is_empty(), "sıfırlama")

# --- Öbek aklı

func _run(s: RefCounted, frames: int, hero: Vector3) -> float:
	var hit := 0.0
	for k in frames:
		hit = maxf(hit, s.tick(STEP, hero, 0.0))
	return hit

func test_tumsek_sirayla_saldirir_ve_kusatir() -> void:
	var s := _swarm()
	for k in 8:
		s.spawn("ENM_001", Vector3(6 + k * 0.5, 0, k * 0.4), 0.0, 0)
	_run(s, 420, Vector3.ZERO)
	var near := 0
	var sides := {}
	for i: int in s.count():
		near += int(s.pos[i].length() < 1.7)
		sides[Vector2i(int(s.pos[i].x > 0.0), int(s.pos[i].z > 0.0))] = true
	check(near <= 5 and near >= 1, "aynı anda dibine giren: %d" % near)
	check(sides.size() >= 3, "dört yandan kuşatmalı: %s" % str(sides))

func test_tek_kalan_kacip_haber_verir() -> void:
	var s := _swarm()
	for k in 3:
		s.spawn("ENM_001", Vector3(3 + k * 0.6, 0, 0), 0.0, 0)
	for k in 3:
		s.spawn("ENM_001", Vector3(19 + k * 0.6, 0, 0), 0.0, 1)
	var said := []
	s.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: said.append(what))
	_run(s, 30, Vector3.ZERO)
	for k in 2:
		s.hit(s.pack.find(0), 99.0)
	_run(s, 420, Vector3.ZERO)
	check("kac" in said and "cagir" in said, "kaçmalı ve çağırmalı: %s" % str(said))
	check(not s.pack.has(0) and s.awake[0] == 1, "öbeğe katılmalı: %s" % str(s.pack))

func test_uyanma_zinciri_bir_halka() -> void:
	var s := _swarm()
	s.spawn("ENM_001", Vector3(-8, 0, 0), 0.0, 0)
	s.spawn("ENM_001", Vector3(-13, 0, 0), 0.0, 1)
	s.spawn("ENM_001", Vector3(-19, 0, 0), 0.0, 2)
	_run(s, 5, Vector3.ZERO)
	check(s.awake[0] == 1 and s.awake[1] == 0, "komşu hemen uyanmaz")
	_run(s, 100, Vector3(-1, 0, 0))
	check(s.awake[1] == 1 and s.awake[2] == 0, "komşu uyanır, zincir uzamaz: %s" % str(s.awake))

func test_boslugun_ve_bilinen_tuzagin_cevresinden_dolasir() -> void:
	var s := _swarm()
	for z in range(-1, 2):
		s.ground.holes[Vector2i(3, z)] = true
	s.world = Site.new()
	s.spawn("ENM_001", Vector3(6, 0, 0.5), 0.0, 0)
	_run(s, 260, Vector3(0, 0, 0.5))
	check(s.count() == 1 and s.pos[0].distance_to(Vector3(0, 0, 0.5)) < 2.0, "boşluğa düşmeden ulaşmalı")
	var p := Mind.pack_of(s, 0)
	s.pos[0] = Vector3(5, 0, 8.5)
	Mind.learn_trap(s, s.world.tile_at(Vector3(2.5, 0, 8.5)), Vector3(2.5, 0, 8.5))
	check(p["tuzak"].size() == 1, "gördüğü tuzağı öğrenir")
	for k in 160:
		s.tick(STEP, Vector3(0, 0, 8.5), 0.0)
		check(s.world.tile_at(s.pos[0]) != s.world.tile_at(Vector3(2.5, 0, 8.5)), "bildiği tuzağa bastı")
		if s.world.tile_at(s.pos[0]) == s.world.tile_at(Vector3(2.5, 0, 8.5)):
			break

func test_gozcu_gorus_hatti_ve_yaylim() -> void:
	var s := _swarm()
	for z in range(-1, 2):
		s.ground.walls[Vector2i(3, z)] = true
	s.spawn("ENM_002", Vector3(6.5, 0, 0.5), 0.0, 0)
	s.timer[0] = 0.0
	_run(s, 20, Vector3(0, 0, 0.5))
	check(s.shots.is_empty(), "duvarın arkasından ateş etmemeli")
	_run(s, 240, Vector3(0, 0, 0.5))
	check(Brain_sees(s), "yer değiştirip görmeli: %s" % str(s.pos[0]))
	s = _swarm()
	for k in 3:
		s.spawn("ENM_002", Vector3(6, 0, k * 1.5), 0.0, 0)
		s.timer[k] = 0.2 + k * 0.5
	s.wake(0)
	_run(s, 68, Vector3.ZERO)
	check(s.mind.all(func(m: Dictionary) -> bool: return m.has("atis")), "yaylım: hepsi birlikte atmalı")

func Brain_sees(s: RefCounted) -> bool:
	return s.Brain.sees(s, s.pos[0], Vector3(0, 0, 0.5))

func test_toslayan_sutuna_cekilir() -> void:
	var s := _swarm()
	s.ground.walls[Vector2i(3, 0)] = true
	s.spawn("ENM_003", Vector3(1, 0, 0.5), 0.0)
	s.phase[0] = 2
	s.aim[0] = Vector3.RIGHT
	s.timer[0] = 0.6
	var rams := [0]
	s.rammed.connect(func(_a: Vector3, _w: Vector3) -> void: rams[0] += 1)
	_run(s, 20, Vector3(9, 0, 0.5))
	check(rams[0] == 1 and s.fx[0].has("sersem"), "çarpınca sersemlemeli")
	var hp: float = s.hp[0]
	s.hit(0, 10.0)
	check(is_equal_approx(hp - s.hp[0], 10.0 * 0.8 * 1.5), "sersemken yarı fazla: %f" % (hp - s.hp[0]))
	s.spawn("ENM_003", Vector3(1, 0, 5.5), 0.0)
	s.ground.holes[Vector2i(3, 5)] = true
	s.phase[1] = 2
	s.aim[1] = Vector3.RIGHT
	s.timer[1] = 0.6
	_run(s, 60, Vector3(9, 0, 0.5))
	check(s.count() == 1, "boşluğa çekilen düşmeli")

func test_isigi_sevmeyen_feneri_devirir() -> void:
	var fallen := 0
	for seed_ in 12:
		var s := _swarm()
		s.rng.seed = seed_
		s.world = Site.new()
		s.world.lamp = {"at": Vector3(8, 0, 3)}
		for k in 3:
			s.spawn("ENM_001", Vector3(7 + k * 0.6, 0, 0), 0.0, 0)
		_run(s, 180, Vector3.ZERO)
		fallen += s.world.fallen
	check(fallen >= 2 and fallen <= 10, "arada bir devirmeli: 12'de %d" % fallen)

# --- Özellikler

func test_ozellikler() -> void:
	var s := _swarm()
	for k in 40:
		var gifts := Traits.pick(s, "ENM_001", 2)
		check(gifts.size() == 2 and not (gifts.has("tas") and gifts.has("zirhli")), "iki uyumlu özellik: %s" % str(gifts))
	check(Traits.pick(s, "ENM_001", 1).size() == 1 and Traits.pick(s, "ENM_001", 0).is_empty(), "şampiyon tek, sıradan hiç")
	s.spawn("ENM_001", Vector3(3, 0, 0), 0.0, 0, 2)
	s.awake[0] = 1
	s.traits[0] = ["bolunen", "tas"]
	var hp: float = s.hp[0]
	s.hit(0, 10.0)
	check(is_equal_approx(hp - s.hp[0], 4.0), "taş deri: %f" % (hp - s.hp[0]))
	s.hit(0, 9999.0)
	check(s.count() == 2 and s.mind[0]["boy"] < 1.0 and s.traits[0].is_empty(), "ikiye bölünmeli")
	s.hit(0, 9999.0)
	s.hit(0, 9999.0)
	check(s.count() == 0, "yavrular bölünmez")
	s.spawn("ENM_001", Vector3(9, 0, 0), 0.0, 0, 2)
	s.awake[0] = 1
	s.traits[0] = ["cagiran", "isinlanan"]
	var said := []
	s.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: said.append(what))
	_run(s, 200, Vector3.ZERO)
	check("cagri" in said and "isinlan" in said and s.count() >= 3, "çağırma ve ışınlanma: %s" % str(said))
	check(Traits.full_name(s, 1).contains(s.title[0]), "maiyet adı: " + Traits.full_name(s, 1))

func test_vampir_ve_cosku() -> void:
	var s := _swarm()
	var b := _book(s)
	var p := _walker(b)
	s.spawn("ENM_001", Vector3(0.5, 0, 0), 0.0, 0, 1)
	s.spawn("ENM_001", Vector3(2.5, 0, 0), 0.0, 0)
	s.awake[0] = 1
	s.awake[1] = 1
	s.traits[0] = ["vampir", "aura"]
	s.hp[0] = 5.0
	for k in 40:
		p.health.invulnerable = 0.0
		Harm.strike_hero(p, s, s.tick(STEP, p.position, 0.0), 0.5)
	check(s.hp[0] > 8.0, "kan emmeli: %f" % s.hp[0])
	check(s.mind[1].has("cosku") and s.damage_of(1) > 8.0, "yanındakini coşturmalı")
	p.free()

# --- Yeni canavarlar

func test_geri_donen_gomulur_cikar() -> void:
	var s := _swarm()
	s.world = Site.new()
	s.world.grave = Vector3(9, 0, 0)
	s.spawn("ENM_004", Vector3(11, 0, 0), 0.0, 0)
	Act1.bury(s, 0)
	check(s.pos[0] == Vector3(9, 0, 0) and s.nearest(Vector3.ZERO, 20.0, 1).is_empty(), "mezarda gizli olmalı")
	_run(s, 60, Vector3.ZERO)
	check(s.awake[0] == 0, "uzaktayken beklemeli")
	_run(s, 40, Vector3(5, 0, 0))
	check(s.awake[0] == 1 and not s.mind[0].has("gizli"), "yaklaşınca çıkmalı")
	_run(s, 40, Vector3(5, 0, 0))
	s.hp[0] = s.mind[0]["tam"] * 0.3
	_run(s, 60, Vector3(5, 0, 0))
	check(s.mind[0].has("gizli"), "yaralanınca gömülmeli")
	var hit := _run(s, 130, Vector3(3, 0, 0))
	check(hit > 0.0 and not s.mind[0].has("gizli"), "dibinden çıkıp vurmalı: %f" % hit)

func test_yasci_calar_susturulur() -> void:
	var s := _swarm()
	s.world = Site.new()
	s.spawn("ENM_005", Vector3(7, 0, 0), 0.0, 0)
	s.spawn("ENM_001", Vector3(6, 0, 3), 0.0, 0)
	s.wake(0)
	s.timer[0] = 0.0
	_run(s, 100, Vector3.ZERO)
	check(s.mind[1].has("cosku"), "çan coşturmalı")
	s.mind[1].erase("cosku")
	s.timer[0] = 0.0
	_run(s, 10, Vector3.ZERO)
	check(s.mind[0].has("cal"), "yeniden çalmalı")
	s.hit(0, 12.0)
	_run(s, 100, Vector3.ZERO)
	check(not s.mind[1].has("cosku"), "ağır darbe çanı susturmalı")
	for k in 4:
		s.hp[0] = 500.0
		s.timer[0] = 0.0
		_run(s, 100, Vector3.ZERO)
	check(s.kind.has("ENM_004"), "üçüncü çanda mezardan biri kalkmalı")

func test_guveler_isiga_gider() -> void:
	var s := _swarm()
	s.world = Site.new()
	s.world.lamp = {"yer": Vector3(8, 1, 6), "acik": true}
	s.ground.holes[Vector2i(6, 3)] = true
	s.spawn("ENM_006", Vector3(5, 0, 3), 0.0, 0)
	s.wake(0)
	_run(s, 420, Vector3.ZERO)
	check(s.world.smothered >= 1 and s.count() == 1, "feneri boğmalı, boşluğa düşmemeli: %d" % s.world.smothered)
	s.world.lamp = {"kirik": true}
	var hit := _run(s, 400, Vector3.ZERO)
	check(is_equal_approx(hit, 5.0) and s.blow["etki"].has("zehir"), "ışık yoksa kahramana: %f" % hit)

# --- Tuzaklar

func _traps(rows: Array) -> Dictionary:
	var room: Node3D = load("res://game/scripts/map/tile_room.gd").new()
	room.build(rows, t._karo_cfg(), 0.0, 1)
	var traps: Node3D = load("res://game/scripts/map/traps.gd").new()
	var s := _swarm()
	s.ground = room
	traps.defs = db.all("TRP_")
	traps.room = room
	traps.swarm = s
	traps.player = load("res://game/scripts/player/player.gd").new()
	traps.player.setup(db.get_data("CHR_001"), 100.0)
	return {"room": room, "traps": traps, "swarm": s, "player": traps.player}

func _free(w: Dictionary) -> void:
	for key: String in ["room", "traps", "player"]:
		w[key].free()

func test_ac_mezar_tutar() -> void:
	var w := _traps([".........", ".........", "........."])
	w["traps"].add("TRP_004", 13, false, 0.0)
	var at: Vector3 = w["room"].tile_center(13)
	w["player"].position = at
	w["swarm"].spawn("ENM_001", at + Vector3(0.6, 0, 0), 0.0)
	w["swarm"].hp[0] = 100.0
	for k in 40:
		w["traps"]._process(STEP)
	check(w["player"].health.hp == 100.0, "önce uyarmalı")
	for k in 10:
		w["traps"]._process(STEP)
	check(w["player"].health.hp == 93.0 and w["player"].fx.has("bagli") and w["player"].fx.has("kanama"), "tutmalı: %f" % w["player"].health.hp)
	check(w["swarm"].hp[0] < 100.0 and w["swarm"].fx[0].has("bagli"), "canavarı da tutar")
	_free(w)

func test_mektup_kutusu_yakar() -> void:
	var w := _traps(["#.........", "#.........", "#........."])
	w["traps"].add("TRP_005", 11, false, 3.8)
	var trap: Dictionary = w["traps"].list[0]
	check(trap["yon"].x > 0.9, "ağzı açık yola bakmalı: %s" % str(trap["yon"]))
	var stirred := [0]
	w["traps"].stirred.connect(func(_a: Vector3, id: String, _d: Dictionary) -> void: stirred[0] += int(id == "TRP_005"))
	w["player"].position = w["room"].tile_center(14)
	w["swarm"].spawn("ENM_001", w["room"].tile_center(13), 0.0)
	w["swarm"].hp[0] = 100.0
	for k in 60:
		w["traps"]._process(STEP)
	check(stirred[0] == 1 and w["traps"].letters.is_empty(), "önce uyarmalı")
	for k in 60:
		w["traps"]._process(STEP)
	check(w["swarm"].hp[0] < 100.0 and w["swarm"].fx[0].has("yanik"), "öndeki canavarı yakar")
	w["swarm"].clear()
	for k in 400:
		w["player"].health.invulnerable = 0.0
		w["traps"]._process(STEP)
	check(w["player"].health.hp < 100.0 and w["player"].fx.has("yanik"), "yol açılınca kahramanı yakar")
	_free(w)

## 60 uyanık canavarla bir karenin mantığı bütçede kalmalı (sınırı geniş tutulur: ortak bilgisayar).
func test_mantik_hizi() -> void:
	var s := _swarm()
	for i in 60:
		s.spawn("ENM_00%d" % (1 + i % 6), Vector3(6, 0, 0).rotated(Vector3.UP, i * 0.7) * (0.6 + 0.02 * i), 0.0, i / 6)
		s.hp[i] = 9999.0
	for id in 10:
		s.wake(id)
	_run(s, 30, Vector3.ZERO)
	var from := Time.get_ticks_usec()
	_run(s, 120, Vector3.ZERO)
	var ms := (Time.get_ticks_usec() - from) / 120000.0
	print("     60 uyanık canavar: %.2f ms" % ms)
	check(ms < 12.0, "mantık %.2f ms" % ms)

## Hedefin tam üstünde duran da bekleme süresine uyar (yoksa her karede atılıyordu).
func test_dip_dibe_atis_beklemeye_uyar() -> void:
	var a: RefCounted = t._arsenal(t._swarm())
	a.aim = Vector3.ZERO
	a.swarm.spawn("ENM_001", Vector3.ZERO, 0.0)
	for n in 30:
		a.tick(1.0 / 60.0, Vector3.ZERO)
	t.check(a.fired <= 2, "dip dibe %d atış" % a.fired)
