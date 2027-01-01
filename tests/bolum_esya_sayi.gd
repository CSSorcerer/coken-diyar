extends RefCounted
## Eşyanın yazdığı ile verdiği (0.25.6): baştan sona testte uyuşmayanlar.

const ItemText := preload("res://game/scripts/items/item_text.gd")
const Powers := preload("res://game/scripts/combat/powers.gd")

var t: SceneTree

func _item(id: String, rank := "set") -> Dictionary:
	return {"item": id, "nadirlik": rank, "ekler": [], "tanimli": true}

func _bag() -> RefCounted:
	var db: Node = t._db()
	var bag: RefCounted = t._inventory(t._loot())
	bag.sets = db.all("SET_")
	db.free()
	return bag

func test_ayni_yuzuk_iki_parca_sayilmaz() -> void:
	var bag := _bag()
	bag.equipped = {"yuzuk1": _item("ITM_199"), "yuzuk2": _item("ITM_199")}
	t.check(bag.worn_pieces("SET_006") == 1, "iki aynı yüzük %d parça" % bag.worn_pieces("SET_006"))
	bag.equipped.merge({"baslik": _item("ITM_196"), "zirh": _item("ITM_197")})
	t.check(bag.worn_pieces("SET_006") == 3 and not bag.effects().has("koli_yagmuru"), "yan elsiz dört parça gücü")
	bag.equipped["yan_el"] = _item("ITM_198")
	t.check(bag.worn_pieces("SET_006") == 4 and bag.effects().has("koli_yagmuru"), "dört ayrı parça gücü vermeli")

func test_biriken_gucun_kuvvetlisi_gecer() -> void:
	var bag := _bag()
	bag.equipped["eldiven"] = _item("ITM_124", "benzersiz")
	var alone: Dictionary = bag.effects()["hasat"]
	for id: String in bag.sets["SET_005"]["parcalar"]:
		var slot: String = bag.items[id]["yuva"]
		if slot != "eldiven":
			bag.equipped[slot + "1" if slot == "yuzuk" else slot] = _item(id)
	var both: Dictionary = bag.effects()["hasat"]
	if bag.worn_pieces("SET_005") >= 3:
		t.check(float(both["basamak"]) * both["en_cok"] > float(alone["basamak"]) * alone["en_cok"], "set gücü zayıf eldivenin altında kaldı: %s" % both)
	else:
		t.check(bag._weight({"tur": "hasat", "basamak": 0.05, "en_cok": 12}) > bag._weight({"tur": "hasat", "basamak": 0.04, "en_cok": 10}), "biriken güç tartılmıyor")

func test_tas_esyayi_habersiz_kapatmaz() -> void:
	var bag := _bag()
	var hero: RefCounted = t._hero()
	hero.level = 5
	bag.wearer = hero
	var staff := _item("ITM_009", "siradan")
	staff["yuvalar"] = [""]
	t.check(bag.usable(staff) and bag.locks_out(staff, "ITM_111") and not bag.locks_out(staff, "ITM_082"), "22. seviye isteyen rün 5. seviyede uyarmalı")
	t.check(ItemText.lines(_item("ITM_111", "run"), bag).contains("%s %d" % [ItemText._t("UI_NEEDS_LEVEL"), bag.gem_level("ITM_111")]), "rünün yazısında şart yok: " + ItemText.lines(_item("ITM_111", "run"), bag))
	hero.level = 40
	t.check(not bag.locks_out(staff, "ITM_111"), "seviyesi yetene takılır")

func test_koli_eki_yalniz_kuryeye_duser() -> void:
	var loot: RefCounted = t._loot()
	for who: String in ["CHR_001", "CHR_003"]:
		loot.class_id = who
		var seen := 0
		for n in 1500:
			for rolled: Array in loot.roll_affixes("kemer", "nadir", 40):
				seen += int(loot.affixes[rolled[0]]["stat"] == "koli_hasar")
		t.check((seen > 0) == (who == "CHR_001"), "%s'e %d koli eki düştü" % [who, seen])

func test_yazidaki_kusurlu_yuzde() -> void:
	t.check(ItemText.effect_line({"tur": "kara_zarf", "her": 8, "basamak": 0.05, "can": 0.025, "en_cok": 8}).contains("2.5%"), "%2,5 yuvarlandı")

func test_kiyas_guc_vermeyeni_saymaz() -> void:
	var bag := _bag()
	var hero: RefCounted = t._hero()
	hero.level = 1
	bag.wearer = hero
	var worn := _item("ITM_121", "benzersiz")
	t.check(not bag.usable(worn), "sınama kurulamadı")
	for row: Dictionary in ItemText.compare(_item("ITM_011", "siradan"), worn, bag):
		t.check(row["iyi"], "güç vermeyen eşyaya göre kayıp yazdı: " + row["yazi"])

func test_zincir_yazdigi_kadar_sicrar() -> void:
	for alive: bool in [true, false]:
		var s: RefCounted = (load("res://tests/bolum_yetenek.gd") as GDScript).Yard.new()
		var swarm: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
		swarm.defs = {"KUKLA": {"id": "KUKLA", "can": 10, "hiz": 0.0, "hasar": 0.0, "tecrube": 1}}
		swarm.ground = s
		for k in 6:
			if k > 0 or alive:
				swarm.spawn("KUKLA", Vector3(k * 1.0, 0, 0), 0.0)
				swarm.hp[-1] = 1000.0
		var p := Powers.new()
		p.swarm = swarm
		p.active = {"zincir": {"tur": "zincir", "menzil": 9.0, "adet": 2, "sans": 1.0, "oran": 0.5}}
		p._chain(Vector3.ZERO, 10.0)
		var hurt: int = range(swarm.count()).filter(func(i: int) -> bool: return swarm.hp[i] < 1000.0).size()
		t.check(hurt == 2, "vurulan %s: %d sıçradı" % ["yaşarken" if alive else "ölünce", hurt])
