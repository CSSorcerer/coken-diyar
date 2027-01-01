extends SceneTree
## godot --headless --script tests/run.gd  — her test_ fonksiyonu çalışır. Sonuna `-- 1/3` yazılırsa yalnız o pay koşar (tests/hizli.sh üçünü yan yana koşturur).

var fails := 0

func _init() -> void:
	var share := Vector2i(1, 1)
	for word in OS.get_cmdline_user_args():
		if word.contains("/"):
			share = Vector2i(int(word.get_slice("/", 0)), int(word.get_slice("/", 1)))
	var turn := 0
	for m in get_method_list():
		if str(m.name).begins_with("test_"):
			turn += 1
			if turn % share.y != share.x - 1:
				continue
			var before := fails
			call(m.name)
			print(("OK   " if fails == before else "HATA ") + str(m.name))
	# Bölüm sınamaları: tests/bolum_*.gd (`t`: bu betik). Topluca koşan (`run`) da, tek tek sayılan (`test_*`) da olur.
	for file in DirAccess.get_files_at("res://tests"):
		if file.begins_with("bolum_") and file.ends_with(".gd"):
			turn += 1
			if turn % share.y != share.x - 1:
				continue
			var part: Object = (load("res://tests/" + file) as GDScript).new()
			if part.has_method("run"):
				part.run(self)
				continue
			part.t = self
			for m in part.get_method_list():
				if str(m.name).begins_with("test_"):
					var before := fails
					part.call(m.name)
					print(("OK   " if fails == before else "HATA ") + str(m.name))
	print("SONUC: %d hata" % fails)
	quit(1 if fails > 0 else 0)

func check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		print("  - " + msg)

func _db() -> Node:
	var db: Node = load("res://game/scripts/core/db.gd").new()
	db.reload()
	return db

func test_kimlikler_yuklenir() -> void:
	var db := _db()
	for id in db.registry:
		if db.registry[id]["status"] == "active":
			check(db.has_id(id), id + " yüklenemedi")
	db.free()

func test_kurye_verisi() -> void:
	var db := _db()
	check(db.get_data("CHR_001").get("can", 0) > 0, "CHR_001 canı yok")
	db.free()

func _player() -> Node:
	var db := _db()
	var p: Node = load("res://game/scripts/player/player.gd").new()
	p.setup(db.get_data("CHR_001"), 100.0)
	db.free()
	return p

func test_yurume_hizi() -> void:
	var p := _player()
	for i in 60:
		p.step(1.0 / 60.0, Vector2.RIGHT, false)
	check(absf(p.position.x - p.speed) < 0.01, "1 sn'de gidilen yol hıza eşit değil: %f" % p.position.x)
	p.free()

func test_atilma_mesafesi_ve_bekleme() -> void:
	var p := _player()
	p.step(1.0 / 60.0, Vector2.ZERO, true)
	for i in 30:
		p.step(1.0 / 60.0, Vector2.ZERO, false)
	check(absf(p.position.z - p.dash_distance) < 0.01, "atılma mesafesi yanlış: %f" % p.position.z)
	var z: float = p.position.z
	p.step(1.0 / 60.0, Vector2.ZERO, true)
	check(not p.is_dashing() and p.position.z == z, "bekleme dolmadan atıldı")
	p.step(p.dash_cooldown, Vector2.ZERO, false)
	p.step(1.0 / 60.0, Vector2.ZERO, true)
	check(p.is_dashing(), "bekleme dolunca atılmadı")
	p.free()

func test_zemin_disina_cikilmaz() -> void:
	var p := _player()
	p.half_extent = 2.0
	p.step(5.0, Vector2.LEFT, false)
	check(p.position.x == -2.0, "zemin dışına çıkıldı")
	p.free()

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")

func _karo_cfg() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["karo"]

func _solid(g: RefCounted) -> Array[int]:
	var out: Array[int] = []
	for i in g.state.size():
		if g.state[i] == TileGrid.SAGLAM:
			out.append(i)
	return out

func test_cokmede_zemin_tek_parca() -> void:
	var db := _db()
	var cfg := _karo_cfg()
	var rooms: Array = db.get_data("MAP_001")["odalar"]
	var collapses := 0
	var steps := 0
	var broken := 0
	var over := 0
	var no_warning := 0
	while collapses < 1000 and steps < 100000:
		var g := TileGrid.new()
		g.setup(db.get_data(rooms[steps / 500 % rooms.size()])["izgara"], cfg, steps + 1)
		for n in 500:
			steps += 1
			var solid := _solid(g)
			if g.rng.randf() < 0.3 and not g.try_collapse(solid[g.rng.randi() % solid.size()]).is_empty():
				collapses += 1
			var before: PackedByteArray = g.state.duplicate()
			g.tick(g.rng.randf_range(0.02, 1.0))
			for i in g.state.size():
				if before[i] == TileGrid.SAGLAM and g.state[i] != TileGrid.SAGLAM:
					no_warning += 1
			if not g.is_connected_without([]):
				broken += 1
			if g.active.size() > int(g.floor_count * cfg["en_cok_yok_orani"]):
				over += 1
	check(collapses >= 1000, "yeterince çökme olmadı: %d" % collapses)
	check(broken == 0, "zemin %d kez parçalandı" % broken)
	check(over == 0, "oran sınırı %d kez aşıldı" % over)
	check(no_warning == 0, "uyarısız çökme: %d" % no_warning)
	db.free()

func test_karo_uyarir_duser_geri_gelir() -> void:
	var db := _db()
	var cfg := _karo_cfg()
	var g := TileGrid.new()
	g.setup(db.get_data("ROM_001")["izgara"], cfg, 7)
	var group: Array[int] = g.try_collapse(70)
	check(group.size() >= cfg["grup"][0] and group.size() <= cfg["grup"][1], "grup boyu: %d" % group.size())
	for expected: int in [TileGrid.UYARI, TileGrid.DUSUYOR, TileGrid.YOK, TileGrid.INIYOR]:
		check(g.state[group[0]] == expected, "beklenen durum %d, gelen %d" % [expected, g.state[group[0]]])
		g.tick(g.time_left[group[0]] + 0.001)
	for n in 100:
		g.tick(1.0)
	check(g.active.is_empty() and _solid(g).size() == g.floor_count, "karolar geri gelmedi")
	db.free()

func test_sutun_engeller() -> void:
	var p := _player()
	p.is_blocked = func(pos: Vector3) -> bool: return pos.x > 1.0
	for i in 60:
		p.step(1.0 / 60.0, Vector2.RIGHT, false)
	check(p.position.x <= 1.0, "sütunun içinden geçildi")
	p.free()

class FakeGround:
	## x > 3 boşluk.
	func is_walkable(pos: Vector3) -> bool:
		return pos.x <= 3.0
	func is_solid(pos: Vector3) -> bool:
		return is_walkable(pos)
	func nearest_safe(pos: Vector3) -> Vector3:
		return pos

func test_dusunce_can_gider_geri_donulur() -> void:
	var p := _player()
	p.ground = FakeGround.new()
	p.fall_ratio = 0.2
	p.fall_invuln = 1.5
	for i in 60:
		p.step(1.0 / 60.0, Vector2.RIGHT, false)
		if p.health.hp < p.health.max_hp:
			break
	check(p.health.hp == p.health.max_hp * 0.8, "düşme hasarı yanlış: %f" % p.health.hp)
	check(p.position.x <= 3.0 and p.position.x > 2.5, "güvenli yere dönülmedi: %f" % p.position.x)
	p.health.damage(10.0, 0.5)
	check(p.health.hp == p.health.max_hp * 0.8, "dokunulmazken hasar alındı")
	p.free()

func test_atilma_boslugu_asar() -> void:
	var p := _player()
	p.ground = FakeGround.new()
	p.fall_ratio = 0.2
	p.position.x = 2.9
	p.step(0.05, Vector2.RIGHT, true)
	check(p.position.x > 3.0 and p.health.hp == p.health.max_hp, "atılırken düşüldü")
	p.free()

func test_olum_sinyali() -> void:
	var h: RefCounted = load("res://game/scripts/player/health.gd").new()
	h.setup(10.0)
	var dead := [0]
	h.died.connect(func() -> void: dead[0] += 1)
	h.damage(30.0, 0.0)
	h.damage(30.0, 0.0)
	check(h.hp == 0.0 and dead[0] == 1, "ölüm bir kez bildirilmeli")

func _swarm() -> RefCounted:
	var db := _db()
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = {"ENM_001": db.get_data("ENM_001")}
	s.ground = SwarmGround.new()
	db.free()
	return s

class SwarmGround:
	## x > 3 boşluk.
	func is_walkable(pos: Vector3) -> bool:
		return pos.x <= 3.0
	func is_blocked(_pos: Vector3) -> bool:
		return false
	func spawn_point(_rng: RandomNumberGenerator, _from: Vector3, _d: float) -> Vector3:
		return Vector3(-5, 0, 0)

func test_dusman_yaklasir_ve_vurur() -> void:
	var s := _swarm()
	s.spawn("ENM_001", Vector3(-3, 0, 0), 0.0)
	var hit := 0.0
	for i in 120:
		hit = maxf(hit, s.tick(1.0 / 60.0, Vector3.ZERO, 0.0))
	check(hit == 8.0, "temas hasarı: %f" % hit)

