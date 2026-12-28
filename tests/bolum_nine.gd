extends RefCounted
## Mezarcı Nine (GDD 18): 24 yetenek, toprak, tünel, çukura gömme, taş, tuz, işaretlenenin ardından verdiği, yeniden kalkış, alay, sınıf eşyası, kocasıyla sözleri, kayıt.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Resource_ := preload("res://game/scripts/player/resource.gd")
const ClassGear := preload("res://game/scripts/items/class_gear.gd")
const Text := preload("res://game/scripts/skills/skill_text.gd")
const GRANNY := "CHR_004"
const STEP := 1.0 / 60.0
const PATH := "user://sinama_nine.json"

var t: SceneTree
var kit: RefCounted

func _world(id := "", rank := 1) -> Array:
	kit = Kit.new()
	kit.t = t
	kit.db = t._db()
	var s: RefCounted = kit._swarm()
	var b: RefCounted = t._book(GRANNY)
	b.swarm = s
	b.room = s.ground
	b.hero.level = 30
	b.hero.base = kit.db.get_data(GRANNY)
	var p: Node3D = kit._walker(b)
	s.world = Kit.Site.new()
	var res := Resource_.new()
	res.setup(p, kit.db.get_data(GRANNY), s)
	b.engine.set_meta("kaynak", res)
	if id != "":
		b.raise(id, rank)
		b.slots[0] = id
	return [s, b, p, res]

func _end(w: Array) -> void:
	w[1].engine.clear()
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
	for id: String in t._book(GRANNY).skills:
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
		_run(w, 7.0)
		var harmed := false
		for i: int in s.count():
			harmed = harmed or s.hp[i] < 4999.0
		if d["tur"] == "aktif" and float(d.get("hasar", 0.0)) > 0.0:
			t.check(harmed, id + " hasar vermedi")
		_run(w, 14.0)
		b.engine.clear()
		t.check(b.engine.live.is_empty() and not w[2].carried and absf(w[2].haste) < 0.001, "%s arkasında kalan: %s" % [id, str(b.engine.live)])
		_end(w)
	TranslationServer.set_locale("en")
	t.check(trees == {"kurek": 8, "gomu": 8, "eski": 8}, "ağaç başına 8: %s" % str(trees))

func test_toprak_birikir_ve_harcanir() -> void:
	var w := _world("SKL_190", 1)
	for k in 7:
		w[0].removed.emit(Vector3(2, 0, 0), {"id": "ENM_001", "etkiler": []}, false)
	t.check(w[3].soil == 5, "sepet beş avuç alır: %d" % w[3].soil)
	w[3].soil = 0
	w[0].removed.emit(Vector3(9, 0, 0), {"id": "ENM_001", "etkiler": []}, false)
	t.check(w[3].soil == 0, "uzakta ölen toprak vermez")
	var plain: float = w[1].engine.damage("SKL_190")
	w[3].soil = 5
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[3].soil == 0 and is_equal_approx(w[1].engine.damage("SKL_190"), plain * 1.6), "beş toprak %%60 katar: %f / %f" % [w[1].engine.damage("SKL_190"), plain])
	w[1].cooldowns.clear()
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(is_equal_approx(w[1].engine.damage("SKL_190"), plain), "topraksız kazılan yalın kalır")
	w[3].soil = 3
	w[1].raise("SKL_180", 1)
	w[1].slots[1] = "SKL_180"
	w[1].use(1, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[3].soil == 3, "kürek darbesi toprağa dokunmaz")
	_end(w)

func test_acik_mezar_tutar() -> void:
	var w := _world("SKL_190", 1)
	w[1].aim = Vector3(3, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.6)
	t.check(w[1].engine.live.size() == 1, "boş çukur bekler")
	_dummy(w[0], Vector3(3.2, 0, 0))
	_run(w, 0.1)
	t.check(w[0].hp[0] < 5000.0 and w[0].fx[0].has("bagli"), "düşeni tutar")
	t.check(w[1].engine.live.is_empty(), "bir kez dolar")
	_end(w)

