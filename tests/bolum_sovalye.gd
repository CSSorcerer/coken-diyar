extends RefCounted
## Buzdolabı Şövalyesi (GDD 18): 24 yetenek, soğuk kaynağı, savurma silahı, omuz atılışı, ek alanlar, sınıf eşyası, kayıt.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Resource_ := preload("res://game/scripts/player/resource.gd")
const Shove := preload("res://game/scripts/player/shove.gd")
const ClassGear := preload("res://game/scripts/items/class_gear.gd")
const Text := preload("res://game/scripts/skills/skill_text.gd")
const KNIGHT := "CHR_003"
const STEP := 1.0 / 60.0
const PATH := "user://sinama_sovalye.json"

var t: SceneTree
var kit: RefCounted

func _world(id := "", rank := 1) -> Array:
	kit = Kit.new()
	kit.t = t
	kit.db = t._db()
	var s: RefCounted = kit._swarm()
	var b: RefCounted = t._book(KNIGHT)
	b.swarm = s
	b.room = s.ground
	b.hero.level = 30
	b.hero.base = kit.db.get_data(KNIGHT)
	var p: Node3D = kit._walker(b)
	s.world = Kit.Site.new()
	if id != "":
		b.raise(id, rank)
		b.slots[0] = id
	return [s, b, p]

func _end(w: Array) -> void:
	w[2].free()
	kit.db.free()

func _run(w: Array, seconds: float) -> void:
	for k in int(seconds / STEP):
		w[1].tick(STEP, w[2].position)

func _dummy(s: RefCounted, at: Vector3, hp := 5000.0) -> void:
	s.spawn("ENM_001", at, 0.0)
	s.hp[-1] = hp

func test_butun_yetenekleri_calisir() -> void:
	var trees := {}
	for id: String in t._book(KNIGHT).skills:
		var w := _world(id, 3)
		var s: RefCounted = w[0]
		var b: RefCounted = w[1]
		var d: Dictionary = b.skills[id]
		trees[d["agac"]] = trees.get(d["agac"], 0) + 1
		for locale: String in ["en", "tr"]:
			TranslationServer.set_locale(locale)
			t.check(TranslationServer.translate(id + "_DESC") != id + "_DESC", id + ": metin yok")
			for line in Text.lines(b, id, 2) + Text.synergies(b, id):
				t.check(not "UI_" in line, "%s: çevirisiz satır %s" % [id, line])
		t.check(not Text.lines(b, id, 2).is_empty(), id + ": sayılar yazılmalı")
		for k in 6:
			_dummy(s, Vector3(1.5 + k * 0.7, 0, 0.3 * (k % 3)))
		if d["tur"] == "aktif":
			t.check(b.use(0, Vector3.ZERO, Vector3.RIGHT), id + " kullanılamadı")
		_run(w, 6.0)
		var harmed := false
		for i: int in s.count():
			harmed = harmed or s.hp[i] < 4999.0
		if d["tur"] == "aktif" and d.has("hasar") and float(d["hasar"]) > 0.0 and id != "SKL_156":
			t.check(harmed, id + " hasar vermedi")
		_run(w, 20.0)
		b.engine.clear()
		t.check(b.engine.live.is_empty() and not w[2].carried and absf(w[2].haste) < 0.001, "%s arkasında kalan: %s" % [id, str(b.engine.live)])
		_end(w)
	TranslationServer.set_locale("en")
	t.check(trees == {"soguk": 8, "kapak": 8, "kiler": 8}, "ağaç başına 8: %s" % str(trees))

func test_ucuncu_nefes_dondurur() -> void:
	var w := _world("SKL_141", 1)
	_dummy(w[0], Vector3(2, 0, 0))
	_dummy(w[0], Vector3(-2, 0, 0))
	w[1].skills["SKL_141"] = w[1].skills["SKL_141"].duplicate(true)
	w[1].skills["SKL_141"]["etki"] = {} # Yalnız biriken nefes sınansın.
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.5)
	t.check(not w[0].fx[0].has("donma") and w[0].hp[0] < 5000.0, "iki nefes yalnız üşütür")
	_run(w, 0.25)
	t.check(w[0].fx[0].has("donma"), "üçüncü nefes dondurmalı")
	t.check(w[0].hp[1] == 5000.0, "arkadakine değmez")
	t.check(w[2].haste < -0.4, "üflerken ağırlaşır")
	_run(w, 2.0)
	t.check(absf(w[2].haste) < 0.001 and w[1].engine.live.is_empty(), "bitince yürüyüşü döner")
	_end(w)