func test_dusman_bosluga_duser() -> void:
	var s := _swarm()
	var fallen := [0]
	s.removed.connect(func(_p: Vector3, _d: Dictionary, fell: bool) -> void: fallen[0] += int(fell))
	for i in 5:
		s.spawn("ENM_001", Vector3(2.8, 0, i * 2.0), 0.0)
	for i in 120:
		s.tick(1.0 / 60.0, Vector3(10, 0, 4), 0.0)
	check(fallen[0] == 5 and s.count() == 0, "düşen: %d kalan: %d" % [fallen[0], s.count()])

func test_obek_uyur_ve_uyanir() -> void:
	var s := _swarm()
	s.spawn("ENM_001", Vector3(-15, 0, 0), 0.0, 0)
	s.spawn("ENM_001", Vector3(-16, 0, 0), 0.0, 0)
	for i in 60:
		s.tick(1.0 / 60.0, Vector3.ZERO, 0.0)
	check(s.awake[0] == 0 and s.pos[0].x < -14.0, "uzaktaki öbek uyandı")
	s.hit(0, 1.0)
	check(s.awake[0] == 1 and s.awake[1] == 1, "vurulan öbek uyanmadı")
	s.tick(1.0 / 60.0, Vector3(20, 0, 0), 0.0)
	check(s.awake[0] == 0, "uzaklaşınca bırakmadı")

func test_sampiyon_ve_yerlesim() -> void:
	var s := _swarm()
	s.spawn("ENM_001", Vector3(-3, 0, 0), 0.0, -1, true)
	check(s.hp[0] == 30.0, "şampiyon canı: %f" % s.hp[0])
	var xp := [0.0]
	s.removed.connect(func(_p: Vector3, d: Dictionary, _f: bool) -> void: xp[0] = d["tecrube"])
	s.traits[0].clear() # Rastgele gelen "bölünen" ödülü parçalarına bırakır (K-31, bolum_karar.gd).
	s.hit(0, 100.0)
	check(xp[0] == 3.0 and s.defs["ENM_001"]["tecrube"] == 1.0, "şampiyon tecrübesi: %f" % xp[0])
	s.populate({"sayi": 7, "boyut": [3, 8], "sampiyon_sans": 0.0, "en_az_uzaklik": 8}, ["ENM_001"], Vector3.ZERO)
	check(s.count() >= 21 and s.count() <= 56, "öbek sayısı: %d" % s.count())
	for i in 150:
		s.spawn("ENM_001", Vector3(-5, 0, 0), 0.0)
	var start := Time.get_ticks_usec()
	for i in 60:
		s.tick(1.0 / 60.0, Vector3(0, 0, 2), 0.0)
	print("  150 canavar, kare başı %.2f ms" % ((Time.get_ticks_usec() - start) / 60000.0))

func _arsenal(s: RefCounted) -> RefCounted:
	var db := _db()
	var a: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
	a.defs = {"WPN_001": db.get_data("WPN_001")}
	a.swarm = s
	a.give("WPN_001")
	db.free()
	return a

func test_hasar_formulu() -> void:
	var st: RefCounted = load("res://game/scripts/player/stats.gd").new()
	st.add("hasar", 0.15)
	st.add("hasar", 0.15)
	check(is_equal_approx(st.value("hasar", 10.0), 13.0), "artışlar toplanıp bir kez çarpılmalı")
	st.add("bekleme", -2.0)
	check(is_equal_approx(st.value("bekleme", 1.0), 0.4), "bekleme en az %40")

func test_silah_seviyesi() -> void:
	var a := _arsenal(_swarm())
	for i in 10:
		a.give("WPN_001")
	var w: Dictionary = a.weapon("WPN_001")
	check(a.levels["WPN_001"] == 5 and w["hasar"] == 18 and w["adet"] == 3, "seviye 5: %s" % str(w))

func test_asa_dusmani_oldurur() -> void:
	var s := _swarm()
	var a := _arsenal(s)
	var deaths := [0]
	s.removed.connect(func(_p: Vector3, _d: Dictionary, fell: bool) -> void: deaths[0] += int(not fell))
	s.spawn("ENM_001", Vector3(-6, 0, 0), 0.0)
	for i in 120:
		a.tick(1.0 / 60.0, Vector3.ZERO)
	check(deaths[0] == 1 and s.count() == 0, "düşman ölmedi")
	s.spawn("ENM_001", Vector3(-20, 0, 0), 0.0)
	a.tick(1.0, Vector3.ZERO)
	check(a.shots.is_empty(), "menzil dışına ateş edildi")

func _hero() -> RefCounted:
	var db := _db()
	var h: RefCounted = load("res://game/scripts/core/hero.gd").new()
	var vitals: RefCounted = load("res://game/scripts/player/health.gd").new()
	vitals.setup(100.0)
	vitals.setup_mana(50.0, 2.0)
	var sheet: RefCounted = load("res://game/scripts/player/stats.gd").new()
	h.setup(db.get_data("CHR_001"), db.read_json("res://data/denge.json"), sheet, vitals)
	db.free()
	return h

func test_seviye_atlama() -> void:
	var h := _hero()
	h.gain(7.0)
	check(h.level == 1 and h.points == 0, "erken seviye")
	h.health.hp = 10.0
	h.gain(1.0)
	check(h.level == 2 and h.points == 5 and h.skill_points == 1, "seviye %d puan %d" % [h.level, h.points])
	check(h.health.hp == h.health.max_hp, "seviye atlayınca can dolmalı")
	h.gain(100000.0)
	check(h.level == h.max_level and h.xp == 0.0, "seviye sınırı")

func test_nitelik_gucu_degistirir() -> void:
	var h := _hero()
	check(not h.spend("canlilik"), "puansız harcandı")
	h.points = 4
	for a: String in ["guc", "ceviklik", "canlilik", "enerji"]:
		h.spend(a)
	check(is_equal_approx(h.stats.value("hasar", 100.0), 103.0), "çeviklik")
	check(is_equal_approx(h.health.max_hp, 105.0) and is_equal_approx(h.health.hp, 105.0), "canlılık: %f" % h.health.max_hp)
	check(is_equal_approx(h.health.max_mana, 52.5), "enerji")
	h.health.damage(8.0, 0.0)
	check(is_equal_approx(h.health.hp, 98.0), "savunma: %f" % h.health.hp)

func test_harita_tek_parca_ve_tekrarlanir() -> void:
	var db := _db()
	var builder: GDScript = load("res://game/scripts/map/map_builder.gd")
	var map: Dictionary = db.get_data("MAP_001")
	var rooms := {}
	for id: String in map["odalar"]:
		rooms[id] = db.get_data(id)["izgara"]
	var cfg := _karo_cfg()
	var broken := 0
	var different := {}
	for seed_value in 200:
		var rows: Array = builder.build(map, rooms, seed_value)
		var g := TileGrid.new()
		g.setup(rows, cfg, 1)
		if rows.size() != 36 or not g.is_connected_without([]):
			broken += 1
		different[str(rows)] = true
	check(broken == 0, "%d tohumda harita kopuk" % broken)
	check(different.size() > 190, "haritalar çeşitli değil: %d" % different.size())
	check(str(builder.build(map, rooms, 5)) == str(builder.build(map, rooms, 5)), "aynı tohum aynı harita olmalı")
	var crypt: Dictionary = db.get_data("MAP_007")
	for id: String in crypt["odalar"]:
		rooms[id] = db.get_data(id)["izgara"]
	broken = 0
	for seed_value in 100:
		var g := TileGrid.new()
		g.setup(builder.build(crypt, rooms, seed_value), cfg, 1)
		if not g.is_connected_without([]):
			broken += 1
	check(broken == 0, "%d tohumda zindan kopuk" % broken)
	var turned: Array = builder.transform(["ab", "cd"], 1, false)
	check(turned == ["ca", "db"], "döndürme: %s" % str(turned))
	db.free()

func _loot() -> RefCounted:
	var db := _db()
	var l: RefCounted = load("res://game/scripts/items/loot.gd").new()
	for id: String in db.registry:
		if id.begins_with("ITM_") and db.has_id(id):
			l.items[id] = db.get_data(id)
		elif id.begins_with("AFX_") and db.has_id(id):
			l.affixes[id] = db.get_data(id)
	l.rules = db.read_json("res://data/denge.json")["ganimet"]
	l.rng.seed = 3
	db.free()
	return l

func _inventory(l: RefCounted) -> RefCounted:
	var inv: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	inv.items = l.items
	inv.affixes = l.affixes
	return inv

func test_esya_uretimi_ve_oranlar() -> void:
	var l := _loot()
	var counts := {"siradan": 0, "buyulu": 0, "nadir": 0, "set": 0, "benzersiz": 0}
	for n in 10000:
		counts[l.roll_rarity(0.0)] += 1
	check(absf(counts["siradan"] / 10000.0 - 0.68) < 0.02 and counts["benzersiz"] > 20 and counts["benzersiz"] < 140 and absf(counts["nadir"] / 10000.0 - 0.052) < 0.01, "oranlar: %s" % str(counts))
	for n in 200:
		var item: Dictionary = l.make_item("nadir")
		var seen := {}
		for rolled: Array in item["ekler"]:
			seen[rolled[0]] = true
		check(seen.size() == item["ekler"].size() and seen.size() >= 3 and not item["tanimli"], "nadir eşya: %s" % str(item))
	var champion: Array = l.drops({"tecrube": 3, "sampiyon": true}, 0.0).filter(func(d: Dictionary) -> bool: return d["tur"] == "esya")
	check(champion.size() == 2 and champion[0]["esya"]["nadirlik"] != "siradan", "şampiyon ganimeti")

