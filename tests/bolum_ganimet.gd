extends RefCounted
## T-F09 ve T-F10 sınamaları: çarpma, ölüm, kayıt, görev, eşya, savaş. `t`: tests/run.gd (check ve kurucular).

var t: Object

func test_carpma_yolu_kapatmaz() -> void:
	var db: Node = t._db()
	var finder: GDScript = load("res://game/scripts/map/path_finder.gd")
	for id: String in ["MAP_001", "MAP_007", "MAP_009"]:
		for s in 5:
			var a: Dictionary = t._furnished(db, id, s)
			var room: Node3D = a["room"]
			room.build(a["rows"], t._karo_cfg(), 0.0, 1, db.get_data(id)["gorunum"])
			room.painted.furnish(a["sus"])
			var bad := 0
			for tile: int in room.grid.state.size():
				if room.solids._floor(tile) and not room.solids.passable(tile):
					bad += 1
			t.check(bad == 0, "%s tohum %d: %d karo kapandı" % [id, s, bad])
			t.check(room.solids.count() > 10, "%s tohum %d: çarpan süs yok" % [id, s])
			# Fareyle yürüyen kahraman girişten çıkışa takılmadan varır.
			var p: Node = t._player()
			p.half_extent = 100.0
			p.half_depth = 100.0
			p.ground = room
			p.is_blocked = room.is_blocked
			p.solids = room.solids
			p.position = room.tile_center(a["start"])
			var goal: Vector3 = room.tile_center(a["exit"])
			var deepest := 0.0
			var frames := 0
			var next := p.position as Vector3
			while p.position.distance_to(goal) > 0.4 and frames < 60 * 90:
				# Oyundaki gibi: yol 0,15 sn'de bir ya da durağa varınca yeniden aranır.
				if frames % 9 == 0 or next.distance_to(p.position) < 0.2:
					next = finder.next_point(room, p.position, goal)
				frames += 1
				var way := Vector2(next.x - p.position.x, next.z - p.position.z)
				p.step(1.0 / 60.0, way.normalized() if way.length() > 0.05 else Vector2.ZERO, false)
				var inside: Dictionary = room.solids.hit(p.position, -0.12)
				if not inside.is_empty():
					deepest += 1.0
			t.check(p.position.distance_to(goal) <= 0.4, "%s tohum %d: çıkışa varamadı (%s, hedef %s)" % [id, s, p.position, goal])
			t.check(p.health.hp == p.health.max_hp, "%s tohum %d: süs boşluğa itti" % [id, s])
			t.check(deepest < 4, "%s tohum %d: süsün içinden geçti (%d kare)" % [id, s, deepest])
			p.free()
			room.free()
	db.free()

# --- Çarpma, ölüm, kayıt, görev (T-F09) ---

func _bag(l: RefCounted) -> RefCounted:
	var inv: RefCounted = t._inventory(l)
	var db: Node = t._db()
	inv.words = db.read_json("res://data/run_sozleri.json")["sozler"]
	for id: String in ["SET_001", "SET_002", "SET_003", "SET_004"]:
		inv.sets[id] = db.get_data(id)
	db.free()
	return inv

func _prices() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]

func _item(id: String, rarity := "siradan", affixes: Array = [], extra: Dictionary = {}) -> Dictionary:
	var out := {"item": id, "nadirlik": rarity, "ekler": affixes, "tanimli": true}
	out.merge(extra)
	return out

func test_carpma_kaydirir_ve_kirilinca_gecilir() -> void:
	var w: Dictionary = t._ruin(t._field(8), "mezarlik", 0.0, [["mezar_1", 1.0, 0.0, 0.0], ["fener", -3.0, 0.0, 0.0]])
	var room: Node3D = w["room"]
	var p: Node3D = w["player"]
	p.ground = room
	p.is_blocked = room.is_blocked
	p.solids = room.solids
	p.position = Vector3(1.0, 0, 2.0)
	for n in 60:
		p.step(1.0 / 60.0, Vector2.UP, false)
	t.check(room.solids.hit(p.position, -0.1).is_empty(), "taşın içinde kaldı: %s" % p.position)
	# Atılırken üstünden geçilir.
	p.position = Vector3(1.0, 0, 1.0)
	p.facing = Vector2.UP
	p.cooldown_left = 0.0
	p.step(0.17, Vector2.ZERO, true)
	t.check(p.position.z < -1.0 and absf(p.position.x - 1.0) < 0.01, "atılırken taşa takıldı: %s" % p.position)
	var grave: Dictionary = room.solids.hit(Vector3(1, 0, 0))
	t.check(not grave.is_empty(), "mezar taşı durdurmalı")
	w["ruin"].breakables.hit(grave["prop"], 999.0, Vector3.RIGHT)
	t.check(room.solids.hit(Vector3(1, 0, 0)).is_empty(), "kırılan taş artık durdurmamalı")
	# Canavar da dolaşır; arkasında takılı kalmaz.
	var s: RefCounted = w["swarm"]
	s.solids = room.solids
	s.spawn("ENM_001", Vector3(-3, 0, -3), 0.0)
	for n in 240:
		s.tick(1.0 / 60.0, Vector3(-3, 0, 3), 0.0)
	t.check(s.pos[0].z > 1.0, "canavar fenere takıldı: %s" % s.pos[0])
	t._end(w)

