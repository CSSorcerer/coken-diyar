extends RefCounted
## Tavuk Büyücüsü ve kahraman altyapısı (GDD 18): yeni yetenek türleri, kaynak huyu, sınıf silahı, ganimet süzgeci, kayıt.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Resource_ := preload("res://game/scripts/player/resource.gd")
const ClassGear := preload("res://game/scripts/items/class_gear.gd")
const Text := preload("res://game/scripts/skills/skill_text.gd")
const HEN := "CHR_002"
const STEP := 1.0 / 60.0
const PATH := "user://sinama_tavuk.json"

var t: SceneTree
var kit: RefCounted

func _world(id := "", rank := 1) -> Array:
	kit = Kit.new()
	kit.t = t
	kit.db = t._db()
	var s: RefCounted = kit._swarm()
	var b: RefCounted = t._book(HEN)
	b.swarm = s
	b.room = s.ground
	b.hero.level = 30
	var p: Node3D = kit._walker(b)
	s.world = Kit.Site.new()
	if id != "":
		b.raise(id, rank)
		b.slots[0] = id
	return [s, b, p]

func _end(w: Array) -> void:
	w[2].free()
	kit.db.free()

func _run(w: Array, seconds: float, live := false) -> void:
	for k in int(seconds / STEP):
		if live:
			w[0].tick(STEP, w[2].position, 0.0)
		w[1].tick(STEP, w[2].position)

func _dummy(s: RefCounted, at: Vector3, hp := 5000.0) -> void:
	s.spawn("ENM_001", at, 0.0)
	s.hp[-1] = hp

func test_butun_yetenekleri_calisir() -> void:
	var trees := {}
	for id: String in t._book(HEN).skills:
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
		if d["tur"] == "aktif" and not id in ["SKL_114", "SKL_124"]:
			t.check(harmed, id + " hasar vermedi")
		_run(w, 27.0)
		b.engine.clear()
		t.check(b.engine.live.all(func(e: Dictionary) -> bool: return e["tur"] == "yoldas" and e["left"] == INF) and not w[2].carried and absf(w[2].haste) < 0.001, "%s arkasında kalan: %s" % [id, str(b.engine.live)])
		_end(w)
	TranslationServer.set_locale("en")
	t.check(trees == {"safak": 8, "kulucka": 8, "tuy": 8}, "ağaç başına 8: %s" % str(trees))

func test_civcivler_yurur_dovusur_yeniden_cikar() -> void:
	var w := _world("SKL_110", 4)
	var s: RefCounted = w[0]
	var b: RefCounted = w[1]
	t.check(b.use(0, Vector3.ZERO, Vector3.RIGHT) and b.engine.live.size() == 3, "4. seviyede üç civciv: %d" % b.engine.live.size())
	w[2].position = Vector3(8, 0, 0)
	_run(w, 2.0)
	t.check(b.engine.live.all(func(e: Dictionary) -> bool: return e["pos"].distance_to(w[2].position) < 3.0), "kahramanı izlemeli")
	_dummy(s, Vector3(11, 0, 0))
	_dummy(s, Vector3(8, 0, 4))
	Kit.Harm.afflict(s, 1, "isaret", 0.2, 8.0)
	_run(w, 3.0)
	t.check(s.hp[1] < 5000.0 and s.hp[0] == 5000.0, "işaretliye birlikte saldırmalı: %s" % str(s.hp))
	var chick: Dictionary = b.engine.live[0]
	b.engine.Kinds.Mates.wound(b.engine, chick, 9999.0)
	_run(w, 1.2)
	t.check(chick["hal"] == "yumurta", "ölünce yumurta kalmalı: " + chick["hal"])
	_run(w, 6.6)
	t.check(chick["hal"] in ["dogus", "gez", "vur"] and chick["can"] > 0.0, "altı saniyede çıkmalı: " + chick["hal"])
	b.clear()
	t.check(b.engine.live.size() == 3, "bölge değişince kalmalı")
	w[2].position = Vector3(-90, 0, 0)
	_run(w, 0.2)
	t.check(chick["pos"].distance_to(w[2].position) < 4.0, "yeni bölgeye gelmeli")
	b.stats.add("cagri_adet", 2.0)
	b.cooldowns.clear()
	b.use(0, w[2].position, Vector3.RIGHT)
	t.check(b.engine.live.size() == 5, "Kalabalık Yuva iki civciv ekler")
	b.hero.skill_points = 0
	b.reset()
	_run(w, 0.1)
	t.check(b.engine.live.is_empty(), "puan sıfırlanınca sürü dağılır")
	_end(w)