func test_canta_kusanma_ve_tanimlama() -> void:
	var inv := _inventory(_loot())
	var staff := {"item": "ITM_009", "nadirlik": "buyulu", "ekler": [["AFX_001", 0.1]], "tanimli": false}
	inv.add(staff)
	check(not inv.equip(0), "tanımlanmamış kuşanıldı")
	check(not inv.identify(staff), "tomarsız tanımlandı")
	inv.scrolls = 1
	check(inv.identify(staff) and inv.equip(0) and inv.equipped["silah"] == staff and inv.bag.is_empty(), "kuşanma")
	var totals: Dictionary = inv.totals()
	check(is_equal_approx(totals["silah_hasari"], 3.0) and is_equal_approx(totals["hasar"], 0.1), "toplam: %s" % str(totals))
	for n in 30: # Çanta dolmaz: satırlar aşağı uzar.
		inv.add({"item": "ITM_003", "nadirlik": "siradan", "ekler": [], "tanimli": true})
	check(inv.bag.size() == 30 and inv.rows_used() == 18, "30 adet 2x3 eşya 18 satır tutar: %d" % inv.rows_used())
	check(inv.unequip("silah") and not inv.equipped.has("silah") and inv.bag.size() == 31, "çantada çok eşya varken de çıkmalı")

func test_esya_gucu_degistirir() -> void:
	var h := _hero()
	h.stats.gear = {"can": 0.15, "savunma": 3.0}
	h.refresh()
	check(is_equal_approx(h.health.max_hp, 115.0) and h.health.armor == 3.0, "eşya etkisi: %f" % h.health.max_hp)
	h.stats.gear = {}
	h.refresh()
	check(is_equal_approx(h.health.max_hp, 100.0) and h.health.armor == 0.0, "çıkarınca geri dönmeli")

func _book(class_id := "CHR_001") -> RefCounted:
	var db := _db()
	var b: RefCounted = load("res://game/scripts/skills/skill_book.gd").new()
	for id: String in db.registry:
		if id.begins_with("SKL_") and db.has_id(id) and db.registry[id]["status"] == "active":
			if db.get_data(id).get("sinif", "CHR_001") == class_id:
				b.skills[id] = db.get_data(id)
	db.free()
	b.hero = _hero()
	b.vitals = b.hero.health
	b.stats = b.hero.stats
	b.swarm = _swarm()
	return b

func test_yetenek_ogrenme() -> void:
	var b := _book()
	check(b.blocked("SKL_030") == "seviye", "seviye şartı")
	b.hero.level = 6
	b.hero.skill_points = 3
	check(b.blocked("SKL_022") == "kosul", "ön koşul")
	check(b.learn("SKL_019") and b.slots[0] == "SKL_019", "öğrenince yuvaya gelmeli")
	check(b.learn("SKL_001") and b.slots[1] == "SKL_001", "ikinci yuva")
	b.assign("SKL_001", 0)
	check(b.slots.slice(0, 2) == ["SKL_001", "SKL_019"], "yuva değişimi: %s" % str(b.slots))
	check(b.learn("SKL_022") and b.hero.skill_points == 0 and not b.learn("SKL_022"), "puan bitti")

func test_yetenek_kullanimi() -> void:
	var b := _book()
	b.hero.level = 2
	b.hero.skill_points = 2
	b.learn("SKL_019")
	b.swarm.spawn("ENM_001", Vector3(2, 0, 0), 0.0)
	b.swarm.spawn("ENM_001", Vector3(-2, 0, 0), 0.0)
	b.swarm.spawn("ENM_001", Vector3(-9, 0, 0), 0.0)
	check(b.use(0, Vector3.ZERO, Vector3.FORWARD), "kullanılamadı")
	check(b.swarm.count() == 1 and b.vitals.mana == b.vitals.max_mana - 12.0, "patlama: kalan %d" % b.swarm.count())
	check(not b.use(0, Vector3.ZERO, Vector3.FORWARD), "beklemeden kullanıldı")
	b.learn("SKL_002")
	b.use(1, Vector3(-9, 0, 0), Vector3.FORWARD)
	for i in 120:
		b.tick(1.0 / 60.0, Vector3(-9, 0, 0))
	check(b.swarm.count() == 0, "iz yakmadı")

func test_catlatma_guvenlik_kurali() -> void:
	var g := TileGrid.new()
	g.setup(["....."], _karo_cfg(), 1)
	check(g.crack([2]).is_empty() and g.is_connected_without([]), "koridoru bölen çatlak engellenmeli")
	check(g.crack([4]) == [4], "uçtaki karo çatlamalı")

func test_iksir() -> void:
	var inv := _inventory(_loot())
	var h := _hero()
	for n in 4:
		check(inv.add_potion("can"), "kemere sığmalı")
	check(not inv.add_potion("mana"), "kemer 4 yuvalı")
	check(not inv.drink("can", h.health, 0.4), "can doluyken harcanmamalı")
	h.health.hp = 10.0
	check(inv.drink("can", h.health, 0.4) and h.health.hp == 50.0 and inv.potions("can") == 3, "iksir: %f" % h.health.hp)

func test_kayit_gidis_donus_ve_bozuk_dosya() -> void:
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var path := "user://test_save.json"
	for suffix: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(path + suffix)
	var b := _book()
	var inv := _inventory(_loot())
	b.hero.gain(200.0)
	b.hero.spend("canlilik")
	b.learn("SKL_024")
	b.learn("SKL_019")
	inv.gold = 57
	inv.add_potion("mana")
	inv.add({"item": "ITM_009", "nadirlik": "buyulu", "ekler": [["AFX_001", 0.1]], "tanimli": true})
	inv.equip(0)
	inv.add({"item": "ITM_003", "nadirlik": "siradan", "ekler": [], "tanimli": true})
	check(save.write(save.snapshot(b.hero, inv, b, "t"), path), "yazılamadı")
	var b2 := _book()
	var inv2 := _inventory(_loot())
	save.apply(save.read(path), b2.hero, inv2, b2)
	check(b2.hero.level == b.hero.level and b2.hero.points == b.hero.points and b2.hero.skill_points == b.hero.skill_points, "seviye/puan")
	check(is_equal_approx(b2.hero.health.max_hp, b.hero.health.max_hp) and is_equal_approx(b2.stats.total("hiz"), 0.04), "nitelik/pasif")
	check(b2.slots == b.slots and inv2.gold == 57 and inv2.potions("mana") == 1 and inv2.bag.size() == 1 and inv2.equipped.has("silah"), "yuva/eşya")
	save.write(save.snapshot(b.hero, inv, b, "t"), path)
	FileAccess.open(path, FileAccess.WRITE).store_string("{bozuk")
	check(not save.read(path).is_empty(), "bozuk dosyada yedek açılmalı")

func test_eski_kayit_acilir() -> void:
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var data: Dictionary = save.read("res://tests/kayitlar/v1.json")
	var b := _book()
	var inv := _inventory(_loot())
	save.apply(data, b.hero, inv, b)
	check(b.hero.level == 4 and inv.gold == 120 and inv.bag.size() == 1, "v1 kaydı: seviye %d, eşya %d" % [b.hero.level, inv.bag.size()])

func test_alisveris_ve_sandik() -> void:
	var trade: GDScript = load("res://game/scripts/items/trade.gd")
	var l := _loot()
	var prices: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]
	var inv := _inventory(l)
	var stash := _inventory(l)
	check(not trade.buy(inv, "can", prices), "parasız alındı")
	inv.gold = 300
	check(trade.buy(inv, "can", prices) and trade.buy(inv, "donus", prices) and inv.gold == 220 and inv.potions("can") == 1 and inv.portals == 1, "alım: %d" % inv.gold)
	var stock: Array[Dictionary] = [{"item": "ITM_007", "nadirlik": "buyulu", "ekler": [], "tanimli": true}]
	check(trade.buy_item(inv, stock, 0, prices) and stock.is_empty() and inv.gold == 40, "eşya alımı")
	trade.move(inv, 0, stash)
	check(inv.bag.is_empty() and stash.bag.size() == 1, "sandığa")
	trade.move(stash, 0, inv)
	check(inv.bag.size() == 1 and stash.bag.is_empty(), "sandıktan")
	trade.sell(inv, 0, prices)
	check(inv.gold == 85 and inv.bag.is_empty(), "satış: %d" % inv.gold)
	inv.add({"item": "ITM_009", "nadirlik": "nadir", "ekler": [], "tanimli": false})
	check(trade.identify_all(inv) == 1 and inv.bag[0]["esya"]["tanimli"], "bilge")
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var b := _book()
	trade.move(inv, 0, stash)
	inv.portals = 2
	var data: Dictionary = JSON.parse_string(JSON.stringify(save.snapshot(b.hero, inv, b, "t", stash)))
	var inv2 := _inventory(l)
	var stash2 := _inventory(l)
	save.apply(data, _book().hero, inv2, _book(), stash2)
	check(stash2.bag.size() == 1 and inv2.portals == 2, "sandık kaydı")