func test_cokme_kurali_suslerle_bozulmaz() -> void:
	var db: Node = t._db()
	for s in 3:
		var a: Dictionary = t._furnished(db, "MAP_001", s)
		var room: Node3D = a["room"]
		room.build(a["rows"], t._karo_cfg(), 8.0, s, "mezarlik")
		room.painted.furnish(a["sus"])
		for n in 40:
			room.grid.try_collapse(room.grid.rng.randi_range(0, room.grid.state.size() - 1))
			room.grid.tick(1.0)
			t.check(room.grid.is_connected_without([] as Array[int]), "çökmede yol koptu")
		# Her açık karo komşusuna geçit verdiği için kalan sağlam karolar yürünebilir tek parçadır.
		for tile: int in room.grid.state.size():
			if room.solids._floor(tile):
				t.check(room.solids.passable(tile), "karo %d süsle kapalı" % tile)
		room.free()
	db.free()

func test_kasaba_suslere_carpar_yollar_acik() -> void:
	var db: Node = t._db()
	var plan: Dictionary = db.read_json("res://data/kasaba.json")
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	room.build(plan["izgara"], t._karo_cfg(), 0.0, 1, plan["gorunum"])
	room.painted.furnish(plan["sus"])
	var finder: GDScript = load("res://game/scripts/map/path_finder.gd")
	for n in range(1, 5):
		var spot: Array = db.get_data("NPC_%03d" % n)["konum"]
		room.solids.add(Vector3(spot[0], 0, spot[1]), 0.42)
	for n in range(1, 5):
		var spot: Array = db.get_data("NPC_%03d" % n)["konum"]
		var goal := Vector3(spot[0], 0, spot[1])
		var p: Node = t._player()
		p.half_extent = 11.5
		p.half_depth = 11.5
		p.ground = room
		p.is_blocked = room.is_blocked
		p.solids = room.solids
		p.position = Vector3(0, 0, 6)
		var frames := 0
		while p.position.distance_to(goal) > 1.4 and frames < 600:
			frames += 1
			var next: Vector3 = finder.next_point(room, p.position, goal)
			p.step(1.0 / 60.0, Vector2(next.x - p.position.x, next.z - p.position.z).normalized(), false)
		t.check(frames < 600, "NPC_%03d yanına varılamadı: %s" % [n, p.position])
		p.free()
	t.check(not room.solids.hit(Vector3(-1, 0, -5)).is_empty(), "kuyu durdurmalı")
	room.free()
	db.free()

const PATH := "user://test_kadro.json"

func _clean() -> void:
	var save: GDScript = load("res://game/scripts/core/save.gd")
	save.erase(PATH)
	if FileAccess.file_exists("user://test_kadro_v1.json"):
		DirAccess.remove_absolute("user://test_kadro_v1.json")

func test_eski_tek_kahraman_yeni_bicime_gecer() -> void:
	_clean()
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/kayitlar/v1.json"))
	old["kahraman"]["sandik"] = [{"esya": _item("ITM_003"), "x": 0, "y": 0}]
	FileAccess.open(PATH, FileAccess.WRITE).store_string(JSON.stringify(old))
	var data: Dictionary = save.read(PATH)
	t.check(int(data["save_version"]) == 3 and data["kahraman"]["ad"] == "Courier" and int(data["kahraman"]["seviye"]) == 4, "geçiş: %s" % str(data).left(200))
	t.check(data["kahraman"]["sandik"].size() == 1, "sandık kayboldu")
	t.check(FileAccess.file_exists("user://test_kadro_v1.json"), "eski dosyanın kopyası durmalı")
	var b: RefCounted = t._book()
	var inv: RefCounted = _bag(t._loot())
	var stash: RefCounted = _bag(t._loot())
	save.apply(data, b.hero, inv, b, stash)
	t.check(inv.gold == 120 and inv.bag.size() == 1 and stash.bag.size() == 1 and b.hero.title == "Courier", "v1 içeriği")
	t.check(save.write(save.snapshot(b.hero, inv, b, "t", stash), PATH), "yazılamadı")
	var all: Dictionary = roster.read(PATH)
	t.check(all["kahramanlar"].size() == 1 and all["sandik"].size() == 1 and not all["kahramanlar"][0].has("sandik"), "ortak sandık")
	_clean()

func test_v2_kaydi_acilir() -> void:
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var data: Dictionary = save.read("res://tests/kayitlar/v2.json")
	var b: RefCounted = t._book()
	var inv: RefCounted = _bag(t._loot())
	var stash: RefCounted = _bag(t._loot())
	save.apply(data, b.hero, inv, b, stash)
	t.check(b.hero.title == "Maren" and b.hero.level == 9 and stash.bag.size() == 1, "v2 seçili kahraman: %s" % b.hero.title)
	t.check(inv.equipped["silah"]["yuvalar"] == ["ITM_100", ""], "yuvadaki bilinmeyen taş boş yuva olmalı: %s" % str(inv.equipped["silah"]))