func test_yerin_altindan() -> void:
	var w := _world("SKL_184", 1)
	_dummy(w[0], Vector3(3, 0, 0))
	_dummy(w[0], Vector3(6.8, 0, 0))
	w[1].aim = Vector3(9, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.2)
	t.check(w[2].carried and w[2].health.invulnerable > 0.0 and w[0].hp[0] == 5000.0, "toprağın altındayken kimseye değmez")
	_run(w, 0.5)
	t.check(not w[2].carried and absf(w[2].position.x - 6.0) < 0.1, "altı metre ötede çıkar: %f" % w[2].position.x)
	t.check(w[0].hp[0] == 5000.0 and w[0].hp[1] < 5000.0 and w[0].pos[1].x > 7.4, "yalnız çıktığı yerdekini savurur")
	_end(w)

func test_topragi_yarar_bir_kez_vurur() -> void:
	var w := _world("SKL_181", 1)
	_dummy(w[0], Vector3(1.9, 0, 0)) # İki parçanın ortasında.
	_dummy(w[0], Vector3(5.5, 0, 0))
	_dummy(w[0], Vector3(0, 0, 4))
	w[1].aim = Vector3(6, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 1.5)
	t.check(is_equal_approx(5000.0 - w[0].hp[0], w[1].engine.damage("SKL_181")), "yarık bir kez vurur: %f" % (5000.0 - w[0].hp[0]))
	t.check(w[0].hp[1] < 5000.0 and w[0].hp[2] == 5000.0, "çizgi boyunca, yalnız önüne")
	_end(w)

func test_mezar_tasi_yolu_keser() -> void:
	var w := _world("SKL_183", 1)
	w[1].aim = Vector3(3, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.8)
	_dummy(w[0], Vector3(3.3, 0, 0))
	w[0].shots.append({"pos": Vector3(3.2, 0.8, 0), "dir": Vector3.LEFT, "speed": 6.0, "damage": 30.0, "left": 3.0, "nasil": {}})
	_run(w, 0.3)
	t.check(w[0].shots.is_empty(), "taş mermiyi tutar")
	t.check(w[0].pos[0].distance_to(Vector3(3, 0, 0)) > 0.8 and w[0].hp[0] == 5000.0, "taşın içinden geçilmez")
	_run(w, 5.0)
	t.check(w[1].engine.live.is_empty(), "taş bir süre sonra batar")
	_end(w)

func test_alti_ayak_gomer() -> void:
	var w := _world("SKL_187", 1)
	_dummy(w[0], Vector3(3, 0, 0))
	_dummy(w[0], Vector3(4, 0, 0))
	var full: float = w[0].full_hp("ENM_001", 0)
	w[0].hp[1] = full * 0.15 + w[1].engine.damage("SKL_187") * 3.0
	var gone := [0]
	w[1].acted.connect(func(what: String, _at: Vector3, _d: Dictionary) -> void: gone[0] += 1 if what == "gomulur" else 0)
	w[1].aim = Vector3(3, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 1.0)
	t.check(gone[0] == 0 and w[0].count() == 2, "canı çok olan çukurdan çıkar")
	w[0].hp[1] = full * 0.18
	_run(w, 0.4)
	t.check(gone[0] == 1 and w[0].count() == 1, "canı azalan gömülür")
	_end(w)

func test_tuz_siradani_disarida_tutar() -> void:
	var w := _world("SKL_203", 1)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.3)
	_dummy(w[0], Vector3(2, 0, 0))
	_dummy(w[0], Vector3(0, 0, 2))
	w[0].champion[1] = 1
	_run(w, 1.0)
	t.check(w[0].pos[0].x > 2.7 and w[0].hp[0] < 5000.0, "sıradan olan kıyıda yanar: %f" % w[0].pos[0].x)
	t.check(absf(w[0].pos[1].z - 2.0) < 0.01, "şampiyon girer")
	_end(w)