func test_gorev() -> void:
	var q: RefCounted = load("res://game/scripts/quests/quests.gd").new()
	var db := _db()
	for id: String in db.registry:
		if id.begins_with("QST_") and db.has_id(id):
			q.defs[id] = db.get_data(id)
	db.free()
	var l := _loot()
	var inv := _inventory(l)
	var h := _hero()
	check(q.offer_of("NPC_002") == "QST_001" and q.mark_of("NPC_002") == "!", "görev teklifi")
	q.on_kill("ENM_001", false)
	q.accept("QST_001")
	q.accept("QST_002")
	for n in 15:
		q.on_kill("ENM_001", n < 2)
	check(q.status("QST_001") == "hazir" and q.progress("QST_002") == 2, "sayım: %s" % str(q.state))
	check(q.turn_in("QST_001", h, inv, l) and inv.gold == 100 and h.skill_points == 1 and q.offer_of("NPC_002") == "QST_004", "teslim")
	check(not q.turn_in("QST_001", h, inv, l), "iki kez ödül")
	q.on_kill("ENM_003", true)
	check(q.turn_in("QST_002", h, inv, l) and inv.bag.size() == 1 and inv.bag[0]["esya"]["nadirlik"] == "nadir", "eşya ödülü")
	var q2: RefCounted = load("res://game/scripts/quests/quests.gd").new()
	q2.defs = q.defs
	q2.restore(JSON.parse_string(JSON.stringify(q.state)))
	check(q2.status("QST_001") == "bitti" and q2.status("QST_003") == "yok", "kayıttan dönüş")

func test_iskeletli_modeller() -> void:
	var bank: GDScript = load("res://game/scripts/enemies/pose_bank.gd")
	var db := _db()
	var need := {"ENM_001": ["idle", "run", "attack", "hit", "die"], "ENM_002": ["idle", "run", "attack", "hit", "die"],
		"ENM_003": ["idle", "run", "ready", "charge", "hit", "die"], "BOS_001": ["idle", "run", "slam", "cast", "die"]}
	for id: String in need:
		var set_: Dictionary = bank.of(db.get_data(id)["model"])
		var image: Image = (set_["texture"] as Texture2D).get_image()
		for clip: String in need[id]:
			check(set_["clips"].has(clip), "%s klibi yok: %s" % [id, clip])
			# Poz gerçekten işlenmiş mi: klibin ortası ilk karesinden farklı olmalı.
			var row: int = set_["clips"][clip]["row"]
			var moved := 0.0
			for x in image.get_width():
				var a := image.get_pixel(x, row)
				var b := image.get_pixel(x, row + int(set_["clips"][clip]["frames"] * 0.35))
				moved += absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) + absf(a.a - b.a)
			check(moved > 0.05, "%s %s kıpırdamıyor" % [id, clip])
		check(image.get_height() < 1000, "poz satırı yarım duyarlıkta kalmalı")
	db.free()

func test_canavar_klip_secimi() -> void:
	var anim: GDScript = load("res://game/scripts/enemies/swarm_anim.gd")
	var s := _kinds()
	for id: String in ["ENM_001", "ENM_003"]:
		s.spawn(id, Vector3(5, 0, 0), 0.0)
	var far := Vector3(40, 0, 0)
	anim.advance(s.look[0], s, 0, 0.1, far)
	check(s.look[0]["clip"] == "idle", "duran canavar")
	for n in 5:
		s.pos[0] += Vector3(0.28, 0, 0)
		anim.advance(s.look[0], s, 0, 0.1, far)
	check(s.look[0]["clip"] == "run", "yürüyen canavar")
	s.flash[0] = 0.1
	anim.advance(s.look[0], s, 0, 0.1, far)
	check(s.look[0]["clip"] == "hit", "vurulan canavar")
	s.phase[1] = 1
	anim.advance(s.look[1], s, 1, 0.1, far)
	check(s.look[1]["clip"] == "ready", "hücuma hazırlanan")
	s.phase[1] = 2
	anim.advance(s.look[1], s, 1, 0.1, far)
	check(s.look[1]["clip"] == "charge", "hücum eden")
	var gone: Array = []
	s.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void: gone.append(data))
	s.hit(0, 99999.0)
	check(gone.size() == 1 and gone[0]["look"]["clip"] == "hit" and s.look.size() == 1, "ölenin görünümü taşınmalı")

func test_kurye_iskeleti() -> void:
	var model: Node3D = (load("res://game/scripts/map/models.gd") as GDScript).instance("MDL_025")
	var anim: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	for clip: String in ["idle", "run", "attack", "run_attack", "cast", "hit", "die"]:
		check(anim.has_animation(clip), "Kurye klibi yok: " + clip)
	check(model.find_children("*", "Skeleton3D", true, false).size() == 1, "iskelet yok")
	model.free()

func _kinds() -> RefCounted:
	var db := _db()
	var s := _swarm()
	for id: String in ["ENM_001", "ENM_002", "ENM_003"]:
		s.defs[id] = db.get_data(id)
	db.free()
	s.rng.seed = 5
	return s

func test_gozcu_mesafe_korur_ve_ates_eder() -> void:
	var s := _kinds()
	s.spawn("ENM_002", Vector3(-6, 0, 0), 0.0)
	var hit := 0.0
	for n in 360:
		hit = maxf(hit, s.tick(1.0 / 60.0, Vector3.ZERO, 0.0))
	check(s.pos[0].length() > 3.0, "Gözcü yaklaştı: %f" % s.pos[0].length())
	check(is_equal_approx(hit, float(s.defs["ENM_002"]["hasar"])), "mermi vurmadı: %f" % hit)

func test_toslayan_hazirlanip_hucum_eder() -> void:
	var s := _kinds()
	s.spawn("ENM_003", Vector3(-5, 0, 0), 0.0)
	var prepared := false
	var fastest := 0.0
	for n in 300:
		var before: Vector3 = s.pos[0]
		s.tick(1.0 / 60.0, Vector3.ZERO, 0.0)
		if s.count() == 0:
			break
		prepared = prepared or s.phase[0] == 1
		fastest = maxf(fastest, before.distance_to(s.pos[0]) * 60.0)
	check(prepared and fastest > 10.0, "hücum: hazırlık %s, hız %f" % [prepared, fastest])

func test_benzersiz_canavar() -> void:
	var s := _kinds()
	s.spawn("ENM_001", Vector3.ZERO, 0.0, -1, 2)
	check(s.hp[0] == 80.0 and s.traits[0].size() == 2 and s.title[0] != "", "benzersiz: %s" % str(s.traits))
	var got := [{}]
	s.removed.connect(func(_p: Vector3, d: Dictionary, _f: bool) -> void: got[0] = d)
	s.traits[0] = ["zirhli", "atesli"]
	s.hit(0, 10.0)
	check(is_equal_approx(s.hp[0], 74.0), "zırh: %f" % s.hp[0])
	s.hit(0, 10000.0)
	check(s.shots.size() == 8, "ateş halkası: %d" % s.shots.size())
	check(got[0]["benzersiz"] and got[0]["tecrube"] == 8.0, "ödül verisi")
	var l := _loot()
	var items: Array = l.drops(got[0], 0.0).filter(func(d: Dictionary) -> bool: return d["tur"] == "esya")
	check(items.size() == 4 and items[0]["esya"]["nadirlik"] == "nadir", "benzersiz ganimeti")

func test_boss_evreleri() -> void:
	var s := _kinds()
	var db := _db()
	s.defs["BOS_001"] = db.get_data("BOS_001")
	db.free()
	s.spawn("BOS_001", Vector3(-4, 0, 0), 0.0)
	var stages: Array = []
	var landed := [0]
	s.boss_stage.connect(func(n: int) -> void: stages.append(n))
	s.slammed.connect(func(_p: Vector3, _r: float) -> void: landed[0] += 1)
	var hit := 0.0
	for n in 300:
		hit = maxf(hit, s.tick(1.0 / 60.0, Vector3(-9, 0, 0), 0.0))
	check(landed[0] >= 1 and hit >= float(s.defs["BOS_001"]["hasar"]), "darbe: %d, hasar %f" % [landed[0], hit])
	s.hp[0] = 1800.0 * 0.5
	for n in 600:
		s.tick(1.0 / 60.0, Vector3(-9, 0, 0), 0.0)
	check(s.count() > 1, "2. evrede Tümsek çağırmalı")
	s.hp[0] = 1800.0 * 0.2
	s.tick(1.0 / 60.0, Vector3(-9, 0, 0), 0.0)
	check(stages == [2, 3], "evreler: %s" % str(stages))
	s.pos[0] = Vector3(8, 0, 0)
	s.tick(1.0 / 60.0, Vector3(-9, 0, 0), 0.0)
	check(s.falling[0] == 0.0 and s.boss_index() == 0, "boss düşmemeli")
	s.clear()
	check(s.count() == 0 and s.traits.is_empty(), "temizleme")

func test_arena_daralir_kalici() -> void:
	var g := TileGrid.new()
	var rows: Array = []
	for y in 8:
		rows.append("........")
	g.setup(rows, _karo_cfg(), 1)
	g.shrink(2)
	for n in 60 * 30:
		g.tick(1.0 / 60.0)
	check(g.state[0] == TileGrid.BOSLUK and g.state[27] == TileGrid.SAGLAM and g.active.is_empty(), "kenar kalıcı düşmeli: %d" % g.state[0])
	check(g.is_connected_without([]), "kalan tek parça")