func test_cok_kahraman_birbirine_karismaz() -> void:
	_clean()
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	t.check(save.read(PATH).is_empty(), "kayıt yokken boş dönmeli")
	t.check(roster.clean_name("  M4aren!! O'Dell uzun ad ") == "Maren O'Dell u", "ad temizliği: '%s'" % roster.clean_name("  M4aren!! O'Dell uzun ad "))
	var first: int = roster.create("Maren", "CHR_001", PATH)
	t.check(save.read(PATH).is_empty() and save.active_name(PATH) == "Maren", "yeni kahraman boş başlar")
	var b: RefCounted = t._book()
	var inv: RefCounted = _bag(t._loot())
	var stash: RefCounted = _bag(t._loot())
	inv.gold = 11
	stash.add(_item("ITM_003"))
	save.write(save.snapshot(b.hero, inv, b, "t", stash), PATH)
	var second: int = roster.create("Tobias", "CHR_001", PATH)
	inv.gold = 77
	save.write(save.snapshot(b.hero, inv, b, "t", stash), PATH)
	t.check(int(save.read(PATH)["kahraman"]["altin"]) == 77 and save.active_name(PATH) == "Tobias", "ikinci kahraman")
	roster.select(first, PATH)
	t.check(int(save.read(PATH)["kahraman"]["altin"]) == 11 and save.read(PATH)["kahraman"]["sandik"].size() == 1, "ilk kahraman bozuldu")
	roster.remove(first, PATH)
	t.check(int(roster.read(PATH)["secili"]) == second and roster.read(PATH)["sandik"].size() == 1, "silince kalan seçilmeli, sandık durmalı")
	for n in 12:
		roster.create("Kahraman", "CHR_001", PATH)
	t.check(roster.read(PATH)["kahramanlar"].size() == 8, "en çok sekiz")
	save.hold = true
	t.check(not save.write(save.snapshot(b.hero, inv, b, "t", stash), PATH), "seçim beklerken yazılmamalı")
	save.hold = false
	_clean()
	# Verisi olmayan sınıf seçilemez; açılırsa Kurye olur.
	roster.create("Wilda", "CHR_099", PATH)
	t.check(save.active_class(PATH) == "CHR_001", "eksik sınıf")
	_clean()


func test_olunce_bolge_kalir() -> void:
	# Ölüm bölgeyi yeniden kurmaz: sahne yeniden yüklenmez, `load_map` çağrılmaz.
	var fall := FileAccess.get_file_as_string("res://game/scripts/core/fall.gd")
	var end := FileAccess.get_file_as_string("res://game/scripts/ui/end_screen.gd")
	t.check(not fall.contains("load_map") and not end.contains("reload_current_scene"), "ölüm bölgeyi silmemeli")
	t.check(FileAccess.get_file_as_string("res://game/scripts/town/town.gd").contains("fallen != main.map_id"), "arenaya dönüş yolu")

func test_yan_gorevler() -> void:
	var q: RefCounted = load("res://game/scripts/quests/quests.gd").new()
	var db: Node = t._db()
	for id: String in ["QST_005", "QST_006", "QST_007", "QST_008"]:
		q.defs[id] = db.get_data(id)
		t.check(TranslationServer.translate(id + "_DONE") != id + "_DONE", id + " sonu yazılmamış")
	db.free()
	var l: RefCounted = t._loot()
	var inv: RefCounted = _bag(l)
	var h: RefCounted = t._hero()
	q.on_found("QST_005")
	t.check(q.status("QST_005") == "yok", "alınmadan bulunmaz")
	q.accept("QST_005")
	t.check(q.wanted("MAP_009") == {"QST_005": 1} and q.wanted("MAP_001").is_empty(), "aranan yer")
	q.on_found("QST_005")
	t.check(q.status("QST_005") == "hazir" and q.mark_of("NPC_002") == "?" and q.offer_of("NPC_001") != "QST_005", "mektup sahibine gider")
	t.check(q.turn_in("QST_005", h, inv, l) and inv.bag[0]["esya"]["nadirlik"] == "buyulu", "mektup ödülü")
	q.accept("QST_007")
	for n in 3:
		t.check(q.wanted("MAP_009")["QST_007"] == 3 - n, "kalan mum")
		q.on_found("QST_007")
	t.check(q.turn_in("QST_007", h, inv, l) and h.points == 3, "mum ödülü")
	q.accept("QST_006")
	q.on_found("QST_006")
	t.check(q.turn_in("QST_006", h, inv, l) and inv.bag.any(func(e: Dictionary) -> bool: return e["esya"]["item"] == "ITM_117"), "lamba ödülü")
	q.accept("QST_008")
	q.place = "MAP_007"
	q.on_kill("ENM_003", false)
	t.check(q.progress("QST_008") == 0, "başka bölgede sayılmaz")
	q.place = "MAP_001"
	for n in 8:
		q.on_kill("ENM_003", false)
	t.check(q.turn_in("QST_008", h, inv, l) and inv.items[inv.bag[-1]["esya"]["item"]]["yuva"] == "tas", "taş ödülü")

# --- Eşya (T-F10) ---

func test_sartlar() -> void:
	var inv: RefCounted = _bag(t._loot())
	var h: RefCounted = t._hero()
	inv.wearer = h
	var plate := _item("ITM_067") # Tabut Zırhı: güç 15, seviye 5.
	t.check(inv.needs(plate) == {"seviye": 5, "guc": 15}, "şart: %s" % str(inv.needs(plate)))
	inv.add(plate)
	h.level = 5
	h.spent["guc"] = 14
	t.check(not inv.equip(0), "güç yetmeden kuşanıldı")
	h.spent["guc"] = 15
	h.level = 4
	t.check(not inv.equip(0), "seviye yetmeden kuşanıldı")
	h.level = 5
	t.check(inv.equip(0) and inv.totals()["savunma"] == 7.0, "şart tutunca kuşanılmalı")
	h.spent["guc"] = 0
	t.check(inv.totals().is_empty() and inv.equipped.has("zirh"), "puan sıfırlanınca eşya durur, güç vermez")
	t.check(inv.needs(_item("ITM_009", "buyulu", [["AFX_009", 0.2]]))["seviye"] == 8, "ekin istediği seviye")
	# Eski eşyalar şartsızdır: eski kayıtta kuşanılan hiçbir şey düşmez.
	h.level = 1
	for n in range(1, 23):
		t.check(inv.usable(_item("ITM_%03d" % n)), "ITM_%03d eski kayıtta kullanılmaz olur" % n)