func test_adi_soylenen_yatinca_verir() -> void:
	var w := _world("SKL_193", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	h.hp = 50.0
	_dummy(w[0], Vector3(3, 0, 0), 5.0)
	_dummy(w[0], Vector3(12, 0, 0), 5.0)
	w[1].aim = Vector3(3, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[0].fx[0].has("isaret") and not w[0].fx[1].has("isaret"), "yalnız gösterileni işaretler")
	w[0].hit(1, 50.0)
	t.check(is_equal_approx(h.hp, 50.0), "adı söylenmeyen bir şey vermez")
	w[0].hit(0, 50.0)
	t.check(is_equal_approx(h.hp, 56.0) and w[3].soil == 3, "can ve toprak verir: %f, %d" % [h.hp, w[3].soil])
	_end(w)

func test_daha_degil() -> void:
	var w := _world("SKL_207", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	h.damage(40.0, 0.0)
	t.check(is_equal_approx(h.hp, 60.0), "öldürmeyen darbe olduğu gibi geçer")
	h.damage(500.0, 0.0)
	t.check(is_equal_approx(h.hp, 60.0) or is_equal_approx(h.hp, 40.0), "ölümcül darbede kalkar: %f" % h.hp)
	_run(w, 0.1)
	t.check(w[1].engine.live.is_empty(), "bir kez")
	h.invulnerable = 0.0
	h.damage(500.0, 0.0)
	t.check(h.hp <= 0.0, "ikincisinde kalkamaz")
	_end(w)

func test_cay_can_ve_nefes() -> void:
	var w := _world("SKL_200", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	h.hp = 20.0
	h.setup_mana(100.0, 0.0)
	h.mana = 14.0
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 8.1)
	t.check(absf(h.hp - 34.0) < 0.5 and absf(h.mana - 24.0) < 0.6, "çay: can %f, nefes %f" % [h.hp, h.mana])
	_end(w)

func test_azar_gevsetir() -> void:
	var w := _world("SKL_201", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	_dummy(w[0], Vector3(2, 0, 0))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[0].fx[0].has("korku"), "duyan kaçar")
	h.damage(20.0, 0.0)
	t.check(is_equal_approx(h.hp, 84.0), "azardan sonra darbeler hafif: %f" % h.hp)
	_run(w, 4.1)
	h.damage(20.0, 0.0)
	t.check(is_equal_approx(h.hp, 64.0), "dört saniye sonra eskisi gibi: %f" % h.hp)
	_end(w)

func test_alay_onden_yurur() -> void:
	var w := _world("SKL_196", 1)
	w[2].facing = Vector2.RIGHT
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 3.0)
	var ghosts: Array = w[1].engine.live.filter(func(e: Dictionary) -> bool: return e["tur"] == "yoldas")
	t.check(ghosts.size() == 4 and ghosts.all(func(e: Dictionary) -> bool: return e["pos"].x > 0.8), "dört fenerci önde: %s" % str(ghosts.map(func(e: Dictionary) -> Vector3: return e["pos"])))
	_run(w, 14.0)
	t.check(w[1].engine.live.is_empty(), "sonra yatarlar")
	w[1].raise("SKL_197", 1)
	w[1].slots[1] = "SKL_197"
	w[1].vitals.mana = 200.0
	w[1].use(1, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[1].engine.live.size() == 12, "gömdüğü herkes: %d" % w[1].engine.live.size())
	_end(w)

func test_kurek_ve_kapi_demiri() -> void:
	var db: Node = t._db()
	for row: Array in [["WPN_014", [0, 1]], ["WPN_015", [0, 3]]]:
		var a: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
		a.defs = db.all("WPN_")
		a.swarm = t._swarm()
		a.give(row[0])
		for at: Vector3 in [Vector3(1.5, 0, 0), Vector3(1.3, 0, 1.0), Vector3(-1.5, 0, 0), Vector3(2.8, 0, 0)]:
			_dummy(a.swarm, at)
		for k in 60:
			a.tick(STEP, Vector3.ZERO, k == 0, Vector3.RIGHT)
		var hurt: Array = range(4).filter(func(i: int) -> bool: return a.swarm.hp[i] < 5000.0)
		t.check(hurt == row[1], "%s kime değdi: %s" % [row[0], str(hurt)])
	db.free()

func test_sinif_silahi_ganimet_kayit() -> void:
	var loot: RefCounted = t._loot()
	loot.class_id = GRANNY
	loot.level = 27
	loot.rng.seed = 5
	var seen := {}
	for k in 600:
		var item: Dictionary = loot.make_item(["siradan", "buyulu", "nadir", "benzersiz"][k % 4], 27, "silah")
		t.check(ClassGear.fits(loot.items[item["item"]], GRANNY), "başkasının silahı düştü: " + item["item"])
		if loot.items[item["item"]].get("sinif", "") == GRANNY:
			seen[item["item"]] = true
	t.check(seen.size() == 10, "on silahın hepsi düşebilmeli: %s" % str(seen.keys()))
	var db: Node = t._db()
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag.items = loot.items
	bag.affixes = loot.affixes
	bag.class_id = GRANNY
	ClassGear.start(bag, db.get_data(GRANNY)["baslangic"])
	t.check(bag.belt.count("can") >= 3 and bag.equipped.size() == 1, "başlangıç eşyası: %s" % str(bag.belt))
	bag.equipped["silah"] = {"item": "ITM_162", "nadirlik": "siradan", "ekler": [], "tanimli": true}
	t.check(ClassGear.weapon_id(bag, "WPN_014") == "WPN_015", "kapı demiri silahı değiştirir")
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	roster.erase(PATH)
	roster.create("Hester", GRANNY, PATH)
	t.check(save.active_class(PATH) == GRANNY, "seçilen sınıf açılmalı")
	var b: RefCounted = t._book(GRANNY)
	b.hero.base = db.get_data(GRANNY)
	b.raise("SKL_190", 2)
	b.slots = ["SKL_190", "", "", ""]
	save.write(save.snapshot(b.hero, bag, b, "t"), PATH)
	roster._cache.clear()
	var again: RefCounted = t._book(GRANNY)
	var bag2: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag2.items = bag.items
	save.apply(save.read(PATH), again.hero, bag2, again)
	t.check(again.ranks == b.ranks and again.slots == b.slots and bag2.equipped["silah"]["item"] == "ITM_162", "kayıt gidiş dönüş")
	roster.erase(PATH)
	db.free()

func test_kocasiyla_sozleri() -> void:
	var words: RefCounted = load("res://game/scripts/skills/view_nine_words.gd").new()
	words.meet(1.0)
	t.check(words._queue[0][2] == "BOS_001_CHR_004" and words._queue[1][2] == "CHR_004_BOS_1", "önce o, sonra Nine konuşur")
	words.meet(1.0)
	t.check(words._queue.size() == 2, "bir kez tanışırlar")
	words.meet(0.5)
	words.meet(0.2)
	t.check(words._queue.size() == 4, "canı azaldıkça iki söz daha")
	for key: String in ["BOS_001_CHR_004", "CHR_004_BOS_1", "CHR_004_BOS_2", "CHR_004_BOS_3", "CHR_004_BOS_4", "CHR_004_LOW", "CHR_004_HURT", "CHR_004_INTRO"]:
		for lang: String in ["en", "tr"]:
			t.check(TranslationServer.get_translation_object(lang).get_message(key) != "", "%s (%s) yok" % [key, lang])

func test_ses_model_ve_agaclar() -> void:
	var db: Node = t._db()
	var res: Dictionary = db.get_data(GRANNY)["kaynak"]
	for key: String in [res["ad"], res["huy"]]:
		t.check(TranslationServer.get_translation_object("en").get_message(key) != "", key + " çevrilmemiş")
	for tree: String in db.get_data(GRANNY)["agaclar"]:
		t.check(TranslationServer.get_translation_object("en").get_message("UI_TREE_" + tree.to_upper()) != "", tree + " ağacının adı yok")
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["olaylar"]
	for id: String in t._book(GRANNY).skills:
		if t._book(GRANNY).skills[id]["tur"] == "aktif":
			t.check(rules.has(id + "_salinir"), id + ": sesi yok")
	for id: String in ["SKL_196", "SKL_197"]: # Yandaşın ortak sesi Tavuk'un paketindedir.
		for what: String in ["dogar", "gagalar", "yandas_olur"]:
			t.check(rules.has("%s_%s" % [id, what]), "%s_%s sesi yok" % [id, what])
	var model: Node = (load("res://assets/models/MDL_112.glb") as PackedScene).instantiate()
	var anim: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	for name: String in db.get_data("MDL_112")["klipler"]:
		t.check(anim.has_animation(name), name + " klibi yok")
	var bones: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	for bone: String in ["toprak", "koli", "fener", "kurek", "mizrak"]:
		t.check(bones.find_bone(bone) >= 0, bone + " kemiği yok")
	model.free()
	var parts := {}
	var folk: Node = (load("res://assets/models/MDL_115.glb") as PackedScene).instantiate()
	for m: Node in folk.find_children("*", "MeshInstance3D", true, false):
		parts[String(m.name)] = true
	for part: String in db.get_data("MDL_115")["parcalar"]:
		t.check(parts.has(part), "MDL_115 içinde %s yok" % part)
	folk.free()
	db.free()