func test_metinler_tam() -> void:
	var file := FileAccess.open("res://localization/metin.csv", FileAccess.READ)
	check(file.get_csv_line() == PackedStringArray(["keys", "en"]), "yazı dosyasında tek dil olur")
	var seen := {}
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() == 1 and line[0] == "":
			continue
		check(line.size() == 2 and line[1].strip_edges() != "", "eksik yazı: %s" % line[0])
		check(not seen.has(line[0]), "anahtar iki kez: %s" % line[0])
		seen[line[0]] = true
	var used := RegEx.create_from_string("tr\\(\"([A-Z][A-Z0-9_]+)\"\\)")
	for path: String in _scripts("res://game/scripts"):
		for found in used.search_all(FileAccess.get_file_as_string(path)):
			check(seen.has(found.get_string(1)), "%s çevirisi yok (%s)" % [found.get_string(1), path])

func test_asil_dil_ingilizce() -> void:
	var turkish := RegEx.create_from_string("[çğıöşüÇĞİÖŞÜ]")
	# 0.22.0'da değişen kişi adları (DECISIONS K-22): Türkçe harf taşımadıkları için ayrıca aranır.
	var old := RegEx.create_from_string("\\b(Husnu|Nermin|Rifat|Idris|Sabiha|Elif|Zehra|Cemal|Nazli|Yusuf|Halim|Mustafa|Hasan|Halil|Bekir|Osman|Musa|Kadir|Ibrahim|Emine|Riza)\\b")
	var shell := FileAccess.get_file_as_string("res://tools/web/kabuk.html").get_slice("const SOZLER = [", 1).get_slice("];", 0)
	check(shell.length() > 500 and old.search(shell) == null and turkish.search(shell) == null, "web açılışında Türkçe ad")
	var file := FileAccess.open("res://localization/metin.csv", FileAccess.READ)
	file.get_csv_line()
	var seen := {}
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() >= 2:
			seen[line[0]] = true
			check(line[1].strip_edges() != "" and turkish.search(line[1]) == null and old.search(line[1]) == null, "Türkçe ya da boş yazı: %s" % line[0])
	# "UI_A" if x else "UI_B" gibi dolaylı anahtarlar da sayılır; kodda düz Türkçe yazı olmaz.
	var keys := RegEx.create_from_string("\"((?:UI_[A-Z0-9_]*[A-Z0-9])|(?:[A-Z]{3}_[0-9]{3}_[A-Z]+))\"")
	var words := RegEx.create_from_string("\"[^\"]*[çğıöşüÇĞİÖŞÜ][^\"]*\"")
	for path: String in _scripts("res://game"):
		for row in FileAccess.get_file_as_string(path).split("\n"):
			var code := row.get_slice("#", 0) if row.strip_edges().begins_with("#") or row.contains("##") else row
			for found in keys.search_all(code):
				check(seen.has(found.get_string(1)), "%s çevirisi yok (%s)" % [found.get_string(1), path])
			check(words.search(code) == null or code.contains("push_"), "kodda düz Türkçe yazı (%s): %s" % [path, code.strip_edges()])
	# Türkçe aygıtta da, eski "dil" ayarı olan oyuncuda da İngilizce açılır.
	var settings: GDScript = load("res://game/scripts/core/settings.gd")
	check(ProjectSettings.get_setting("internationalization/locale/test") == "en", "proje dili İngilizce olmalı")
	check(ProjectSettings.get_setting("internationalization/locale/translations") == PackedStringArray(["res://localization/metin.en.translation"]), "oyunda tek dil olur")
	TranslationServer.set_locale("tr_TR")
	settings.apply()
	check(TranslationServer.get_locale() == "en" and tr("UI_PLAY") == "Play", "dil aygıttan alınmamalı: %s" % TranslationServer.get_locale())

## Ayarında Türkçe kayıtlı olan oyuncu İngilizce açılır; öteki ayarları kaybolmaz, dil bir daha yazılmaz.
func test_turkce_ayarli_oyuncu_ingilizce_acilir() -> void:
	var settings: GDScript = load("res://game/scripts/core/settings.gd")
	var before: Dictionary = settings.values.duplicate(true)
	var disk := FileAccess.get_file_as_string(settings.PATH) if FileAccess.file_exists(settings.PATH) else ""
	var file := FileAccess.open(settings.PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify({"muzik": 0.3, "language": "tr", "dil": "tr", "sarsinti": false}))
	file.close()
	TranslationServer.set_locale("tr")
	settings.restore()
	check(TranslationServer.get_locale() == "en" and tr("UI_PLAY") == "Play" and tr("NPC_001_NAME") == "Hobb the Trader", "Türkçe ayarlı oyuncu İngilizce açılmalı: %s" % TranslationServer.get_locale())
	check(is_equal_approx(settings.values["muzik"], 0.3) and settings.values["sarsinti"] == false, "öteki ayarlar korunmalı")
	settings.change("muzik", 0.4)
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(settings.PATH))
	check(not saved.has("language") and is_equal_approx(saved["muzik"], 0.4), "dil ayarı bir daha yazılmamalı")
	settings.values = before
	if disk == "":
		DirAccess.remove_absolute(settings.PATH)
	else:
		FileAccess.open(settings.PATH, FileAccess.WRITE).store_string(disk)
	settings.apply()

## Oyun adı değişse de eski kayıtlar aynı klasörde bulunur.
func test_kayit_klasoru_degismez() -> void:
	check(OS.get_user_data_dir().ends_with("godot/app_userdata/Çöken Diyar"), "kayıt klasörü değişti: %s" % OS.get_user_data_dir())

func _scripts(folder: String) -> PackedStringArray:
	var out := PackedStringArray()
	for name in DirAccess.get_files_at(folder):
		if name.ends_with(".gd"):
			out.append(folder + "/" + name)
	for name in DirAccess.get_directories_at(folder):
		out.append_array(_scripts(folder + "/" + name))
	return out

func test_yol_bosluktan_dolasir() -> void:
	var finder: GDScript = load("res://game/scripts/map/path_finder.gd")
	var room: Node = load("res://game/scripts/map/tile_room.gd").new()
	# Ortada duvar gibi boşluk, geçit yalnız altta.
	room.build(["........", "...__...", "...__...", "...__...", "...##...", "...__...", "........", "........"], _karo_cfg(), 0.0, 1)
	var at := Vector3(-5, 0, -3)
	var goal := Vector3(5, 0, -3)
	var fell := false
	for n in 400:
		var next: Vector3 = finder.next_point(room, at, goal)
		at = at.move_toward(next, 0.1)
		fell = fell or not room.is_walkable(at)
	check(not fell, "yürürken boşluğa ya da sütuna girdi")
	check(at.distance_to(goal) < 0.2, "hedefe varmadı: %s" % at)
	var hole := Vector3(0.5, 0, -3)
	for n in 200:
		at = at.move_toward(finder.next_point(room, at, hole), 0.1)
	check(room.is_walkable(at) and at.distance_to(hole) < 4.0, "boşluğa tıklayınca kenarda durmalı: %s" % at)
	room.free()

func test_fare_nisani() -> void:
	var a: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
	var s := _kinds()
	var db := _db()
	a.defs = {"WPN_001": db.get_data("WPN_001")}
	db.free()
	a.swarm = s
	a.give("WPN_001")
	s.spawn("ENM_001", Vector3(-3, 0, 0), 0.0)
	a.aim = Vector3(0, 0, 5)
	var way: Vector3 = a.tick(0.1, Vector3.ZERO)
	check(way.dot(Vector3(0, 0, 1)) > 0.99 and a.fired == 1, "imlece atmalı, en yakına değil: %s" % way)

func test_benzersiz_ve_set_esya() -> void:
	var l := _loot()
	for n in 100:
		check(not l.items[l.make_item("nadir")["item"]].has("sabit"), "adlı eşya sıradan havuzdan çıktı")
		check(l.items[l.make_item("set")["item"]].has("set") and not l.items[l.make_item("benzersiz")["item"]].has("set"), "havuzlar karıştı")
	var boss: Array = l.drops({"tecrube": 60, "sampiyon": true, "benzersiz": true, "evre_esikleri": []}, 0.0).filter(func(d: Dictionary) -> bool: return d["tur"] == "esya")
	check(boss[0]["esya"]["nadirlik"] == "benzersiz", "boss adlı eşya bırakmalı")
	var inv := _inventory(l)
	var db := _db()
	inv.sets["SET_001"] = db.get_data("SET_001")
	db.free()
	for id: String in ["ITM_020", "ITM_021", "ITM_022"]:
		inv.add({"item": id, "nadirlik": "set", "ekler": [], "tanimli": true})
	inv.equip(0)
	check(is_zero_approx(float(inv.totals().get("can", 0.0))), "tek parçada set gücü olmamalı")
	inv.equip(0)
	check(is_equal_approx(inv.totals()["can"], 0.15) and not inv.totals().has("hasar"), "2 parça: %s" % str(inv.totals()))
	inv.equip(0)
	check(is_equal_approx(inv.totals()["hasar"], 0.25) and is_equal_approx(inv.totals()["can"], 0.23), "3 parça: %s" % str(inv.totals()))