func test_ek_cekme_kurallari() -> void:
	var l: RefCounted = t._loot()
	var seen := {}
	for ilvl: int in [1, 3, 6, 10, 16, 25, 34, 50]:
		for rarity: String in ["buyulu", "nadir"]:
			for n in 150:
				var item: Dictionary = l.make_item(rarity, ilvl)
				var data: Dictionary = l.items[item["item"]]
				t.check(int(data["seviye"]) <= ilvl and not data.has("sabit") and data.has("temel"), "seviye üstü taban: %s" % item["item"])
				var groups := {}
				var sides := {"on": 0, "son": 0}
				for rolled: Array in item["ekler"]:
					var a: Dictionary = l.affixes[rolled[0]]
					seen[rolled[0]] = true
					t.check(not groups.has(a["grup"]), "aynı gruptan iki ek: %s" % str(item["ekler"]))
					groups[a["grup"]] = true
					sides[a["tur"]] += 1
					t.check(int(a["seviye"]) <= ilvl and (a["yuvalar"] as Array).has(data["yuva"]), "yanlış ek %s" % rolled[0])
					t.check(rolled[1] >= float(a["min"]) - 0.001 and rolled[1] <= float(a["max"]) + 0.001 and rolled[1] != 0.0, "değer %s" % str(rolled))
				var limit := 1 if rarity == "buyulu" else 2
				t.check(sides["on"] <= limit and sides["son"] <= limit and item["ekler"].size() >= 1, "ön/son ek sayısı")
				if item.has("yuvalar"):
					t.check(item["yuvalar"].size() <= int(data["yuva_sayisi"]), "yuva sayısı")
	t.check(seen.size() == l.affixes.size(), "hiç çıkmayan ek var: %d" % seen.size())

func test_her_esyanin_yazisi_tam() -> void:
	var l: RefCounted = t._loot()
	var inv: RefCounted = _bag(l)
	var text: GDScript = load("res://game/scripts/items/item_text.gd")
	var names := {}
	for id: String in l.items:
		var item := _item(id, "benzersiz" if l.items[id].has("sabit") else "siradan")
		var all: String = text.title(item) + "\n" + text.kind_line(item, inv) + "\n" + text.lines(item, inv) + "\n" + text.lore(item)
		t.check(not all.contains("UI_") and not all.contains("{") and not all.contains("_LORE") and text.lore(item).length() > 10, "%s yazısı eksik: %s" % [id, all])
		t.check(not names.has(text.title(item)), "iki eşyanın adı aynı: " + text.title(item))
		names[text.title(item)] = true
	var magic := _item("ITM_009", "buyulu", [["AFX_001", 0.1], ["AFX_040", 0.03]], {"seviye": 5})
	t.check(text.title(magic) == "Mighty Lantern Staff of the Keen Eye", "ekli ad: " + text.title(magic))

func test_yuva_tas_ve_soz() -> void:
	var sockets: GDScript = load("res://game/scripts/items/sockets.gd")
	var inv: RefCounted = _bag(t._loot())
	var prices := _prices()
	var staff := _item("ITM_009")
	inv.add(staff)
	t.check(not sockets.open(inv, staff, prices), "parasız yuva")
	inv.gold = 1000
	t.check(sockets.open(inv, staff, prices) and inv.gold == 910 and sockets.open(inv, staff, prices) and inv.gold == 730, "yuva ücreti: %d" % inv.gold)
	t.check(not sockets.open(inv, staff, prices), "taban sınırı 2 yuva")
	inv.add({"item": "ITM_082", "nadirlik": "tas", "ekler": [], "tanimli": true})
	t.check(not inv.equip(1), "taş kuşanılmaz")
	t.check(sockets.insert(inv, staff, 1) and inv.stats_of(staff)["ates_hasar"] == 2.0 and inv.bag.size() == 1, "taş takma")
	# Aynı taş zırhta can, kalkanda direnç verir.
	t.check(inv.stats_of(_item("ITM_003", "siradan", [], {"yuvalar": ["ITM_082"]}))["can"] > 0.18, "zırhta taş")
	t.check(inv.stats_of(_item("ITM_010", "siradan", [], {"yuvalar": ["ITM_082"]})).has("direnc_ates"), "kalkanda taş")
	for word: Dictionary in inv.words:
		t.check((word["runler"] as Array).size() >= 2, "söz en az iki rün")
		var slot: String = word["yuvalar"][0]
		var fits: Array = inv.items.keys().filter(func(id: String) -> bool: return inv.items[id]["yuva"] == slot and int(inv.items[id].get("yuva_sayisi", 0)) >= word["runler"].size())
		t.check(not fits.is_empty(), "%s hiçbir tabana sığmaz" % word["anahtar"])
		var item := _item(fits[0], "siradan", [], {"yuvalar": (word["runler"] as Array).duplicate()})
		t.check(sockets.word_of(item, inv.items, inv.words) == word, "%s uyanmadı" % word["anahtar"])
		item["yuvalar"].reverse()
		t.check(sockets.word_of(item, inv.items, inv.words).is_empty(), "%s ters sırada uyandı" % word["anahtar"])
		item["yuvalar"].reverse()
		item["nadirlik"] = "buyulu"
		t.check(sockets.word_of(item, inv.items, inv.words).is_empty(), "söz büyülüde uyanmaz")

