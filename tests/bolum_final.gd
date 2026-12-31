extends RefCounted
## Final Notice (GDD 19): altı benzersiz yalnız Hell'de düşer; güçleri gerçekten çalışır, çıkınca ve bölge değişince geri alınır, yazıları ham kalmaz.

const Powers := preload("res://game/scripts/combat/powers.gd")

const ItemText := preload("res://game/scripts/items/item_text.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const IDS := ["ITM_240", "ITM_241", "ITM_242", "ITM_243", "ITM_244", "ITM_245"]

var t: SceneTree ## tests/run.gd
var _keep: RefCounted ## Callable nesneyi yaşatmaz: kahraman burada durur.
var said := {} ## Olay -> kaç kez.

func _data(id: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/items/%s.json" % id))

func _worn(id: String) -> RefCounted:
	var hero: RefCounted = t._hero()
	hero.refresh()
	_keep = hero
	said.clear()
	var p := Powers.new()
	p.rng.seed = 5
	p.stats = hero.stats
	p.vitals = hero.health
	p.swarm = t._swarm()
	p.late.wake_health = hero.refresh
	p.active[_data(id)["etki"]["tur"]] = _data(id)["etki"]
	p.final.did.connect(func(what: String, _at: Vector3, _d: Dictionary) -> void: said[what] = said.get(what, 0) + 1)
	p.swarm.removed.connect(p.on_kill)
	p.late.refresh()
	p.final.refresh()
	return p

func _drop(p: RefCounted) -> void:
	p.active.clear()
	p.late.refresh()
	p.final.refresh()

func _clean(p: RefCounted, who: String) -> void:
	for stat: String in p.stats.brief:
		t.check(is_zero_approx(p.stats.brief[stat]), "%s: %s geri alınmadı (%s)" % [who, stat, p.stats.brief[stat]])
	t.check(p.swarm.decoy == Vector3.INF and p.final.notices.is_empty() and p.final.owed == 0.0 and p.final.back == 0 and p.final.term == 0, who + " izi kaldı")
	for m: Dictionary in p.swarm.mind:
		t.check(not m.has("ihtar") and not m.has("kapi") and not m.has("kapi_kat"), who + " canavarda iz bıraktı")

func test_final_dusme() -> void:
	var l: RefCounted = t._loot()
	l.class_id = "CHR_003"
	var prices: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]
	prices["kumar_oran"] = {"benzersiz": 1.0} # Payı küçük: kural sınansın, şans değil.
	var boss := {"evre_esikleri": [], "tecrube": 1, "sampiyon": true, "benzersiz": true}
	for mode: String in ["normal", "kabus", "cehennem"]:
		Difficulty.now = mode
		var open := mode == "cehennem"
		var here: Array = l.fixed_items("benzersiz")
		for id: String in IDS:
			t.check(here.has(id) == open, "%s %s" % [id, mode])
		var bag: RefCounted = t._inventory(l)
		var seen := {"yer": 0, "boss": 0, "kumar": 0}
		l.level = 58
		for n in 400:
			seen["yer"] += int(IDS.has(l.make_item("benzersiz", 58)["item"]))
			for drop: Dictionary in l.drops(boss, 0.0):
				seen["boss"] += int(drop["tur"] == "esya" and IDS.has(drop["esya"]["item"]))
			for slot: String in ["silah", "yuzuk"]:
				bag.gold = 100000000
				bag.bag.clear()
				seen["kumar"] += int(IDS.has(Trade.gamble(bag, l, slot, prices, 58).get("item", "")))
		for where: String in seen:
			t.check((seen[where] > 0) == open, "%s, %s: %d Final Notice" % [mode, where, seen[where]])
	# Seviyesi yetmeyen yerde Hell'de de düşmez.
	for n in 200:
		t.check(not IDS.has(l.make_item("benzersiz", 40)["item"]), "seviyesinden önce düştü")
	Difficulty.now = "normal"

func test_final_yazi_ve_kayit() -> void:
	var bag: RefCounted = t._inventory(t._loot())
	var slots := {}
	for id: String in IDS:
		var item := {"item": id, "nadirlik": "benzersiz", "ekler": [], "tanimli": false, "seviye": 55}
		item = JSON.parse_string(JSON.stringify(item)) # Kayıttan geri gelen eşya.
		item["seviye"] = int(item["seviye"])
		bag.scrolls = 1
		t.check(bag.add(item) and bag.identify(item), id + " tanımlanamadı")
		var told := ItemText.lines(item, bag)
		t.check(not told.contains("UI_") and not told.contains("{") and told.contains(ItemText._t("UI_FINAL_NOTICE")), "%s ham: %s" % [id, told])
		t.check(ItemText.lore(item) != "" and ItemText.title(item) != id + "_NAME" and Kit.has(id), id + " adı, sözü ya da simgesi yok")
		t.check(bag.equip(bag.bag.size() - 1), id + " kuşanılamadı")
		slots[bag.items[id]["yuva"]] = true
	t.check(slots.size() == 6 and bag.effects().size() == 6, "altı yuva, altı güç: %s" % [bag.effects().keys()])
	Difficulty.now = "kabus" # Kâbus'a taşınan eşya çalışır, orada yalnız düşmez.
	t.check(bag.effects().size() == 6, "Kâbus'ta güçler")
	Difficulty.now = "normal"
	t.check(Trade.sell_price(bag.equipped["zirh"], JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]) > 0, "satılmalı")