func test_canta_tasima() -> void:
	var inv := _inventory(_loot())
	inv.add({"item": "ITM_009", "nadirlik": "siradan", "ekler": [], "tanimli": true})
	inv.add({"item": "ITM_001", "nadirlik": "siradan", "ekler": [], "tanimli": true})
	check(inv.place(0, 5, 1) and inv.bag[0]["x"] == 5, "boş yere taşınmalı")
	check(not inv.place(0, 10, 1) and inv.bag[0]["x"] == 5, "sağdan taşan yere konmamalı")
	check(inv.place(0, 5, 20) and inv.bag[0]["y"] == 20 and inv.place(0, 5, 1), "aşağıdaki satıra konmalı")
	check(not inv.place(1, 5, 2) and not inv.place(1, -1, 0) and inv.bag.size() == 2, "dolu yere konmamalı")
	check(not inv.equip(1, "silah") and inv.equip(0, "silah"), "yanlış yuvaya kuşanılmamalı")

func test_mezarlik_yolu() -> void:
	var db := _db()
	var map := db.get_data("MAP_009") as Dictionary
	var rooms := {}
	for id: String in map["odalar"]:
		rooms[id] = db.get_data(id)["izgara"]
	var builder: GDScript = load("res://game/scripts/map/map_builder.gd")
	var none: Array[int] = []
	for s in 60:
		var g: RefCounted = load("res://game/scripts/map/tile_grid.gd").new()
		g.setup(builder.build(map, rooms, s), db.read_json("res://data/denge.json")["karo"], s)
		check(g.width == 12 and g.height == 60 and g.is_connected_without(none), "yol kopuk: tohum %d" % s)
	db.free()

func test_tuzaklar() -> void:
	var db := _db()
	var room: Node = load("res://game/scripts/map/tile_room.gd").new()
	var rows: Array = [".......", ".......", "...T...", ".......", "......."]
	room.build(rows, db.read_json("res://data/denge.json")["karo"], 0.0, 1)
	var p := _player()
	var t: Node = load("res://game/scripts/map/traps.gd").new()
	t.defs = {"TRP_001": db.get_data("TRP_001"), "TRP_002": db.get_data("TRP_002"), "TRP_003": db.get_data("TRP_003")}
	t.room = room
	t.player = p
	t.swarm = load("res://game/scripts/enemies/swarm.gd").new()
	t.swarm.ground = room
	t.swarm.defs = {"ENM_001": db.get_data("ENM_001")}
	for id: String in t.defs:
		t.build(rows, [id], 5)
		check(t.list.size() == 1 and t.list[0]["part"] != null, id + " kurulmadı")
		p.health.hp = p.health.max_hp
		p.position = room.tile_center(17)
		var first := -1.0
		for n in 300:
			p.health.tick(1.0 / 60.0)
			t._process(1.0 / 60.0)
			if first < 0.0 and p.health.hp < p.health.max_hp:
				first = n / 60.0
		check(first >= 0.0, id + " vurmadı")
		if id == "TRP_001":
			check(first > 0.55, "diken uyarısız çıktı: %f" % first)
		p.position = room.tile_center(3)
		p.health.hp = p.health.max_hp
		for n in 300:
			p.health.tick(1.0 / 60.0)
			t._process(1.0 / 60.0)
		check(p.health.hp == p.health.max_hp, id + " uzaktan vurdu")
		# Uyanık canavara da zarar verir.
		t.swarm.clear()
		t.swarm.spawn("ENM_001", room.tile_center(17), 0.0)
		t.swarm.hp[0] = 1000.0
		for n in 300:
			t._process(1.0 / 60.0)
		check(t.swarm.hp[0] < 1000.0, id + " canavara vurmadı")
		t.swarm.clear()
	t.free()
	room.free()
	p.free()
	db.free()

func test_tus_atama() -> void:
	var setup: GDScript = load("res://game/scripts/core/input_setup.gd")
	setup.ensure()
	check(setup.keys_of("dash") == [KEY_SPACE] and setup.keys_of("map").size() == 2, "varsayılan tuşlar yanlış")
	var changed: Dictionary = setup.rebind("dash", KEY_Q)
	check(setup.keys_of("dash") == [KEY_Q] and setup.keys_of("potion_hp") == [KEY_SPACE], "tuşlar yer değiştirmeli")
	check(changed.size() == 2, "iki değişiklik kaydedilmeli: %s" % str(changed))
	check(InputMap.action_get_events("potion_hp").size() == 2, "kol düğmesi kaybolmamalı")
	setup.restore_defaults()
	check(setup.keys_of("dash") == [KEY_SPACE] and setup.keys_of("potion_hp") == [KEY_Q], "varsayılana dönmedi")

func test_kendiliginden_kalite() -> void:
	var auto: GDScript = load("res://game/scripts/fx/auto_quality.gd")
	var settings: GDScript = load("res://game/scripts/core/settings.gd")
	var steps := 0
	while auto.step_down():
		steps += 1
	check(settings.quality() == 0 and is_equal_approx(auto.scale, 0.7), "en hafife inmeli")
	check(steps >= 2 and steps <= 8, "adım sayısı: %d" % steps)
	auto.level = -1
	auto.scale = 1.0
	settings.values["kalite"] = 2.0
	while auto.step_down():
		pass
	check(settings.quality() == 2, "elle seçilen kalite değişmemeli")
	settings.values["kalite"] = -1.0
	auto.scale = 1.0

func test_modeller_yuklenir() -> void:
	var models: GDScript = load("res://game/scripts/map/models.gd")
	var db := _db()
	for id: String in models.SETS:
		check(db.registry[id]["status"] == "active", id + " etkin olmalı")
		var scene: Node3D = models.instance(id)
		var painted := 0
		for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			for i in part.mesh.get_surface_count():
				painted += int(part.mesh.surface_get_material(i) is ShaderMaterial)
		check(painted > 0, id + " boyasız")
		scene.free()
	db.free()

func test_her_bolgenin_gorunumu_var() -> void:
	var db := _db()
	var looks: Dictionary = (load("res://game/scripts/map/theme.gd") as GDScript).all()
	var used := {}
	for id: String in db.registry:
		if id.begins_with("MAP_") and db.registry[id]["status"] == "active":
			var look: String = db.get_data(id).get("gorunum", "")
			check(looks.has(look), id + " görünümü yok")
			check(not used.has(look), "%s ile %s aynı havada" % [id, used.get(look, "")])
			used[look] = id
	check(looks.has(db.read_json("res://data/kasaba.json")["gorunum"]), "kasabanın görünümü yok")
	for look: String in looks:
		check(looks[look].has_all(["takim", "duzen", "gok", "sis", "ortam", "ay", "fener", "kenar_renk", "derin_renk", "ucurum", "huzme", "toz", "ot", "kule", "kararti"]), look + " eksik")
	db.free()

## Bölgeyi kurar ve döşer: {"room", "rows", "sus", "start", "exit"}.
func _furnished(db: Node, id: String, seed_value: int) -> Dictionary:
	var map: Dictionary = db.get_data(id)
	var rows: Array = map.get("izgara", [])
	if rows.is_empty():
		var rooms := {}
		for room_id: String in map["odalar"]:
			rooms[room_id] = db.get_data(room_id)["izgara"]
		rows = (load("res://game/scripts/map/map_builder.gd") as GDScript).build(map, rooms, seed_value)
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	room.build(rows, _karo_cfg(), 0.0, 1)
	var at: Array = map.get("baslangic", [0, 0])
	var start: int = room.tile_at(room.nearest_safe(Vector3(at[0], 0, at[1])))
	var exit: int = room.tile_at(room.farthest(room.tile_center(start))) if map.has("cikis") else -1
	var style: String = (load("res://game/scripts/map/theme.gd") as GDScript).of(map["gorunum"])["duzen"]
	var list: Array = (load("res://game/scripts/map/furnisher.gd") as GDScript).run(rows, room.grid, 2.0, style, seed_value, start, exit)
	return {"room": room, "rows": rows, "sus": list, "start": start, "exit": exit}

func test_doseme_kurallari() -> void:
	var db := _db()
	var big: Array = (load("res://game/scripts/map/furnisher.gd") as GDScript).SOLID
	for id: String in ["MAP_001", "MAP_007", "MAP_008", "MAP_009"]:
		for s in 12:
			var a := _furnished(db, id, s)
			var b := _furnished(db, id, s)
			check(str(a["sus"]) == str(b["sus"]), "%s tohum %d: aynı tohum aynı süs olmalı" % [id, s])
			var room: Node3D = a["room"]
			check(room.grid.is_connected_without([] as Array[int]), "%s tohum %d: yol kopuk" % [id, s])
			var lamps := 0
			var by_tile := {}
			for entry: Array in a["sus"]:
				var x := floori(entry[1] / 2.0 + room.grid.width * 0.5)
				var y := floori(entry[2] / 2.0 + room.grid.height * 0.5)
				if x < 0 or y < 0 or x >= room.grid.width or y >= room.grid.height:
					continue
				var tile: int = y * room.grid.width + x
				lamps += int(entry[0] == "fener")
				check(tile != a["start"] and tile != a["exit"], "%s: girişte ya da çıkışta %s" % [id, entry[0]])
				check((a["rows"][y] as String)[x] != "T", "%s: tuzakta %s" % [id, entry[0]])
				check(room.grid.state[tile] != TileGrid.BOSLUK, "%s: boşlukta %s" % [id, entry[0]])
				check((room.grid.state[tile] == TileGrid.SUTUN) == big.has(entry[0]), "%s: %s yanlış karoda" % [id, entry[0]])
				if not by_tile.has(tile):
					by_tile[tile] = []
				by_tile[tile].append([entry[0], entry[3], entry[4]])
			check(lamps >= 6, "%s tohum %d: fener az (%d)" % [id, s, lamps])
			for tile: int in by_tile:
				for near: int in [tile + 1 if (tile + 1) % room.grid.width != 0 else -1, tile + room.grid.width]:
					for one: Array in by_tile[tile]:
						check(not (by_tile.get(near, []) as Array).has(one), "%s: yan yana iki aynı %s" % [id, one[0]])
			room.free()
			b["room"].free()
	db.free()