func test_uc_tas_birlesir() -> void:
	var sockets: GDScript = load("res://game/scripts/items/sockets.gd")
	var inv: RefCounted = _bag(t._loot())
	inv.gold = 500
	for n in 2:
		inv.add({"item": "ITM_082", "nadirlik": "tas", "ekler": [], "tanimli": true})
	t.check(sockets.combinable(inv).is_empty() and not sockets.combine(inv, "ITM_082", _prices()), "iki taş yetmez")
	inv.add({"item": "ITM_082", "nadirlik": "tas", "ekler": [], "tanimli": true})
	t.check(sockets.combine(inv, "ITM_082", _prices()) and inv.bag.size() == 1 and inv.bag[0]["esya"]["item"] == "ITM_083" and inv.gold == 440, "birleşme: %s" % str(inv.bag))
	for id: String in inv.items:
		var next: String = inv.items[id].get("ust", "")
		if next != "":
			t.check(inv.items[next]["yuva"] == inv.items[id]["yuva"] and int(inv.items[next]["seviye"]) > int(inv.items[id]["seviye"]), id + " üst taşı yanlış")

func test_canta_toplama() -> void:
	var inv: RefCounted = _bag(t._loot())
	for id: String in ["ITM_001", "ITM_009", "ITM_082", "ITM_003", "ITM_013", "ITM_082"]:
		inv.add(_item(id))
	inv.place(0, 9, 3)
	inv.place(3, 6, 1)
	t.check(inv.sort() and inv.bag.size() == 6 and inv.bag[0]["esya"]["item"] == "ITM_003" and inv.bag[0]["x"] == 0, "toplama: %s" % str(inv.bag))
	var cells := {}
	for e: Dictionary in inv.bag:
		var size: Vector2i = inv.size_of(e["esya"])
		for x in size.x:
			for y in size.y:
				t.check(not cells.has(Vector2i(e["x"] + x, e["y"] + y)), "üst üste bindi")
				cells[Vector2i(e["x"] + x, e["y"] + y)] = true

func test_karsilastirma() -> void:
	var inv: RefCounted = _bag(t._loot())
	var text: GDScript = load("res://game/scripts/items/item_text.gd")
	var rows: Array = text.compare(_item("ITM_052"), _item("ITM_009"), inv)
	var by := {}
	for row: Dictionary in rows:
		by[row["stat"]] = row
	t.check(by["silah_hasari"]["fark"] == -1.0 and not by["silah_hasari"]["iyi"] and by["bekleme"]["iyi"] and by["mana"]["iyi"], "fark: %s" % str(rows))

func test_dukkan_ve_kumar() -> void:
	var trade: GDScript = load("res://game/scripts/items/trade.gd")
	var l: RefCounted = t._loot()
	var inv: RefCounted = _bag(l)
	var prices := _prices()
	var early: Array = trade.restock(l, prices, 1)
	t.check(early.size() == 4 and early.all(func(i: Dictionary) -> bool: return i["tanimli"] and int(l.items[i["item"]]["seviye"]) <= 2), "ilk seviyede dükkân")
	t.check(trade.gamble(inv, l, "yuzuk", prices, 5).is_empty() and inv.bag.is_empty(), "parasız kumar")
	inv.gold = 100000
	for n in 24:
		var item: Dictionary = trade.gamble(inv, l, "yuzuk", prices, 5)
		t.check(l.items[item["item"]]["yuva"] == "yuzuk" and not item["tanimli"] or item["nadirlik"] == "siradan", "kumar yuvası")
	t.check(inv.gold < 100000 - 24 * 320, "kumar bedava olmasın")
	t.check(trade.sell_price(_item("ITM_009", "nadir", [], {"seviye": 10}), prices) > trade.sell_price(_item("ITM_009", "nadir"), prices), "seviyeli eşya pahalı")

# --- Savaş ---

func _war(monsters := 1) -> Dictionary:
	var s: RefCounted = t._kinds()
	for n in monsters:
		s.spawn("ENM_003", Vector3(-3 - n * 1.5, 0, 0), 0.0)
		s.hp[n] = 1000.0
	var blows: RefCounted = load("res://game/scripts/combat/blows.gd").new()
	var powers: RefCounted = load("res://game/scripts/combat/powers.gd").new()
	var stats: RefCounted = load("res://game/scripts/player/stats.gd").new()
	var vitals: RefCounted = load("res://game/scripts/player/health.gd").new()
	vitals.setup(100.0)
	vitals.setup_mana(50.0, 0.0)
	for part: RefCounted in [blows, powers]:
		part.stats = stats
		part.vitals = vitals
		part.swarm = s
		part.rng.seed = 4
	blows.cfg = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["savas"]
	s.defs = s.defs.duplicate(true) # Dirençsiz hedef: kurallar yalın görünsün.
	s.defs["ENM_003"].erase("direnc")
	blows.powers = powers
	return {"swarm": s, "blows": blows, "powers": powers, "stats": stats, "vitals": vitals}

func _hit(w: Dictionary, damage := 10.0, order := 0) -> float:
	var before: float = w["swarm"].hp[0]
	w["blows"].strike(0, {"damage": damage, "sira": order})
	return before - w["swarm"].hp[0]