func test_surunun_siniri_ve_gecici_civciv() -> void:
	var w := _world("SKL_117", 1)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[1].engine.live.size() == 6, "altı geçici civciv: %d" % w[1].engine.live.size())
	w[1].cooldowns.clear()
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[1].engine.live.size() == 8, "geçicilerin sınırı sekiz: %d" % w[1].engine.live.size())
	_run(w, 13.5)
	t.check(w[1].engine.live.is_empty(), "süresi dolan gider")
	_end(w)

func test_kanat_perdesi_ve_redcomb_siperi() -> void:
	var w := _world("SKL_114", 1)
	var b: RefCounted = w[1]
	var h: RefCounted = w[2].health
	h.setup(100.0)
	b.use(0, Vector3.ZERO, Vector3.RIGHT)
	h.damage(20.0, 0.5)
	t.check(is_equal_approx(h.hp, 100.0), "perde yarayı karşılamalı: %f" % h.hp)
	h.invulnerable = 0.0
	h.damage(20.0, 0.5)
	t.check(is_equal_approx(h.hp, 85.0), "yüzde 25'lik perde biter: %f" % h.hp)
	b.engine.clear()
	b.raise("SKL_116", 1)
	b.slots[1] = "SKL_116"
	b.use(1, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 1.0)
	h.invulnerable = 0.0
	h.hp = 100.0
	h.damage(20.0, 0.5)
	t.check(is_equal_approx(h.hp, 87.0) and b.engine.live[0]["can"] < b.engine.live[0]["tam"], "horoz payını üstlenmeli: %f" % h.hp)
	_run(w, 26.0)
	t.check(b.engine.live.is_empty(), "horoz 25 saniye kalır")
	_end(w)

func test_yer_alani_uyarir_sonra_yakar() -> void:
	var w := _world("SKL_107", 1)
	_dummy(w[0], Vector3(2, 0, 0))
	w[1].aim = Vector3.ZERO
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.9)
	t.check(w[0].hp[0] == 5000.0 and w[0].world.beacons.size() == 1, "önce yalnız uyarı ve ışık")
	_run(w, 5.4)
	var dealt: float = 5000.0 - w[0].hp[0]
	t.check(dealt > w[1].damage_of("SKL_107") * 4.0, "beş saniye saniyelik hasar: %f" % dealt)
	t.check(w[1].engine.live.is_empty() and w[0].world.beacons.is_empty(), "güneş batınca ışığı da gider")
	_end(w)

func test_tuy_bulutu_gizler() -> void:
	var w := _world("SKL_123", 1)
	w[1].aim = Vector3.ZERO
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.1)
	var h: RefCounted = w[2].health
	t.check(is_equal_approx(h.dodge, 0.4), "bulutta darbe şaşmalı: %f" % h.dodge)
	h.setup(100000.0)
	var missed := [0]
	h.dodged.connect(func(_a: float) -> void: missed[0] += 1)
	for k in 200:
		h.invulnerable = 0.0
		h.damage(1.0, 0.5)
	t.check(missed[0] > 50 and missed[0] < 110, "200 darbenin yaklaşık 80'i boşa: %d" % missed[0])
	_run(w, 6.0)
	t.check(h.dodge == 0.0, "bulut dağılınca görünür")
	_end(w)

func test_hale_kahramanla_gezer() -> void:
	var w := _world()
	w[1].skills["SKL_999"] = {"agac": "x", "tur": "aktif", "davranis": "aura", "mana": 1, "bekleme": 1, "hasar": 20, "yaricap": 2.0, "sure": 4, "ara": 0.5, "statlar": {"hasar": 0.5}}
	w[1].raise("SKL_999", 1)
	w[1].slots[0] = "SKL_999"
	_dummy(w[0], Vector3(10, 0, 0))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(is_equal_approx(w[1].stats.total("hasar"), 0.5), "hale stat vermeli")
	_run(w, 1.0)
	t.check(w[0].hp[0] == 5000.0, "uzaktakine değmez")
	w[2].position = Vector3(9, 0, 0)
	_run(w, 2.0)
	t.check(w[0].hp[0] < 4970.0, "gidince yakmalı: %f" % w[0].hp[0])
	_run(w, 1.5)
	t.check(w[1].engine.live.is_empty() and is_zero_approx(w[1].stats.total("hasar")), "süre bitince iz kalmaz")
	_end(w)

func test_atilan_yumurta_her_yerde_patlar() -> void:
	var w := _world("SKL_111", 1)
	var bursts := [0]
	w[1].acted.connect(func(what: String, _at: Vector3, _d: Dictionary) -> void: bursts[0] += int(what == "patla"))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 2.0)
	t.check(bursts[0] == 1, "menzil sonunda patlar")
	_dummy(w[0], Vector3(3, 0, 0))
	_dummy(w[0], Vector3(3, 0, 1.2))
	w[1].cooldowns.clear()
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 1.0)
	t.check(bursts[0] == 2 and w[0].hp[0] < 5000.0 and w[0].hp[1] < 5000.0, "yanındakine de değer")
	w[1].cooldowns.clear()
	w[1].use(0, Vector3.ZERO, Vector3.LEFT)
	w[1].engine.clear()
	t.check(bursts[0] == 2, "bölge değişince patlamaz")
	_end(w)