func test_kasaba_duzeni() -> void:
	var db := _db()
	var plan: Dictionary = db.read_json("res://data/kasaba.json")
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	room.build(plan["izgara"], _karo_cfg(), 0.0, 1)
	check(room.grid.is_connected_without([] as Array[int]), "kasaba yolu kopuk")
	var spots: Array[Vector3] = [Vector3.ZERO, Vector3(0, 0, 6)]
	for n in range(1, 5):
		var at: Array = db.get_data("NPC_%03d" % n)["konum"]
		spots.append(Vector3(at[0], 0, at[1]))
	for spot in spots:
		check(room.is_solid(spot), "kişi ya da geçit duvarda: %s" % spot)
		for entry: Array in plan["sus"]:
			if entry[0] != "isik":
				check(Vector2(entry[1] - spot.x, entry[2] - spot.z).length() > 1.2, "%s, %s üstünü örtüyor" % [entry[0], spot])
	for entry: Array in plan["sus"]:
		if entry[0] in ["ev_0", "ev_1", "ev_2", "tezgah", "kazan", "kursu", "kuyu", "ilan", "araba", "agac"]:
			check(room.is_blocked(Vector3(entry[1], 0, entry[2])), "%s yolu kesmeli" % entry[0])
	room.free()
	db.free()

func test_gorunen_karolar_secilir() -> void:
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	var rows: Array = []
	for y in 60:
		rows.append(".".repeat(36))
	room.build(rows, _karo_cfg(), 0.0, 1, "mezarlik")
	var layers: Node3D = room.painted.layers
	layers.fill(_view(Vector3.ZERO))
	var floors: Array = layers._live.filter(func(item: Dictionary) -> bool: return item["hucre"].x >= 0 and not item.has("iri"))
	check(floors.size() > 150 and floors.size() < 1400, "çizilen parça: %d" % floors.size())
	var tile: int = room.tile_at(Vector3(1, 0, 1))
	var shown := func() -> bool: return layers._live.any(func(item: Dictionary) -> bool: return item["hucre"] == room.painted.cell(tile))
	check(shown.call(), "kahramanın altı çizilmeli")
	room.painted.draw(tile, room.tile_center(tile), false, 0.0)
	layers.fill(_view(Vector3.ZERO))
	check(not shown.call(), "düşen karo çizilmemeli")
	layers.fill(_view(Vector3(0, 0, 50)))
	check(not layers._live.any(func(item: Dictionary) -> bool: return item["hucre"].y < 28 and not item.has("iri")), "uzaktaki karo çizilmemeli")
	room.free()

## Oyun kamerasının `at` noktasına bakarkenki görüş düzlemleri.
func _view(at: Vector3) -> Array[Plane]:
	var offset: Vector3 = (load("res://game/scripts/player/follow_camera.gd") as GDScript).OFFSET
	var eye := Transform3D(Basis.looking_at(-offset), at + offset)
	var lens := Projection.create_perspective(50.0, 16.0 / 9.0, 0.05, 4000.0)
	var out: Array[Plane] = []
	for n in 6:
		out.append(eye * lens.get_projection_plane(n))
	return out

# --- Yıkım (T-F05) ---

## Döşenmiş bölge ve yıkım: {"room", "ruin", "player", "swarm"}. `rows` verilirse döşenmez.
func _ruin(rows: Array, look := "mezarlik", collapse := 0.0, furnish: Array = []) -> Dictionary:
	var db := _db()
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	room.build(rows, _karo_cfg(), collapse, 5, look)
	room.painted.furnish(furnish)
	var p := _player()
	p.health.setup(1000.0)
	var s := _swarm()
	s.ground = room
	var ruin: Node3D = (load("res://game/scripts/wreck/ruin.gd") as GDScript).new()
	ruin.setup(db.read_json("res://data/denge.json")["yikim"], room, p, s)
	db.free()
	return {"room": room, "ruin": ruin, "player": p, "swarm": s}

func _end(w: Dictionary) -> void:
	w["ruin"].free()
	w["room"].free()
	w["player"].free()

func _run(ruin: Node3D, seconds: float, each := Callable()) -> void:
	for n in int(seconds * 60.0):
		if each.is_valid():
			each.call()
		ruin.tick(1.0 / 60.0)

func _field(n: int) -> Array:
	var rows: Array = []
	for y in n:
		rows.append(".".repeat(n))
	return rows

func test_parcalar_durur_ya_da_duser() -> void:
	var rows: Array = _field(8)
	rows[4] = "...__..."
	var w := _ruin(rows)
	var d: Node3D = w["ruin"].debris
	d.scatter(Vector3(0, 1.0, 0), 120, 5.0)
	check(d.flying.size() > 50, "parça uçmalı")
	_run(w["ruin"], 7.0)
	check(d.flying.is_empty(), "7 sn sonra hâlâ uçan var: %d" % d.flying.size())
	check(d.resting.size() > 5 and d.resting.size() < 120, "kimi yatmalı, kimi boşluğa düşmeli: %d" % d.resting.size())
	for i: int in d.resting:
		check(w["room"].is_walkable(d.pos[i]) and absf(d.pos[i].y) < 0.4, "parça havada ya da boşlukta: %s" % d.pos[i])
	# Karo düşünce üstündekiler de gider.
	var tile: int = w["room"].tile_at(d.pos[d.resting[0]])
	var before: int = d.resting.size()
	d.drop_tile(tile)
	w["room"].grid.state[tile] = TileGrid.YOK
	_run(w["ruin"], 3.0)
	check(d.resting.size() < before, "düşen karonun parçaları gitmeli")
	for i: int in d.resting:
		check(w["room"].tile_at(d.pos[i]) != tile, "boşlukta parça kaldı")
	_end(w)

func test_parca_sinirlari() -> void:
	var w := _ruin(_field(10))
	var ruin: Node3D = w["ruin"]
	var d: Node3D = ruin.debris
	d.setup(w["room"], _meshes(d), 150, 110)
	var most := 0
	for n in 40:
		d.scatter(Vector3(n % 7 - 3, 1, n % 5 - 2), 60, 5.0)
		ruin.puffs.dust(Vector3.ZERO, 9, 1.0)
		ruin.crack(Vector3(n % 9 - 4, 0, 0))
		ruin.marks.add(ruin.marks.SCORCH, Vector3(n % 9 - 4, 0, 1), Vector2.ONE, 5.0)
		_run(ruin, 0.4)
		most = maxi(most, d.flying.size())
		check(d.resting.size() <= 110, "yatan parça sınırı aşıldı: %d" % d.resting.size())
	check(most <= 150, "uçan parça sınırı aşıldı: %d" % most)
	check(ruin.puffs.list.size() <= ruin.puffs.cap, "toz sınırı")
	check(ruin.traces.size() <= ruin.limit("iz"), "iz sınırı: %d" % ruin.traces.size())
	check(ruin.marks.list.size() <= ruin.marks.cap + 24, "leke sınırı")
	var used := 0
	for list: PackedInt32Array in d._who:
		used += list.size()
	check(used == d.flying.size() + d.resting.size() + d.sinking.size(), "havuz sızdırıyor: %d" % used)
	_end(w)

func _meshes(d: Node3D) -> Array[Mesh]:
	var out: Array[Mesh] = []
	for mm: MultiMesh in d._sets:
		out.append(mm.mesh)
	return out

func test_dusen_parca_bir_kez_vurur() -> void:
	var w := _ruin(_field(12))
	var ruin: Node3D = w["ruin"]
	var p: Node3D = w["player"]
	var room: Node3D = w["room"]
	room.protect(Vector3.ZERO)
	check(not ruin.fallers.drop(Vector3.ZERO) and not ruin.fallers.drop(Vector3(2, 0, 0)), "geçidin üstüne ve dibine düşmemeli")
	for n in 200:
		ruin.fallers.list.clear()
		if ruin.fallers.drop_near(Vector3.ZERO, [0.0, 6.0]):
			check(ruin.fallers.list[0]["at"].length() > float(ruin.cfg["iri"]["yaricap"]) + 0.4, "korunan yere düştü")
	ruin.fallers.list.clear()
	p.position = Vector3(6, 0, 6)
	w["swarm"].spawn("ENM_001", Vector3(6.4, 0, 6), 0.0)
	w["swarm"].hp[0] = 500.0
	var hits: Array = []
	var time := [0.0, -1.0]
	p.health.hurt.connect(func(amount: float) -> void:
		hits.append(amount)
		time[1] = time[0])
	check(ruin.fallers.drop(Vector3(6, 0, 6)), "düşmeli")
	_run(ruin, 3.0, func() -> void:
		time[0] += 1.0 / 60.0
		p.health.tick(1.0 / 60.0))
	check(hits.size() == 1 and is_equal_approx(hits[0], float(ruin.cfg["iri"]["hasar"])), "tek vuruş olmalı: %s" % str(hits))
	check(time[1] >= 0.95, "uyarısız düştü: %f" % time[1])
	check(w["swarm"].hp[0] < 500.0, "canavara da vurmalı")
	# Atılan kahraman kurtulur.
	p.health.invulnerable = 0.0
	ruin.fallers.drop(Vector3(6, 0, 6))
	_run(ruin, 1.5, func() -> void: p._dash_left = 1.0)
	check(hits.size() == 1, "atılırken vurmamalı")
	# Altındaki karo gittiyse boşluğa düşer, kimseye vurmaz.
	p._dash_left = 0.0
	ruin.fallers.drop(Vector3(6, 0, 6))
	room.grid.state[room.tile_at(Vector3(6, 0, 6))] = TileGrid.YOK
	_run(ruin, 3.0)
	check(hits.size() == 1 and ruin.fallers.list.is_empty(), "boşluğa düşen taş vurmamalı")
	_end(w)