func test_kritik() -> void:
	var w := _war()
	t.check(is_equal_approx(_hit(w), 10.0), "eşyasız kritik olmaz")
	w["stats"].gear = {"kritik": 5.0, "kritik_hasar": 0.5}
	t.check(is_equal_approx(w["blows"].crit_chance(), 0.6), "kritik üst sınırı")
	var total := 0.0
	for n in 400:
		total += _hit(w)
		w["swarm"].hp[0] = 1000.0
	t.check(absf(total / 4000.0 - 1.6) < 0.1, "kritik ortalaması: %f" % (total / 4000.0))

func _wait(s: RefCounted, seconds: float) -> void:
	for n in int(seconds * 60.0) + 1:
		for i in range(s.count() - 1, -1, -1):
			if not s.fx[i].is_empty():
				s.Harm.tick(s, i, 1.0 / 60.0)

func test_oge_hasari_ve_direnc() -> void:
	var w := _war()
	var s: RefCounted = w["swarm"]
	s.defs = s.defs.duplicate(true)
	s.defs["ENM_003"]["direnc"] = {"ates": 0.3, "buz": -0.25}
	w["stats"].gear = {"ates_hasar": 10.0}
	# Ateşe %30 dirençli: 10 + 7; yanık 10 x 0,4, o da dirençten geçer.
	t.check(is_equal_approx(_hit(w), 17.0), "ateş")
	var before: float = s.hp[0]
	_wait(s, 3.2)
	t.check(absf(before - s.hp[0] - 10.0 * 0.4 * 0.7) < 0.15, "yanık toplamı: %f" % (before - s.hp[0]))
	t.check(s.fx[0].is_empty(), "yanık bitmeli")
	w["stats"].gear = {"zehir_hasar": 10.0}
	t.check(is_equal_approx(_hit(w), 10.0), "zehir anında vurmaz")
	before = s.hp[0]
	_wait(s, 5.2)
	t.check(absf(before - s.hp[0] - 10.0) < 0.4, "zehir toplamı: %f" % (before - s.hp[0]))
	w["stats"].gear = {"isik_hasar": 10.0}
	_hit(w)
	t.check(is_equal_approx(_hit(w), 20.0 * 1.15), "zayıflayan canavar sonraki darbeden daha çok alır")
	s.fx[0].clear()
	# Üşüyen canavar yavaşlar, soğuk birikince donar.
	w["stats"].gear = {"buz_hasar": 4.0}
	t.check(is_equal_approx(_hit(w), 15.0), "buz")
	t.check(is_equal_approx(s.Status.pace(s.fx[0]), 0.75), "üşüme")
	for n in 4:
		_hit(w)
	t.check(s.fx[0].has("donma"), "beşinci soğuk darbe dondurur: %s" % str(s.fx[0]))
	s.spawn("ENM_001", Vector3(-1, 0, 0), 0.0, -1, 2)
	s.traits[1] = ["atesli"]
	t.check(is_equal_approx(s.Harm.dealt(s, 1, 10.0, "ates"), 2.5), "ateşli benzersiz ateşten korunur")
	# Yanık öldürebilir ve ödül verir.
	var dead := [0]
	s.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: dead[0] += int("yanik" in d["etkiler"]))
	s.fx[0].clear()
	s.hp[0] = 0.5
	s.Harm.afflict(s, 0, "yanik", 4.0, 3.0)
	_wait(s, 0.6)
	t.check(dead[0] == 1, "yanıktan ölüm")

func test_esya_yetenegi_besler() -> void:
	var b: RefCounted = t._book()
	b.gear_rules = {"yetenek_oge": 0.02, "yetenek_oge_en_cok": 0.5}
	b.ranks["SKL_002"] = 1
	var plain: float = b.vigor("SKL_002")
	b.stats.gear = {"ates_hasar": 10.0, "buz_hasar": 50.0, "yetenek_hasar": 0.5, "yetenek_bekleme": -0.9}
	t.check(is_equal_approx(b.vigor("SKL_002"), plain * 1.5 * 1.2), "yetenek hasarı ve kendi öğesi: %f" % b.vigor("SKL_002"))
	t.check(is_equal_approx(b.wait_of("SKL_002"), float(b.skills["SKL_002"]["bekleme"]) * 0.4), "beklemenin tabanı")

func test_kahramanin_direnci_blogu_ve_dolumu() -> void:
	var h: RefCounted = load("res://game/scripts/player/health.gd").new()
	h.setup(100.0)
	h.setup_mana(50.0, 0.0)
	h.resist = {"ates": 0.5, "isik": 0.9}
	h.damage(20.0, 0.0, false, "ates")
	t.check(h.hp == 90.0, "direnç")
	h.damage(20.0, 0.0, false, "isik")
	t.check(h.hp == 85.0, "direnç en çok yüzde 75")
	h.hp = 100.0
	# Gözcü'nün mermisi ışıktır: darbenin türü kahramana ulaşır.
	var s: RefCounted = t._kinds()
	s.spawn("ENM_002", Vector3(-6, 0, 0), 0.0)
	var hit := 0.0
	for n in 360:
		hit = maxf(hit, s.tick(1.0 / 60.0, Vector3.ZERO, 0.0))
		if hit > 0.0:
			break
	t.check(is_equal_approx(hit, float(s.defs["ENM_002"]["hasar"])) and s.blow["tur"] == "isik", "Gözcü ışıkla vurur: %f %s" % [hit, str(s.blow)])
	h.block = 1.0
	var held := [0]
	h.blocked.connect(func(_a: float) -> void: held[0] += 1)
	h.damage(30.0, 0.5)
	t.check(h.hp == 100.0 and held[0] == 1, "blok")
	h.invulnerable = 0.0
	h.damage(10.0, 0.0, false, "zehir")
	t.check(h.hp == 90.0 and h.raw == 0.0, "süreli hasar bloklanmaz, dikeni tetiklemez")
	h.hp = 100.0
	h.damage(30.0, 0.5, true)
	t.check(h.hp == 70.0, "düşme bloklanmaz")
	h.block = 0.0
	h.invulnerable = 0.0
	h.recovery = 0.4
	h.armor = 5.0
	h.damage(30.0, 0.5)
	t.check(h.hp == 45.0 and is_equal_approx(h.invulnerable, 0.7) and h.raw == 30.0, "toparlanma ve ham darbe: %f" % h.invulnerable)
	h.hp_regen = 2.0
	h.tick(1.0)
	t.check(h.hp == 47.0, "can dolumu")