func test_kabarma_bosluga_iter() -> void:
	var w := _world("SKL_126", 1)
	_dummy(w[0], Vector3(1.5, 0, 0.2))
	w[0].ground.holes[Vector2i(3, 0)] = true
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	for k in 60:
		w[0].tick(STEP, Vector3.ZERO, 0.0)
	t.check(w[0].count() == 0, "kenardaki boşluğa düşmeli")
	_end(w)

func test_kaynak_huylari() -> void:
	var w := _world()
	var h: RefCounted = w[2].health
	h.setup_mana(100.0, 4.0)
	h.mana = 0.0
	var warm := Resource_.new()
	warm.setup(w[2], {"kaynak": {"fener_yaninda": 2.0}}, w[0])
	for k in 60:
		h.tick(STEP)
		warm.tick(STEP)
	t.check(absf(h.mana - 4.0) < 0.1, "fenersiz yalnız kendi dolumu: %f" % h.mana)
	w[0].world.lamp = {"yer": Vector3(1, 0, 0), "acik": true}
	for k in 60:
		h.tick(STEP)
		warm.tick(STEP)
	t.check(h.mana > 10.5, "fener yanında iki kat: %f" % h.mana)
	h.setup(100.0)
	h.mana = 10.0
	var minutes := Resource_.new()
	minutes.setup(w[2], {"kaynak": {"borc": {"en_cok": 30, "can_orani": 0.5, "odeme_sn": 5.0}}}, w[0])
	t.check(h.spend(30.0) and h.mana == -20.0 and not h.spend(20.0), "borca girer, sınırı aşamaz")
	h.mana_regen = 0.0
	for k in 320:
		minutes.tick(STEP)
	t.check(absf(h.mana) < 0.01 and absf(h.hp - 90.0) < 0.2, "borç canla ödenir: %f %f" % [h.mana, h.hp])
	var cold := Resource_.new()
	h.debt = 0.0
	cold.setup(w[2], {"kaynak": {"vurunca": 3, "hasar_alinca": 4, "toprak": {"en_cok": 5, "yaricap": 6.0, "sinif_carpan": 0.12}}}, w[0])
	_dummy(w[0], Vector3(1, 0, 0), 10.0)
	w[0].hit(0, 5.0)
	t.check(is_equal_approx(h.mana, 3.0), "vurunca dolar: %f" % h.mana)
	w[0].hit(0, 50.0)
	t.check(cold.soil == 1 and is_equal_approx(cold.take_soil(), 1.12) and cold.soil == 0, "ölen toprak verir, harcanınca biter")
	_end(w)

func test_sinif_silahi_ve_ganimet() -> void:
	var loot: RefCounted = t._loot()
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag.items = loot.items
	bag.affixes = loot.affixes
	bag.class_id = HEN
	loot.class_id = HEN
	loot.level = 27
	loot.rng.seed = 11
	var seen := {}
	for k in 600:
		var item: Dictionary = loot.make_item(["siradan", "buyulu", "nadir", "benzersiz"][k % 4], 27, "silah" if k % 2 == 0 else "")
		t.check(ClassGear.fits(loot.items[item["item"]], HEN), "başkasının silahı düştü: " + item["item"])
		if loot.items[item["item"]].get("sinif", "") == HEN:
			seen[item["item"]] = true
	t.check(seen.size() == 10, "on silahın hepsi düşebilmeli: %s" % str(seen.keys()))
	loot.class_id = ""
	for k in 300:
		t.check(not loot.items[loot.make_item("nadir", 27, "silah")["item"]].has("sinif"), "Kurye'ye Tavuk'un silahı düşmemeli")
	bag.bag.assign([{"esya": {"item": "ITM_009", "nadirlik": "siradan", "ekler": [], "tanimli": true}, "x": 0, "y": 0}, {"esya": {"item": "ITM_142", "nadirlik": "siradan", "ekler": [], "tanimli": true}, "x": 1, "y": 0}])
	t.check(not bag.equip(0) and bag.equip(1), "yalnız kendi silahını kuşanır")
	t.check(ClassGear.weapon_id(bag, "WPN_010") == "WPN_011", "eşya silahı değiştirmeli")
	var a: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
	var db: Node = t._db()
	a.defs = db.all("WPN_")
	a.swarm = t._swarm()
	a.give("WPN_010")
	a.wield("WPN_011")
	a.tick(STEP, Vector3.ZERO, true, Vector3.RIGHT)
	t.check(a.levels.size() == 1 and a.shots.size() == 3, "üçlü tüy yelpazesi: %d" % a.shots.size())
	var wide: float = (a.shots[0]["vel"] as Vector3).angle_to(a.shots[2]["vel"])
	t.check(absf(rad_to_deg(wide) - 35.0 * 2.0 / 3.0) < 1.0, "yelpaze açısı: %f" % rad_to_deg(wide))
	bag.equipped.clear()
	ClassGear.start(bag, db.get_data(HEN)["baslangic"])
	t.check(bag.belt.count("can") == 2 and bag.belt.count("mana") == 2 + int(bag.belt_size > 4) and bag.equipped.size() == 1, "başlangıç eşyası: %s" % str(bag.belt))
	db.free()