func test_final_son_ihtar() -> void:
	var p := _worn("ITM_240")
	p.swarm.spawn("ENM_001", Vector3.ZERO, 0.0)
	p.swarm.spawn("ENM_001", Vector3(3, 0, 0), 0.0)
	p.swarm.hp[0] = 100.0
	p.swarm.mind[0]["tam"] = 100.0
	p.swarm.hp[1] = 1000.0
	p.final.on_blow(0)
	p.swarm.wound(0, 40.0)
	for n in 23:
		p.tick(0.1, Vector3(9, 0, 9), true)
	t.check(is_equal_approx(p.swarm.hp[0], 60.0), "süre dolmadan alınmaz: %.0f" % p.swarm.hp[0])
	for n in 4:
		p.tick(0.1, Vector3(9, 0, 9), true)
	t.check(is_equal_approx(p.swarm.hp[0], 36.0) and said.get("tahsil", 0) == 1, "kaybedilenin %%60'ı: %.0f" % p.swarm.hp[0])
	p.final.on_blow(0) # Yaralayanınki hükümsüz.
	p.vitals.raw = 5.0
	p.swarm.blow = {"kim": p.swarm.mind[0]}
	p.final.on_hurt()
	t.check(p.final.notices.is_empty() and said.get("hukumsuz", 0) == 1, "yaralayanın ihtarı düşer")
	p.final.on_blow(0) # Muhatap ölünce komşuya geçer.
	p.swarm.wound(0, 1000.0)
	p.tick(0.1, Vector3(9, 0, 9), true)
	t.check(said.get("devir", 0) == 1 and p.swarm.mind[0].has("ihtar") and p.swarm.mind[0]["ihtar"]["borc"] <= 100.0, "devir")
	_drop(p)
	_clean(p, "son ihtar")

func test_final_imza() -> void:
	var p := _worn("ITM_241")
	p.vitals.absorb = p.absorb
	p.vitals.armor = 0.0
	p.vitals.setup(100.0)
	p.vitals.damage(50.0, 0.0)
	t.check(is_equal_approx(p.vitals.hp, 80.0) and is_equal_approx(p.final.owed, 30.0), "yaranın %%60'ı bekler: can %.0f, borç %.0f" % [p.vitals.hp, p.final.owed])
	for n in 12:
		p.tick(0.1, Vector3.ZERO, false)
	t.check(is_equal_approx(p.vitals.hp, 65.0) and said.get("imza", 0) == 1, "durunca yarısı: %.0f" % p.vitals.hp)
	p.vitals.damage(50.0, 0.0)
	p.on_kill(Vector3.ZERO, {"can": 5}, false)
	t.check(is_equal_approx(p.final.owed, 22.5), "ölen çeyreğini siler: %.1f" % p.final.owed)
	for n in 52:
		p.tick(0.1, Vector3.ZERO, true)
	t.check(is_equal_approx(p.vitals.hp, 45.0 - 31.5) and said.get("vade", 0) == 1, "vade fazlasıyla: %.1f" % p.vitals.hp)
	p.vitals.damage(40.0, 0.0)
	for n in 52:
		p.tick(0.1, Vector3.ZERO, true)
	t.check(p.vitals.hp <= 0.0, "geçmiş borç öldürebilir")
	p.vitals.setup(100.0)
	p.vitals.damage(50.0, 0.0)
	_drop(p)
	t.check(is_equal_approx(p.vitals.hp, 50.0), "çıkarınca borç silinmez: %.0f" % p.vitals.hp)
	_clean(p, "kaput")