func test_calma_diken_ve_oldurme() -> void:
	var w := _war()
	w["vitals"].hp = 50.0
	w["vitals"].mana = 10.0
	w["stats"].gear = {"can_calma": 0.05, "mana_calma": 0.5}
	_hit(w, 100.0)
	t.check(is_equal_approx(w["vitals"].hp, 55.0) and is_equal_approx(w["vitals"].mana, 22.0), "çalma (üst sınır %%12): %f %f" % [w["vitals"].hp, w["vitals"].mana])
	w["stats"].gear = {"yansitma": 0.5}
	w["vitals"].raw = 40.0
	var before: float = w["swarm"].hp[0]
	w["blows"].thorns(w["swarm"].pos[0] + Vector3(0.5, 0, 0), 1.1)
	t.check(is_equal_approx(before - w["swarm"].hp[0], 20.0), "diken")
	w["blows"].thorns(Vector3(8, 0, 8), 1.1)
	t.check(is_equal_approx(before - w["swarm"].hp[0], 20.0), "diken uzağa vurmaz")
	w["stats"].gear = {"oldurme_can": 3.0}
	w["powers"].on_kill(Vector3.ZERO, {"can": 10}, false)
	t.check(is_equal_approx(w["vitals"].hp, 58.0), "öldürme canı")

func test_delen_ve_cift_isik() -> void:
	var s: RefCounted = t._kinds()
	var a: RefCounted = t._arsenal(s)
	for n in 3:
		s.spawn("ENM_003", Vector3(-2 - n * 1.6, 0, 0), 0.0)
	a.stats.gear = {"delme": 1.0}
	a.tick(0.01, Vector3.ZERO)
	for n in 40:
		a.tick(1.0 / 60.0, Vector3.ZERO, false)
	t.check(s.hp[0] < s.hp[2] and s.hp[1] < s.hp[2] and is_equal_approx(s.hp[2], s.full_hp("ENM_003", 0)), "bir canavar delinir: %s" % str(s.hp))
	a.stats.gear = {"mermi_adet": 1.0}
	a.tick(1.0, Vector3.ZERO, false)
	a.tick(0.01, Vector3.ZERO)
	t.check(a.shots.size() == 2, "iki ışık: %d" % a.shots.size())

func test_ozel_gucler() -> void:
	var w := _war(4)
	var p: RefCounted = w["powers"]
	var s: RefCounted = w["swarm"]
	p.active = {"her_ucuncu": {"kat": 2.5}, "durgun": {"sure": 1.0, "hasar": 0.35}, "son_gayret": {"esik": 0.35, "hasar": 0.5}, "hasat": {"basamak": 0.04, "en_cok": 10, "sure": 5.0}}
	t.check(p.scale({"sira": 0}) == 1.0 and p.scale({"sira": 2}) == 2.5, "üçüncü atış")
	p.tick(1.1, Vector3.ZERO, false)
	w["vitals"].hp = 30.0
	for n in 20:
		p.on_kill(Vector3.ZERO, {"can": 10}, false)
	t.check(is_equal_approx(p.scale({"sira": 0}), 1.0 + 0.35 + 0.5 + 0.4), "artışlar toplanır: %f" % p.scale({"sira": 0}))
	p.tick(5.1, Vector3.ZERO, true)
	t.check(p.harvest == 0 and is_equal_approx(p.scale({"sira": 0}), 1.5), "hasat ve durgunluk biter")
	# Zincir ve patlama kuyruktan çalışır.
	p.active = {"zincir": {"sans": 1.0, "adet": 2, "oran": 0.5, "menzil": 4.5}}
	_hit(w, 20.0)
	t.check(s.hp[1] == 1000.0, "zincir hemen vurmamalı")
	p.tick(0.1, Vector3.ZERO, true)
	t.check(is_equal_approx(s.hp[1], 990.0) and is_equal_approx(s.hp[2], 990.0) and s.hp[3] == 1000.0, "zincir: %s" % str(s.hp))
	p.active = {"patlayan_olu": {"sans": 1.0, "oran": 0.5, "yaricap": 2.0}}
	p.on_kill(s.pos[3], {"can": 40, "sampiyon": true}, false)
	p.tick(0.5, Vector3.ZERO, true)
	t.check(is_equal_approx(s.hp[3], 940.0), "patlayan ölü (şampiyon 3 kat can): %f" % s.hp[3])
	p.active = {"donduran": {"sans": 1.0, "sure": 1.2}}
	_hit(w)
	t.check(s.Status.pace(s.fx[0]) == 0.0 and not s.Status.apply({}, "donma", 1.0, 1.2, "boss"), "donma; boss donmaz")
	p.active = {"solgun_cevre": {"yaricap": 3.0, "yavas": 0.3}}
	p.tick(0.3, s.pos[1], true)
	t.check(is_equal_approx(s.Status.pace(s.fx[1]), 0.7), "çevre yavaşlatır")
	p.active = {}
	p.tick(0.3, s.pos[1], true)
	_wait(s, 0.6)
	t.check(not s.fx[1].has("solgun"), "çıkarınca biter")