func test_sutun_yikilir_yol_acik_kalir() -> void:
	var rows: Array = _field(9)
	rows[4] = "....#...."
	var w := _ruin(rows, "mezarlik", 8.0, [["sutun", 0.0, 0.0, 20.0]])
	var ruin: Node3D = w["ruin"]
	var grid: RefCounted = w["room"].grid
	var prop: Dictionary = w["room"].painted.props.values()[0][0]
	ruin.breakables.strike(Vector3(-1, 0, 0), 1.0, 60.0, Vector3(-3, 0, 0), true)
	check(not prop.has("can"), "hafif darbe sütunu yıpratmamalı")
	ruin.breakables.strike(Vector3(-1, 0, 0), 1.0, 60.0, Vector3(-3, 0, 0))
	check(prop.has("can") and not prop.has("kirik"), "ilk ağır darbede ayakta kalmalı")
	w["player"].position = Vector3(1.9, 0, 0)
	ruin.breakables.strike(Vector3(-1, 0, 0), 1.0, 60.0, Vector3(-3, 0, 0))
	check(prop.has("kirik"), "ikinci ağır darbede kırılmalı")
	_run(ruin, 0.8)
	check(w["player"].health.hp == 1000.0, "uyarı bitmeden vurdu")
	_run(ruin, 2.0)
	check(w["player"].health.hp < 1000.0, "darbenin aksine devrilip vurmalı")
	check(w["room"].is_blocked(Vector3.ZERO), "dibi yolu kesmeyi sürdürmeli")
	check(grid.is_connected_without([] as Array[int]), "yol kopmamalı")
	check(ruin.topple.list.is_empty() and ruin.debris.resting.size() + ruin.debris.flying.size() > 5, "parçalar kalmalı")
	# Bölge yeniden kurulunca iz kalmaz.
	w["room"].build(rows, _karo_cfg(), 8.0, 6, "mezarlik")
	check(ruin.debris.resting.is_empty() and ruin.traces.is_empty() and ruin.fallers.list.is_empty() and w["room"].painted.props.is_empty(), "yıkıntı temizlenmeli")
	# Kasabada yıkım yoktur.
	w["room"].build(rows, _karo_cfg(), 0.0, 6, "kasaba")
	check(not ruin.alive, "kasabada yıkım olmamalı")
	_end(w)

func test_kucuk_susler_ve_isiklar() -> void:
	var w := _ruin(_field(9), "mezarlik", 0.0, [["mumlar", 1.0, 1.0, 0.0], ["fener", -3.0, 1.0, 0.0], ["mezar_1", 3.0, -3.0, 0.0]])
	var ruin: Node3D = w["ruin"]
	var painted: Node3D = w["room"].painted
	var shot := {"pos": Vector3(1.0, 0.8, 1.0), "vel": Vector3(10, 0, 0)}
	ruin.breakables.bolt(shot)
	check(painted.props[painted.layers.cell_of(Vector3(1, 0, 1))][0].has("sonuk"), "mermi mumu söndürmeli")
	var lamp: Dictionary = painted.lanterns[0]
	ruin.breakables.strike(Vector3(-3, 0, 1), 1.0, 90.0, Vector3(-5, 0, 1))
	_run(ruin, 0.4)
	check(lamp["acik"], "fener düşerken hâlâ yanmalı")
	_run(ruin, 4.0)
	check(not lamp["acik"], "devrilen fener sönmeli")
	painted.draw(w["room"].tile_at(Vector3(-3, 0, 1)), Vector3(-3, 0, 1), true, 0.0)
	check(not lamp["acik"], "karosu geri gelen kırık fener yanmamalı")
	ruin.links._skill(Vector3(3, 0, -3), 2.0, "patlama")
	check(painted.props[painted.layers.cell_of(Vector3(3, 0, -3))][0].has("kirik"), "yetenek mezar taşını kırmalı")
	_end(w)

func test_yikim_tohumla_ayni() -> void:
	var seen: Array = []
	for n in 2:
		var w := _ruin(_field(10))
		w["ruin"].reset(42)
		w["ruin"].links._trap(Vector3.ZERO, "TRP_001", 5)
		w["ruin"].fallers.drop_near(Vector3.ZERO, [1.0, 4.0])
		_run(w["ruin"], 3.0)
		seen.append([w["ruin"].debris.pos.duplicate(), w["ruin"].traces.size()])
		_end(w)
	check(str(seen[0]) == str(seen[1]), "aynı tohum aynı yıkım olmalı")

func test_boss_evreleri_arenayi_yikar() -> void:
	var db := _db()
	var a := _furnished(db, "MAP_008", 3)
	var w := _ruin(a["rows"], "arena", 7.0, a["sus"])
	var ruin: Node3D = w["ruin"]
	w["swarm"].defs["BOS_001"] = db.get_data("BOS_001")
	w["swarm"].spawn("BOS_001", Vector3(0, 0, -4), 0.0)
	var room: Node3D = w["room"]
	ruin.links._stage(2)
	_run(ruin, 9.0)
	var dark: int = room.painted.lanterns.filter(func(l: Dictionary) -> bool: return not l["acik"]).size()
	check(dark >= 3 and dark < room.painted.lanterns.size(), "2. evrede fenerlerin bir kısmı devrilmeli: %d" % dark)
	var drops := [0]
	ruin.fallers.landed.connect(func(_p: Dictionary) -> void: drops[0] += 1)
	ruin.links._stage(3)
	_run(ruin, 9.0, func() -> void: room._process(1.0 / 60.0))
	check(drops[0] >= 5, "3. evrede taş yağmalı: %d" % drops[0])
	check(room.grid.is_connected_without([] as Array[int]), "arena tek parça kalmalı")
	a["room"].free()
	_end(w)
	db.free()

## Her türün kendi kırılışı çalışır; yol kesen yine keser, yıkıntı bağlantıyı bozmaz.
func test_her_sus_kirilir() -> void:
	var db := _db()
	for id: String in ["MAP_007", "MAP_009"]:
		var a := _furnished(db, id, 2)
		var w := _ruin(a["rows"], db.get_data(id)["gorunum"], 0.0, a["sus"])
		var ruin: Node3D = w["ruin"]
		var solid: int = Array(w["room"].grid.state).count(TileGrid.SUTUN)
		var kinds := {}
		for list: Array in w["room"].painted.props.values().duplicate():
			for prop: Dictionary in list:
				var kind: String = ruin.breakables.kind_of(prop)
				if kind != "" and ruin.inside(prop["at"]):
					ruin.breakables.hit(prop, 999.0, Vector3.RIGHT)
					kinds[kind] = kinds.get(kind, []) + [prop]
		_run(ruin, 5.0)
		for kind: String in kinds:
			check(kinds[kind].all(func(p: Dictionary) -> bool: return p.has("kirik")), "%s: %s kırılmadı" % [id, kind])
		for kind: String in (["duvar", "lahit", "sutun", "vazo", "mumlar", "fener"] if id == "MAP_007" else ["melek", "agac", "sutun_kirik", "mezar"]):
			check(kinds.has(kind), "%s: %s sınanmadı" % [id, kind])
		check(Array(w["room"].grid.state).count(TileGrid.SUTUN) == solid, id + ": dolu karolar dolu kalmalı")
		check(w["room"].grid.is_connected_without([] as Array[int]), id + ": yol kopmamalı")
		ruin.links._ram(Vector3.ZERO, Vector3.RIGHT)
		a["room"].free()
		_end(w)
	db.free()

## Açılış sahnesi (T-F17): ilk sahne odur, yazıları vardır, ısıttığı katmanlar yerinde.
func test_acilis_sahnesi() -> void:
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://game/scenes/boot.tscn", "ilk sahne açılış değil")
	check(ResourceLoader.exists("res://game/scenes/boot.tscn"), "açılış sahnesi yok")
	var text := FileAccess.get_file_as_string("res://localization/metin.csv")
	for key: String in ["UI_BOOT_PAINT", "UI_BOOT_BEASTS", "UI_BOOT_TOWN", "UI_BOOT_LANTERNS"]:
		check(text.contains(key + ","), key + " yazısı yok")
	check(FileAccess.get_file_as_string("res://game/scripts/core/boot.gd").contains("Warm.run("), "açılış çizim türlerini ısıtmıyor")