func test_tuzla_buz_donmusu_kirar() -> void:
	var w := _world("SKL_146", 1)
	_dummy(w[0], Vector3(1.5, 0, 0))
	_dummy(w[0], Vector3(-1.5, 0, 0))
	_dummy(w[0], Vector3(5.5, 0, 0)) # Halkanın dışında, kıymığın içinde değil.
	_dummy(w[0], Vector3(4.4, 0, 0))
	w[0].pos[0] = Vector3(3.2, 0, 0)
	Kit.Harm.afflict(w[0], 0, "donma", 1.0, 2.0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	var plain: float = 5000.0 - w[0].hp[1]
	var frozen: float = 5000.0 - w[0].hp[0]
	t.check(plain > 0.0 and frozen > plain * 2.4, "donmuşa en az 2,5 kat: %f / %f" % [frozen, plain])
	t.check(w[0].hp[3] < 5000.0 and w[0].hp[2] == 5000.0, "kıymık yalnız yanındakini keser: %s" % str(w[0].hp))
	t.check(not w[0].fx[0].has("donma"), "kırılan buz çözülür")
	_end(w)

func test_kup_ve_konserve_seker() -> void:
	var w := _world("SKL_161", 1)
	for at: Vector3 in [Vector3(3, 0, 0), Vector3(3, 0, 3), Vector3(0, 0, 4.5), Vector3(-4, 0, 4)]:
		_dummy(w[0], at)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 2.0)
	var struck: Array = range(4).filter(func(i: int) -> bool: return w[0].hp[i] < 5000.0)
	t.check(struck == [0, 1, 2], "konserve iki kez seker, dördüncüye yetmez: %s" % str(struck))
	t.check(w[0].hp[0] < w[0].hp[1] and w[0].hp[1] < w[0].hp[2], "her sekişte hafifler")
	_end(w)