func test_koruyan_gucler() -> void:
	var w := _war()
	var p: RefCounted = w["powers"]
	var h: RefCounted = w["vitals"]
	h.cheat = p.cheat_death
	h.absorb = p.absorb
	p.active = {"mana_kalkani": {"oran": 0.5, "verim": 2.0}}
	h.damage(40.0, 0.0)
	t.check(h.hp == 80.0 and h.mana == 40.0, "mana kalkanı: %f %f" % [h.hp, h.mana])
	p.active = {"son_nefes": {"bekleme": 90, "can": 0.3}}
	var dead := [0]
	h.died.connect(func() -> void: dead[0] += 1)
	h.damage(500.0, 0.0)
	t.check(is_equal_approx(h.hp, 30.0) and dead[0] == 0, "son nefes")
	h.damage(500.0, 0.0)
	t.check(dead[0] == 1, "ikincisinde ölür")
	p.active = {"altin_zirh": {"her": 400, "savunma": 1, "en_cok": 12}}
	p.purse = func() -> float: return 2100.0
	t.check(p.gold_armor() == 5.0, "altın zırh")
	p.active = {"kan_bedeli": {"can": 1.0, "hasar": 0.35}}
	h.hp = 1.5
	p.on_volley()
	p.on_volley()
	t.check(h.hp == 1.0, "kan bedeli öldürmez")
	var waves := [0]
	p.wave.connect(func(_a: Vector3, _r: float, _l: String) -> void: waves[0] += 1)
	p.active = {"blok_dalgasi": {"hasar": 18, "yaricap": 2.8}, "atilma_kolisi": {"hasar": 26, "yaricap": 2.2}, "koli_yagmuru": {"her": 2, "hasar": 30, "yaricap": 2.0}}
	p.on_block(w["swarm"].pos[0])
	p.on_dash(w["swarm"].pos[0])
	p.on_kill(w["swarm"].pos[0], {"can": 10}, false)
	p.on_kill(w["swarm"].pos[0], {"can": 10}, false)
	for n in 60:
		p.tick(1.0 / 60.0, Vector3.ZERO, true)
	t.check(waves[0] == 3 and is_equal_approx(w["swarm"].hp[0], 1000.0 - 18.0 - 26.0 - 30.0), "dalgalar: %d, %f" % [waves[0], w["swarm"].hp[0]])

func test_her_guc_bilinir_ve_set_gucu() -> void:
	var l: RefCounted = t._loot()
	var inv: RefCounted = _bag(l)
	var source := ""
	for file: String in ["powers", "powers_late", "powers_final", "war"]:
		source += FileAccess.get_file_as_string("res://game/scripts/combat/%s.gd" % file)
	for id: String in l.items:
		var effect: Dictionary = l.items[id].get("etki", {})
		t.check(effect.is_empty() or source.contains("\"%s\"" % effect["tur"]), "%s gücü yazılmamış" % id)
	for id: String in ["ITM_131", "ITM_132", "ITM_133"]:
		inv.add(_item(id, "set"))
		inv.equip(0)
	t.check(inv.effects().has("patlayan_olu") and is_equal_approx(inv.totals()["oldurme_can"], 3.0), "üç parça gücü: %s" % str(inv.effects()))
	inv.unequip("silah")
	t.check(not inv.effects().has("patlayan_olu"), "iki parçada özel güç olmaz")

func test_dusme_tablosu() -> void:
	var l: RefCounted = t._loot()
	l.level = 6
	var got := {"tas": 0, "run": 0, "ustun": 0, "altin": 0.0}
	for n in 6000:
		for d: Dictionary in l.drops({"tecrube": 1.0}, 0.0):
			if d["tur"] == "altin":
				got["altin"] += d["miktar"]
			elif d["tur"] == "esya":
				var id: String = d["esya"]["item"]
				t.check(int(l.items[id].get("seviye", 1)) <= 8, "bölgeden yüksek eşya %s" % id)
				if got.has(l.items[id]["yuva"]):
					got[l.items[id]["yuva"]] += 1
	t.check(got["tas"] > 40 and got["tas"] < 110 and got["run"] > 25 and got["run"] < 80, "taş ve rün sıklığı: %s" % str(got))
	var plain: float = got["altin"]
	l.gold_find = 1.0
	got["altin"] = 0.0
	for n in 6000:
		for d: Dictionary in l.drops({"tecrube": 1.0}, 0.0):
			if d["tur"] == "altin":
				got["altin"] += d["miktar"]
	t.check(absf(got["altin"] / plain - 2.0) < 0.15, "altın bulma: %f" % (got["altin"] / plain))
	t.check(l.level_of({"guc": 1.6}) == 10 and l.level_of({"guc": 1.0, "esya_seviyesi": 12}) == 12, "bölge seviyesi")