func test_final_adressiz() -> void:
	var p := _worn("ITM_242")
	p.on_dash(Vector3.ZERO, Vector3(5, 0, 0))
	t.check(p.swarm.decoy == Vector3.ZERO and is_equal_approx(p.stats.total("hasar"), 0.8), "eski adres")
	p.tick(0.5, Vector3(5, 0, 0), true)
	p.on_volley(Vector3(5, 0, 0))
	t.check(p.swarm.decoy == Vector3.INF and p.stats.total("hasar") > 0.7, "ilk vuruş yeri belli eder, gücü sürer")
	p.tick(1.6, Vector3(5, 0, 0), true)
	t.check(is_zero_approx(p.stats.total("hasar")), "güç söner")
	p.on_dash(Vector3.ZERO, Vector3(5, 0, 0))
	t.check(p.swarm.decoy == Vector3.INF, "bekleme dolmadan olmaz")
	for n in 7:
		p.tick(1.0, Vector3.ZERO, true)
	p.on_dash(Vector3.ZERO, Vector3(5, 0, 0))
	t.check(p.swarm.decoy != Vector3.INF, "beklemeden sonra yeniden")
	p.clear()
	_clean(p, "yüzük, yeni bölge")
	p.on_dash(Vector3.ZERO, Vector3(5, 0, 0))
	_drop(p)
	_clean(p, "yüzük")

func test_final_uc_kapi() -> void:
	var p := _worn("ITM_243")
	var free := [0]
	p.final.again = func() -> void: free[0] += 1
	p.swarm.spawn("ENM_001", Vector3(2, 0, 0.5), 0.0)
	p.swarm.spawn("ENM_001", Vector3(2, 0, 9), 0.0)
	p.swarm.hp[0] = 5000.0
	var before: float = p.swarm.damage_of(0)
	for n in 2:
		p.on_dash(Vector3.ZERO, Vector3(5, 0, 0))
		p.tick(0.3, Vector3.ZERO, true)
	t.check(is_equal_approx(p.swarm.damage_of(0), before * 1.3) and p.swarm.hp[0] == 5000.0 and free[0] == 0, "iki çalış huysuzlatır: %.2f" % (p.swarm.damage_of(0) / before))
	p.on_dash(Vector3.ZERO, Vector3(5, 0, 0))
	p.tick(0.3, Vector3.ZERO, true)
	p.tick(0.3, Vector3.ZERO, true)
	t.check(p.swarm.hp[0] < 5000.0 and p.swarm.fx[0].has("sersem") and is_equal_approx(p.swarm.damage_of(0), before) and free[0] == 1, "üçüncüde kapı açılır: %.0f" % p.swarm.hp[0])
	t.check(p.swarm.mind[1].get("kapi", 0) == 0, "uzaktakinin kapısı çalınmaz")
	p.swarm.hp[1] = 5000.0
	p.swarm.mind[0]["kapi"] = 2 # Açılan kapı, bir kez çalınmış komşununkini de açar.
	p.swarm.mind[1]["kapi"] = 1
	p.swarm.pos[1] = Vector3(4, 0, 4)
	p.on_dash(Vector3.ZERO, Vector3(5, 0, 0))
	p.tick(0.3, Vector3.ZERO, true)
	p.tick(0.3, Vector3.ZERO, true)
	t.check(p.swarm.hp[1] < 5000.0 and not p.swarm.mind[1].has("kapi"), "komşu kapı da açılır")
	p.on_dash(Vector3.ZERO, Vector3(5, 0, 0))
	_drop(p)
	_clean(p, "çizme")