func test_kapali_dayanir_acilinca_patlar() -> void:
	var w := _world("SKL_151", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	_dummy(w[0], Vector3(2, 0, 0))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	h.damage(40.0, 0.5)
	t.check(is_equal_approx(h.hp, 90.0), "darbenin dörtte üçü dışarıda kalır: %f" % h.hp)
	t.check(w[2].haste < -0.7, "kapalıyken neredeyse yürüyemez")
	_run(w, 2.0)
	t.check(w[0].hp[0] == 5000.0, "açılmadan patlamaz")
	_run(w, 0.7)
	t.check(w[0].hp[0] < 5000.0 and w[0].fx[0].has("donma"), "açılınca soğuk çıkar")
	h.invulnerable = 0.0
	h.damage(40.0, 0.5)
	t.check(is_equal_approx(h.hp, 50.0), "açıldıktan sonra koruma biter: %f" % h.hp)
	w[1].cooldowns.clear()
	var before: float = w[0].hp[0]
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	w[1].engine.clear()
	t.check(w[0].hp[0] == before, "bölge değişince patlamaz")
	_end(w)

func test_nobette_olmez() -> void:
	var w := _world("SKL_157", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	for k in 12:
		h.invulnerable = 0.0
		h.damage(80.0, 0.0)
	t.check(h.hp >= 1.0, "nöbette can 1'in altına inmez: %f" % h.hp)
	_run(w, 5.2)
	h.invulnerable = 0.0
	h.damage(80.0, 0.0)
	t.check(h.hp <= 0.0, "nöbet bitince ölümlüdür")
	_end(w)

func test_ayna_mermiyi_geri_yollar() -> void:
	var w := _world("SKL_156", 1)
	_dummy(w[0], Vector3(5, 0, 0))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	w[0].shots.append({"pos": Vector3(3, 0.8, 0), "dir": Vector3.LEFT, "speed": 6.0, "damage": 30.0, "left": 3.0, "nasil": {}})
	_run(w, 0.05)
	t.check(w[0].shots.size() == 1, "uzaktaki mermi beklenir")
	w[0].shots[0]["pos"] = Vector3(1.5, 0.8, 0)
	_run(w, 0.05)
	t.check(w[0].shots.is_empty(), "yaklaşan mermi çevrilir")
	_run(w, 0.6)
	t.check(w[0].hp[0] < 4975.0, "atana döner: %f" % w[0].hp[0])
	_end(w)

func test_tangirti_ceker() -> void:
	var w := _world("SKL_153", 1)
	_dummy(w[0], Vector3(5, 0, 0))
	_dummy(w[0], Vector3(9, 0, 0))
	w[0].awake[0] = 0
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 1.0)
	t.check(w[0].awake[0] == 1 and w[0].pos[0].x < 2.8 and w[0].pos[0].x > 1.4, "sesi duyan gelir, üstüne binmez: %f" % w[0].pos[0].x)
	t.check(w[0].pos[1].x == 9.0, "uzaktaki duymaz")
	_end(w)

func test_kiler_iyilestirir() -> void:
	var w := _world("SKL_160", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	h.hp = 20.0
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.1)
	t.check(h.hp > 21.0 and h.hp < 30.0, "sıcak tabak lokma lokma: %f" % h.hp)
	_run(w, 4.2)
	t.check(absf(h.hp - 38.0) < 0.5, "dört saniyede yüzde 18: %f" % h.hp)
	w[1].raise("SKL_166", 1)
	w[1].slots[1] = "SKL_166"
	w[1].aim = Vector3.ZERO
	w[1].use(1, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 2.0)
	var fed: float = h.hp
	t.check(fed > 42.0, "sofrada iyileşir: %f" % fed)
	h.invulnerable = 0.0
	h.damage(10.0, 0.5)
	t.check(is_equal_approx(h.hp, fed - 8.0), "sofrada darbe hafifler: %f" % (fed - h.hp))
	w[2].position = Vector3(20, 0, 0)
	fed = h.hp
	_run(w, 1.0)
	t.check(is_equal_approx(h.hp, fed), "kalkan doymaz")
	w[1].raise("SKL_167", 1)
	w[1].slots[2] = "SKL_167"
	w[1].use(2, w[2].position, Vector3.RIGHT)
	t.check(is_equal_approx(h.hp, 100.0) and is_equal_approx(w[1].stats.total("hasar"), 0.3), "saklanan yemek canı doldurur, güç verir")
	_end(w)

func test_soguk_savasla_dolar_ateste_erir() -> void:
	var w := _world()
	var h: RefCounted = w[2].health
	h.setup_mana(60.0, 0.6)
	h.setup(100.0)
	var cold := Resource_.new()
	cold.setup(w[2], kit.db.get_data(KNIGHT), w[0])
	h.mana = 10.0
	_dummy(w[0], Vector3(1, 0, 0))
	w[0].hit(0, 5.0)
	h.damage(5.0, 0.5)
	t.check(is_equal_approx(h.mana, 17.0), "vurunca 3, vurulunca 4: %f" % h.mana)
	w[0].world.lamp = {"yer": Vector3(1, 0, 0), "acik": true}
	h.mana = 50.0
	for k in 120:
		cold.tick(STEP)
	t.check(absf(h.mana - 48.0) < 0.1, "ateşin yanında erir: %f" % h.mana)
	h.mana = 20.0
	for k in 120:
		cold.tick(STEP)
	t.check(is_equal_approx(h.mana, 20.0), "yarının altındakini ateş almaz: %f" % h.mana)
	_end(w)

func test_masa_ve_satir_savrulur() -> void:
	var db: Node = t._db()
	var a: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
	a.defs = db.all("WPN_")
	a.swarm = t._swarm()
	a.give("WPN_012")
	_dummy(a.swarm, Vector3(1.5, 0, 0))
	_dummy(a.swarm, Vector3(1.2, 0, 1.0))
	_dummy(a.swarm, Vector3(-1.5, 0, 0))
	_dummy(a.swarm, Vector3(6, 0, 0))
	a.tick(STEP, Vector3.ZERO, true, Vector3.RIGHT)
	t.check(a.fired == 1 and a.shots.is_empty() and a.swarm.hp[0] == 5000.0, "önce gerilir")
	for k in 40:
		a.tick(STEP, Vector3.ZERO, false, Vector3.RIGHT)
	var hurt: Array = range(4).filter(func(i: int) -> bool: return a.swarm.hp[i] < 5000.0)
	t.check(hurt == [0, 1], "önündeki yaya vurur, arkaya ve uzağa değil: %s" % str(hurt))
	var once: float = 5000.0 - a.swarm.hp[0]
	t.check(is_equal_approx(once, float(db.get_data("WPN_012")["hasar"])), "silah hasarı: %f" % once)
	a.stats.add("mermi_adet", 1.0)
	t.check(a.swings.phase > 0.6 and a.swings.pending.is_empty(), "vuruş bitti")
	for k in 120:
		a.tick(STEP, Vector3.ZERO, true, Vector3.RIGHT)
	t.check(a.fired == 3 and 5000.0 - a.swarm.hp[0] > once * 3.0, "saniyede bir vurur; fazladan ışık darbeyi ağırlaştırır")
	# Silahın soğuğu düz güçtür, kanaması darbenin payıdır.
	var blows: RefCounted = load("res://game/scripts/combat/blows.gd").new()
	blows.cfg = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["savas"]
	blows.stats = a.stats
	blows.vitals = load("res://game/scripts/player/health.gd").new()
	blows.swarm = a.swarm
	blows.strike(0, {"damage": 20.0, "etki": db.get_data("WPN_012")["etki"]})
	t.check(a.swarm.fx[0].has("yavas") and is_equal_approx(a.swarm.fx[0]["yavas"]["guc"], 0.2), "maşa yavaşlatır: %s" % str(a.swarm.fx[0]))
	db.free()

func test_omuz_atilisi() -> void:
	var w := _world()
	var p: Node3D = w[2]
	p.setup(kit.db.get_data(KNIGHT), 200.0)
	var shove := Shove.new()
	shove.setup(p, kit.db.get_data(KNIGHT), w[0], func() -> float: return 20.0)
	_dummy(w[0], Vector3(2, 0, 0.3))
	p.step(STEP, Vector2.RIGHT, true)
	for k in 30:
		shove.tick()
		p.step(STEP, Vector2.ZERO, false)
	t.check(is_equal_approx(5000.0 - w[0].hp[0], 16.0), "omuz bir kez vurur: %f" % (5000.0 - w[0].hp[0]))
	t.check(w[0].pos[0].z > 0.6 and w[0].fx[0].has("sersem"), "kenara iter, sersemletir")
	_end(w)

func test_sinif_silahi_ganimet_kayit() -> void:
	var loot: RefCounted = t._loot()
	loot.class_id = KNIGHT
	loot.level = 27
	loot.rng.seed = 5
	var seen := {}
	for k in 600:
		var item: Dictionary = loot.make_item(["siradan", "buyulu", "nadir", "benzersiz"][k % 4], 27, "silah")
		t.check(ClassGear.fits(loot.items[item["item"]], KNIGHT), "başkasının silahı düştü: " + item["item"])
		if loot.items[item["item"]].get("sinif", "") == KNIGHT:
			seen[item["item"]] = true
	t.check(seen.size() == 10, "on silahın hepsi düşebilmeli: %s" % str(seen.keys()))
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag.items = loot.items
	bag.affixes = loot.affixes
	bag.class_id = KNIGHT
	var db: Node = t._db()
	ClassGear.start(bag, db.get_data(KNIGHT)["baslangic"])
	t.check(bag.belt.count("can") >= 4 and bag.equipped.size() == 1, "başlangıç eşyası: %s" % str(bag.belt))
	bag.equipped["silah"] = {"item": "ITM_152", "nadirlik": "siradan", "ekler": [], "tanimli": true}
	t.check(ClassGear.weapon_id(bag, "WPN_012") == "WPN_013", "satır silahı değiştirir")
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	roster.erase(PATH)
	roster.create("Osric", KNIGHT, PATH)
	t.check(save.active_class(PATH) == KNIGHT, "seçilen sınıf açılmalı")
	var b: RefCounted = t._book(KNIGHT)
	b.hero.base = db.get_data(KNIGHT)
	b.raise("SKL_151", 2)
	b.slots = ["SKL_151", "", "", ""]
	save.write(save.snapshot(b.hero, bag, b, "t"), PATH)
	roster._cache.clear()
	var again: RefCounted = t._book(KNIGHT)
	var bag2: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag2.items = bag.items
	save.apply(save.read(PATH), again.hero, bag2, again)
	t.check(again.ranks == b.ranks and again.slots == b.slots and bag2.equipped["silah"]["item"] == "ITM_152", "kayıt gidiş dönüş")
	roster.erase(PATH)
	db.free()

func test_kaynak_adi_ve_ses() -> void:
	var db: Node = t._db()
	for id: String in ["CHR_002", "CHR_003"]:
		var res: Dictionary = db.get_data(id)["kaynak"]
		for key: String in [res["ad"], res["huy"]]:
			t.check(TranslationServer.get_translation_object("en").get_message(key) != "", key + " çevrilmemiş")
	var sheet := FileAccess.get_file_as_string("res://game/scripts/ui/character_screen.gd")
	t.check(sheet.contains("\"kaynak\""), "karakter kâğıdı kaynağın adını yazmalı")
	for tree: String in db.get_data(KNIGHT)["agaclar"]:
		t.check(TranslationServer.get_translation_object("en").get_message("UI_TREE_" + tree.to_upper()) != "", tree + " ağacının adı yok")
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["olaylar"]
	for id: String in t._book(KNIGHT).skills:
		if t._book(KNIGHT).skills[id]["tur"] == "aktif":
			t.check(rules.has(id + "_salinir"), id + ": sesi yok")
	for name: String in ["idle", "run", "attack", "run_attack", "cast", "hit", "die", "guard", "breath", "shoulder", "open", "rest"]:
		var model: Node = (load("res://assets/models/MDL_111.glb") as PackedScene).instantiate()
		t.check((model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).has_animation(name), name + " klibi yok")
		model.free()
	db.free()

func test_kiler_esyalari_modelde_var() -> void:
	var models: GDScript = load("res://game/scripts/map/models.gd")
	for part: String in (load("res://game/scripts/skills/view_larder.gd") as GDScript).PARTS:
		t.check((models.mesh("MDL_117:" + part) as Mesh).get_surface_count() > 0, "MDL_117 içinde %s yok" % part)