func test_kayit_gidis_donus() -> void:
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	roster.erase(PATH)
	var old: int = roster.create("Aldric", "CHR_001", PATH)
	roster.create("Thea", HEN, PATH)
	t.check(save.active_class(PATH) == HEN, "seçilen sınıf açılmalı")
	var db: Node = t._db()
	var b: RefCounted = t._book(HEN)
	b.hero.base = db.get_data(HEN)
	b.hero.level = 9
	for id: String in ["SKL_110", "SKL_103", "SKL_122"]:
		b.raise(id, 2)
	b.slots = ["SKL_110", "SKL_103", "", ""]
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag.items = t._loot().items
	bag.equipped["silah"] = {"item": "ITM_142", "nadirlik": "siradan", "ekler": [], "tanimli": true}
	save.write(save.snapshot(b.hero, bag, b, "t"), PATH)
	roster._cache.clear()
	var data: Dictionary = save.read(PATH)
	var again: RefCounted = t._book(HEN)
	var bag2: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag2.items = bag.items
	save.apply(data, again.hero, bag2, again)
	t.check(data["kahraman"]["sinif"] == HEN and again.ranks == b.ranks and again.slots == b.slots and bag2.equipped["silah"]["item"] == "ITM_142", "Tavuk'un kaydı bozuldu: %s" % str(again.ranks))
	roster.select(old, PATH)
	t.check(save.active_class(PATH) == "CHR_001", "Kurye'ye dönülebilmeli")
	# Kurye'nin kitabında Tavuk'un yeteneği tanınmaz, kayıt yine de açılır.
	var courier: RefCounted = t._book()
	save.apply(data, courier.hero, bag2, courier)
	t.check(courier.ranks.is_empty(), "başka sınıfın yeteneği atlanmalı")
	roster.erase(PATH)
	db.free()

func test_agac_uc_sutunlu_dizilir() -> void:
	var skills: Dictionary = t._book(HEN).skills
	var db: Node = t._db()
	var routes: RefCounted = load("res://game/scripts/ui/skill_routes.gd").new(skills, db.get_data(HEN)["agaclar"])
	db.free()
	t.check(routes.node_size >= 72.0, "dokunulacak kadar büyük: %f" % routes.node_size)
	for id: String in routes.spots:
		t.check(Rect2(26 + routes.node_size * 0.5, 60, 856 - routes.node_size, 640).has_point(routes.spots[id]), id + ": durak kâğıdın dışında")
		for other: String in routes.spots:
			if other != id:
				t.check(routes.spots[id].distance_to(routes.spots[other]) > routes.node_size, "%s ile %s üst üste" % [id, other])

func test_kahraman_verisi_ve_modeli() -> void:
	var db: Node = t._db()
	for id: String in db.registry:
		if not id.begins_with("CHR_") or db.registry[id]["status"] != "active":
			continue
		var c: Dictionary = db.get_data(id)
		t.check(c["agaclar"].size() == 3 and db.has_id(c["silah"]) and FileAccess.file_exists("res://assets/models/%s.glb" % c["model"]), id + ": eksik veri")
		var scene: Node3D = (load("res://game/scripts/map/models.gd") as GDScript).instance(c["model"])
		var anim: AnimationPlayer = scene.find_children("*", "AnimationPlayer", true, false)[0]
		var bones: Skeleton3D = scene.find_children("*", "Skeleton3D", true, false)[0]
		for clip: String in ["idle", "run", "attack", "run_attack", "cast", "hit", "die"]:
			t.check(anim.has_animation(clip), "%s: klip yok %s" % [id, clip])
		var body: Dictionary = c.get("govde", {})
		for bone: String in [body.get("isik_kemik", "fener"), body.get("namlu_kemik", "fener")] + body.get("alev", []) + body.get("silah_basi", {}).values().reduce(func(all: Array, one: Variant) -> Array: return all + (one if one is Array else [one]), []):
			t.check(bones.find_bone(bone) >= 0, "%s: kemik yok %s" % [id, bone])
		t.check(bones.get_bone_count() <= 32, id + ": hayali için en çok 32 kemik")
		scene.free()
	db.free()