func test_final_geri_donen() -> void:
	var p := _worn("ITM_244")
	p.swarm.ground = load("res://tests/bolum_yetenek.gd").Yard.new()
	for n in 11:
		p.on_kill(Vector3(1, 0, 1), {"can": 5, "id": "ENM_001"}, false)
	for skip: Dictionary in [{"ganimetsiz": true}, {"sampiyon": true}, {"evre_esikleri": []}]:
		p.on_kill(Vector3.ZERO, skip.merged({"id": "ENM_001", "can": 5}), false)
	p.on_kill(Vector3.ZERO, {"id": "ENM_001", "can": 5}, true)
	p.tick(1.5, Vector3.ZERO, true)
	t.check(p.swarm.count() == 0 and p.final.back == 11, "yavru, şampiyon, boss ve düşen sayılmaz: %d" % p.final.back)
	p.on_kill(Vector3(1, 0, 1), {"can": 5, "id": "ENM_001"}, false)
	p.tick(1.5, Vector3.ZERO, true)
	p.tick(0.1, Vector3.ZERO, true)
	t.check(p.swarm.count() == 1 and p.swarm.champion[0] == 1 and p.swarm.mind[0].has("iade"), "on ikinci şampiyon döner")
	for n in 12:
		p.on_kill(Vector3(1, 0, 1), {"can": 5, "id": "ENM_001"}, false)
	p.clear() # Yeni bölge: yoldaki iade gelmez.
	p.tick(2.0, Vector3.ZERO, true)
	p.tick(0.1, Vector3.ZERO, true)
	t.check(p.swarm.count() == 1 and p.final.back == 0, "bölge değişince iade düşer")
	_drop(p)
	_clean(p, "muska")

func test_final_son_sefer() -> void:
	var p := _worn("ITM_245")
	p.final.on_struck(Vector3.ZERO)
	t.check(p.final.term == 3, "yeni takılan hemen başlamaz")
	p.tick(6.1, Vector3.ZERO, true)
	t.check(p.final.term == 0 and is_zero_approx(p.stats.total("hasar")), "bekleme cezasız")
	p.final.on_struck(Vector3.ZERO)
	t.check(is_equal_approx(p.stats.total("hasar"), 0.6) and is_equal_approx(p.stats.total("hiz"), 0.15), "sefer")
	p.tick(12.1, Vector3.ZERO, true)
	p.final.on_struck(Vector3.ZERO)
	t.check(p.final.term == 2 and is_equal_approx(p.stats.total("hasar"), -0.35) and is_zero_approx(p.stats.total("hiz")), "gecikme: %.2f" % p.stats.total("hasar"))
	p.tick(6.1, Vector3.ZERO, true)
	_clean(p, "kep, süre sonu")
	p.final.on_struck(Vector3.ZERO)
	p.clear()
	_clean(p, "kep, yeni bölge")
	p.final.on_struck(Vector3.ZERO)
	_drop(p)
	_clean(p, "kep")

## Aynı sınıftaki iki damga: kara mumlu baş ötekinden ayrıdır.
func test_final_damga() -> void:
	var stamp: RefCounted = load("res://game/scripts/player/stamp_head.gd").new()
	var bones := Skeleton3D.new()
	bones.add_bone("el")
	bones.add_bone("bas")
	bones.set_bone_parent(1, 0)
	stamp.show(bones, 1, true)
	var red: Mesh = (bones.get_child(0).get_child(0) as MeshInstance3D).mesh
	stamp.show(bones, 1, true, true)
	var black: Mesh = (bones.get_child(0).get_child(0) as MeshInstance3D).mesh
	t.check(bones.get_child_count() == 1 and red != black and black.get_surface_count() == 1, "kara damga")
	bones.free()
