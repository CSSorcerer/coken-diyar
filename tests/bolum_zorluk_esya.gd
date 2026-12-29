extends RefCounted
## T-F15 eşyaları (GDD 17): on iki benzersizin gücü gerçekten çalışır, altı setin her basamağı işler, yazısı ve simgesi vardır, kimin olduğuna göre düşer.

const Powers := preload("res://game/scripts/combat/powers.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Loot := preload("res://game/scripts/items/loot.gd")

var t: SceneTree ## tests/run.gd
var _keep: RefCounted ## Callable nesneyi yaşatmaz: kahraman burada durur.

class World: ## Yanan tek ışık `lit` ise yakındadır.
	var lit := false
	func light_near(_at: Vector3, _reach: float) -> Dictionary: return {"yer": Vector3.ZERO} if lit else {}

func _data(id: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/%s/%s.json" % ["sets" if id.begins_with("SET") else "items", id]))

## Verilen eşyaların gücünü taşıyan kahraman.
func _worn(effects: Array) -> RefCounted:
	var hero: RefCounted = t._hero()
	hero.refresh()
	_keep = hero
	var p := Powers.new()
	p.rng.seed = 5
	p.stats = hero.stats
	p.vitals = hero.health
	p.swarm = t._swarm()
	p.swarm.world = World.new()
	for e: Dictionary in effects:
		p.active[e["tur"]] = e
	p.late.wake_health = hero.refresh
	p.late.refresh()
	return p

func _bag(ids: Array, ilvl := 30, class_id := "") -> RefCounted:
	var inv: RefCounted = t._inventory(t._loot())
	inv.class_id = class_id
	for file: String in DirAccess.get_files_at("res://data/sets"):
		inv.sets[file.get_basename()] = _data(file.get_basename())
	for id: String in ids:
		var item := {"item": id, "nadirlik": "set" if inv.items[id].has("set") else "benzersiz", "ekler": [], "tanimli": true, "seviye": ilvl}
		inv.equipped[inv.slot_for(item)] = item
	return inv

func test_esya15_kayit_ve_yazi() -> void:
	var inv := _bag([])
	var uniques := 0
	for n in range(181, 216):
		var id := "ITM_%d" % n
		var item := {"item": id, "nadirlik": "set" if n > 192 else "benzersiz", "ekler": [], "tanimli": true, "seviye": 30}
		uniques += int(not inv.items[id].has("set"))
		t.check(Kit.has(id), id + " simgesi yok")
		t.check(ItemText.lore(item) != "", id + " hikâyesi yok")
		var told := ItemText.lines(item, inv)
		t.check(not told.contains("UI_") and not told.contains("{"), "%s bilgi kutusu ham kaldı: %s" % [id, told])
	t.check(uniques == 12, "benzersiz sayısı %d" % uniques)
	for n in range(5, 11):
		var data := _data("SET_%03d" % n)
		t.check(data["etki"].size() == 1 and data["parcalar"].size() == (3 if n == 5 else 4), "SET_%03d" % n)
		for id: String in data["parcalar"]:
			t.check(inv.items[id]["set"] == data["id"], id + " setini bilmiyor")

func test_esya15_set_basamaklari() -> void:
	for n in range(5, 11):
		var data := _data("SET_%03d" % n)
		var parts: Array = data["parcalar"]
		for worn in range(1, parts.size() + 1):
			var inv := _bag(parts.slice(0, worn))
			var expect := {}
			for id: String in parts.slice(0, worn):
				inv._sum(expect, inv.stats_of(inv.equipped[inv.items[id]["yuva"] + ("1" if inv.items[id]["yuva"] == "yuzuk" else "")]))
			for need: String in data["bonus"]:
				if worn >= int(need):
					inv._sum(expect, data["bonus"][need])
			var got: Dictionary = inv.totals()
			for stat: String in expect:
				t.check(is_equal_approx(expect[stat], got.get(stat, 0.0)), "%s %d parça %s: %s / %s" % [data["id"], worn, stat, got.get(stat), expect[stat]])
			t.check(inv.effects().is_empty() == (worn < parts.size()), "%s %d parça gücü" % [data["id"], worn])

func test_esya15_kime_duser() -> void:
	var l: RefCounted = t._loot()
	l.class_id = "CHR_001"
	var mine: Array = l.fixed_items("set")
	t.check(mine.has("ITM_193") and not mine.has("ITM_200") and not mine.has("ITM_201"), "Kurye'ye Tavuk seti düşmemeli")
	l.class_id = "CHR_002"
	t.check(l.fixed_items("set").has("ITM_201") and l.fixed_items("set").has("ITM_200") and not l.fixed_items("set").has("ITM_205"), "Tavuk'un seti")
	for who: String in ["CHR_001", "CHR_003"]: # Damga her sınıfındır.
		l.class_id = who
		t.check(l.fixed_items("benzersiz").has("ITM_189"), who + " damgayı bulmalı")
	# Normal'in en derin düşüşü kahraman setine varmaz.
	l.class_id = "CHR_002"
	for n in 400:
		t.check(not _data(l.make_item("set", 30)["item"]).has("kahraman"), "kahraman seti Normal'de düştü")
	var found := 0
	for n in 400:
		found += int(_data(l.make_item("set", 40)["item"]).has("kahraman"))
	t.check(found > 20, "Kâbus'ta kahraman seti: %d / 400" % found)

func test_esya15_fisilti() -> void:
	var p := _worn([_data("ITM_181")["etki"]])
	var said := [0]
	p.late.whispered.connect(func(_a: Vector3, n: int) -> void:
		said[0] += 1
		t.check(TranslationServer.translate("UI_WHISPER_%d" % n) != "UI_WHISPER_%d" % n, "fısıltı %d" % n))
	p.vitals.mana = 0.0
	for n in 100:
		p.on_kill(Vector3.ZERO, {"can": 5}, false)
	t.check(said[0] > 12 and said[0] < 40 and p.vitals.mana > 0.0, "fısıltı %d, mana %.0f" % [said[0], p.vitals.mana])

func test_esya15_yer_ve_isik() -> void:
	var p := _worn([_data("ITM_182")["etki"], _data("ITM_183")["etki"], _data("ITM_185")["etki"]])
	t.check(p.stats.total("mektup_sonmez") > 0.0 and p.stats.total("gorus") > 0.5, "okur ve yirmi dört")
	p.tick(0.3, Vector3.ZERO, true)
	t.check(p.stats.total("hiz") == 0.0 and is_equal_approx(p.stats.total("hasar"), 0.18), "ışıksız: yalnız yirmi dördüncü lamba")
	p.swarm.world.lit = true
	p.swarm.clouds.append({"pos": Vector3.ZERO, "yari": 2.0})
	p.tick(0.3, Vector3.ZERO, true)
	t.check(is_equal_approx(p.stats.total("hiz"), 0.3) and is_equal_approx(p.stats.total("hasar"), 0.18), "sporda hız, ışıkta okur: %s" % p.stats.brief)
	p.active.clear() # Çıkarınca ödünç geri verilir.
	p.late.refresh()
	p.tick(0.3, Vector3.ZERO, true)
	for stat: String in p.stats.brief:
		t.check(is_zero_approx(p.stats.brief[stat]), "%s geri alınmadı" % stat)

func test_esya15_darbe_gucleri() -> void:
	var p := _worn([_data("ITM_186")["etki"], _data("ITM_189")["etki"]])
	p.swarm.spawn("ENM_001", Vector3.ZERO, 0.0)
	t.check(is_equal_approx(p.scale({"sira": 9}, 0), 3.0) and is_equal_approx(p.scale({"sira": 8}, 0), 1.0), "onuncu vuruş")
	p.swarm.Harm.afflict(p.swarm, 0, "isaret", 0.2, 4.0)
	t.check(is_equal_approx(p.scale({"sira": 1}, 0), 1.5), "on üçüncü emir işaretliye")
	var w: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/weapons/WPN_018.json"))
	t.check(w["etki"].has("isaret") and w["tur"] == "savurma", "damga işaretler")

func test_esya15_corba_duduk_heybe() -> void:
	var p := _worn([_data("ITM_187")["etki"], _data("ITM_188")["etki"]])
	t.check(p.stats.total("ayaz_yok") > 0.0, "çorba")
	var b: RefCounted = t._book("CHR_003")
	var id := ""
	for one: String in b.skills:
		if b.skills[one].get("davranis", "") == "nova":
			id = one
	var before: float = b.reach(id)
	b.stats.brief["nara"] = 0.35
	t.check(is_equal_approx(b.reach(id), before * 1.35), "düdük: %.2f -> %.2f" % [before, b.reach(id)])
	t.check(int(_data("ITM_184")["etki"]["adet"]) == 1, "heybe bir göz ekler (war.gd: refresh)")

func test_esya15_su_ve_saat() -> void:
	var p := _worn([_data("ITM_190")["etki"], _data("ITM_191")["etki"]])
	for n in 2:
		p.swarm.shots.append({"pos": Vector3(2, 0.8, 0.1), "dir": Vector3.LEFT, "speed": 6.0, "damage": 5.0, "left": 1.0})
	p.tick(0.016, Vector3.ZERO, true)
	t.check(absf(p.swarm.shots[0]["dir"].x) < 0.01 and p.swarm.shots[1]["dir"] == Vector3.LEFT, "su perdesi tek mermi iter")
	var hit: float = 0.0
	p.swarm.shots.pop_back()
	for n in 60:
		hit = maxf(hit, p.swarm.Brain.move_shots(p.swarm, 1.0 / 60.0, Vector3.ZERO))
	t.check(hit == 0.0, "itilen mermi vurmaz")
	var cool := {"X": 9.0}
	p.late.on_cast(cool, "X")
	t.check(cool["X"] == 9.0, "çeyrek dolmadan bekleme sürer")
	for n in 16:
		p.tick(1.0, Vector3.ZERO, true)
	p.late.on_cast(cool, "X")
	t.check(cool["X"] == 0.0 and not p.late.ready_skill, "çeyrek kala beklemeyi siler, sonra yeniden dolar")

func test_esya15_kara_zarf() -> void:
	var p := _worn([_data("ITM_192")["etki"]])
	var full: float = p.vitals.max_hp
	for n in 8 * 20:
		p.on_kill(Vector3.ZERO, {"can": 5}, false)
	t.check(p.late.steps == 8 and is_equal_approx(p.stats.total("hasar"), 0.4) and p.vitals.max_hp < full * 0.85, "zarf: %d, %.2f, can %.0f / %.0f" % [p.late.steps, p.stats.total("hasar"), p.vitals.max_hp, full])
	p.clear()
	t.check(is_zero_approx(p.stats.total("hasar")) and is_equal_approx(p.vitals.max_hp, full), "yeni bölgede baştan")

## Yüzük ile Ayarcı Çırağı birlikte: daha sık çalan saat geçerlidir.
func test_esya15_iki_saat() -> void:
	var inv := _bag(["ITM_191", "ITM_212", "ITM_213", "ITM_214", "ITM_215"], 34, "CHR_005")
	t.check(inv.worn_pieces("SET_010") == 4 and int(inv.effects()["ceyrek_kala"]["her"]) == 9, "sık olan saat: %s" % inv.effects())

## Damga çekicinin başı: tek yüzey (tek çizim), kuşanınca kurulur, çıkarınca gizlenir.
func test_esya15_damga_basi() -> void:
	var stamp: RefCounted = load("res://game/scripts/player/stamp_head.gd").new()
	var bones := Skeleton3D.new()
	bones.add_bone("el")
	bones.add_bone("bas")
	bones.set_bone_parent(1, 0)
	stamp.show(bones, 1, false)
	t.check(bones.get_child_count() == 0, "kuşanmadan kuruldu")
	stamp.show(bones, 1, true)
	var held: Node3D = bones.get_child(0)
	t.check(held.visible and (held.get_child(0) as MeshInstance3D).mesh.get_surface_count() == 1, "damga başı tek yüzey olmalı")
	stamp.show(bones, 1, false)
	t.check(not held.visible, "çıkarınca gizlenmeli")
	bones.free()
