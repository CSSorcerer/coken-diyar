extends RefCounted
## Oyun sonu (T-F15 D4): katların kuralı, ödül, geçici kayıt, metinler. Akışın bütünü tests/sonrasi_oyun.gd (ayrı süreç).

const Floor := preload("res://game/scripts/endgame/office_floor.gd")
const Loot := preload("res://game/scripts/items/loot.gd")
const Journey := preload("res://game/scripts/core/journey.gd")
const Attempts := preload("res://game/scripts/core/attempts.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const Quests := preload("res://game/scripts/quests/quests.gd")
const MapBuilder := preload("res://game/scripts/map/map_builder.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")

var t: SceneTree ## tests/run.gd
const ORDER := ["SERH_BAKIM", "SERH_KATLAMA", "SERH_TAKSA", "SERH_GECIKME", "SERH_TAAHHUT", "SERH_YAK"]

func _map() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/MAP_020.json"))

func test_serhler_uc_katta_bir_gelir() -> void:
	var cfg: Dictionary = _map()["kademe"]
	t.check(cfg["serhler"].size() == ORDER.size() and ORDER.all(func(id: String) -> bool: return cfg["serhler"].has(id)), "şerh listesi")
	t.check(Floor.notes(ORDER, 2, cfg).is_empty() and Floor.notes(ORDER, 3, cfg) == ["SERH_BAKIM"] and Floor.notes(ORDER, 5, cfg) == ["SERH_BAKIM"], "ilk şerh 3. katta")
	t.check(Floor.notes(ORDER, 9, cfg) == ORDER.slice(0, 3) and Floor.notes(ORDER, 12, cfg) == ORDER.slice(1, 4), "üçten sonra en eskisi düşer")
	t.check(Floor.fresh(ORDER, 6, cfg) == "SERH_KATLAMA" and Floor.fresh(ORDER, 7, cfg) == "", "yeni şerh yalnız geldiği katta yenidir")
	t.check(Floor.notes(ORDER, 60, cfg).size() == 3, "derinde de üç şerh")
	t.check(Floor.landings(0, cfg) == [1] and Floor.landings(2, cfg) == [1] and Floor.landings(3, cfg) == [1, 4] and Floor.landings(7, cfg) == [1, 4, 7], "girişte sorulan katlar: %s" % str(Floor.landings(7, cfg)))

func test_kat_yuzde_on_iki_guclenir() -> void:
	var map := _map()
	var rng := RandomNumberGenerator.new()
	var was := Difficulty.now
	for tier: String in Difficulty.order():
		Difficulty.now = tier
		var before := 0.0
		for n in range(1, 25):
			var plan := Floor.plan(map, n, Floor.notes(ORDER, n, map["kademe"]), rng)
			var power := Difficulty.power(plan)
			t.check(before == 0.0 or absf(power / before - 1.12) < 0.001, "%s %d. kat: %.3f" % [tier, n, power / before])
			t.check(absf(Difficulty.damage_power(plan) - pow(power, 0.66) * Difficulty.value("hasar_kat", 1.0)) < 0.01, "%s hasar gücü" % tier)
			before = power
	Difficulty.now = was
	t.check(map == _map(), "kat kurmak bölgenin verisini bozmamalı")

func test_serh_kati_degistirir() -> void:
	var map := _map()
	var rng := RandomNumberGenerator.new()
	for s in 20:
		rng.seed = s
		t.check(not (Floor.plan(map, 6, ["SERH_KATLAMA"], rng)["dusmanlar"] as Array).has("ENM_036"), "Katlamayınız: göz kırpan canavar olmaz")
		var ash := Floor.plan(map, 9, ["SERH_YAK", "SERH_GECIKME", "SERH_TAAHHUT"], rng)
		t.check((ash["dusmanlar"] as Array).has("ENM_033") and ash["dusmanlar"].size() == 3, "Yakınız: kâtip şart, üç tür")
		t.check(ash["mekanik"].any(func(m: Dictionary) -> bool: return m["tur"] == "kul_yagmuru") and float(ash["cokme_aralik"]) < float(map["cokme_aralik"]) * 0.5 and float(ash["obek"]["sampiyon_sans"]) == 1.0, "şerh haritaya işlemeli")

## Her boydaki kat tek parçadır, başlangıç zeminde durur.
func test_katlar_tek_parca() -> void:
	var db: Node = t._db()
	var map := _map()
	var rooms := {}
	for id: String in map["odalar"]:
		rooms[id] = db.get_data(id)["izgara"]
	var karo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["karo"]
	var rng := RandomNumberGenerator.new()
	for s in 40:
		rng.seed = s
		var plan := Floor.plan(map, 1 + s % 14, [], rng)
		var rows := MapBuilder.build(plan, rooms, s)
		t.check(rows.size() == int(plan["boyut"][1]) * 12 and (rows[0] as String).length() == int(plan["boyut"][0]) * 12, "boy")
		var x := int(plan["baslangic"][0] / 2.0 + rows[0].length() * 0.5)
		var y := int(plan["baslangic"][1] / 2.0 + rows.size() * 0.5)
		t.check(x >= 0 and y >= 0 and y < rows.size() and x < rows[0].length(), "başlangıç haritada")
		var grid := TileGrid.new()
		grid.setup(rows, karo, s)
		t.check(grid.is_connected_without([] as Array[int]) and grid.state[y * grid.width + x] != TileGrid.BOSLUK, "tohum %d tek parça" % s)
	db.free()

func _loot(db: Node) -> RefCounted:
	var loot := Loot.new()
	loot.items = db.all("ITM_")
	loot.affixes = db.all("AFX_")
	loot.rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ganimet"]
	loot.class_id = "CHR_001"
	loot.level = 40
	loot.rng.seed = 4
	return loot

func test_koli() -> void:
	var db: Node = t._db()
	var cfg: Dictionary = _map()["kademe"]
	var loot := _loot(db)
	var plain := Floor.reward(loot, 1, [], cfg, 1.0)
	t.check(plain["altin"] == int(cfg["odul"]["altin"]) and plain["esyalar"].size() == 1 and plain["esyalar"][0]["nadirlik"] == "nadir" and plain["esyalar"][0]["tanimli"], "ilk katın kolisi: %s" % str(plain))
	var deep := Floor.reward(loot, 6, ORDER.slice(0, 2), cfg, 1.0)
	t.check(deep["esyalar"].size() == 5 and deep["esyalar"][0]["nadirlik"] in ["set", "benzersiz"], "6. katta adlı eşya, her şerh bir eşya, iki katta bir taş")
	var due := Floor.reward(loot, 1, ["SERH_TAKSA"], cfg, 1.0)
	t.check(due["altin"] == 0 and due["esyalar"].size() == 4, "Taksa: altın yok, iki kat eşya")
	# Yerden düşen de öyle.
	var beast := {"tecrube": 20.0, "sampiyon": true}
	var both := [0, 0]
	for k in 2:
		loot.due = k == 1
		loot.rng.seed = 9
		for turn in 200:
			for entry: Dictionary in loot.drops(beast, 0.0):
				t.check(k == 0 or entry["tur"] != "altin", "Taksa'da altın düştü")
				both[k] += int(entry["tur"] == "esya")
	t.check(both[1] > both[0] * 1.8, "Taksa'da eşya iki kat: %s" % str(both))
	db.free()

## En derin kat her denemede ayrıdır; postalanan koli ve eski kayıt bozulmaz.
func test_kayit() -> void:
	var j := Journey.new()
	j.unpack({"mektup": ["LETTER_01"]})
	t.check(j.kat == 0 and j.emanet.is_empty() and j.emanet_altin == 0, "eski kayıt boş başlar")
	j.kat = 7
	j.emanet = [{"item": "ITM_001"}]
	j.emanet_altin = 50
	j.koli = {"altin": 9, "esyalar": [{"item": "ITM_002"}], "mektup": "LETTER_02"}
	var kept := Attempts.fold({"zorluk": "normal", "yolculuk": j.pack()}, {})
	t.check(kept["yolculuk"]["kat"] == {"normal": 7}, "kat denemeye yazılmalı")
	var hard := kept.duplicate(true)
	hard["zorluk"] = "kabus"
	var other := Journey.new()
	other.unpack(Attempts.unfold(hard)["yolculuk"])
	t.check(other.kat == 0 and other.emanet.size() == 1 and other.emanet_altin == 50, "öbür denemede kat baştan, koli ortak")
	var back := Journey.new()
	back.unpack(JSON.parse_string(JSON.stringify(Attempts.unfold(kept)["yolculuk"])))
	t.check(back.kat == 7 and back.letters == ["LETTER_01"], "geri okununca aynı")
	t.check(int(back.koli["altin"]) == 9 and back.koli["esyalar"].size() == 1 and back.koli["mektup"] == "LETTER_02", "alınmamış kat kolisi kayıtta kalmalı")

func test_gorev_yinelenir() -> void:
	var db: Node = t._db()
	var q := Quests.new()
	q.defs = {"QST_026": db.get_data("QST_026")}
	t.check(q.offer_of("NPC_012") == "", "son boss'tan önce verilmez")
	q.beaten = ["BOS_004"]
	t.check(q.offer_of("NPC_012") == "QST_026", "sonra verilir")
	q.accept("QST_026")
	q.on_clear("MAP_020")
	t.check(q.status("QST_026") == "hazir", "bir kat yeter")
	db.free()

## Yirmi dört mektubun kendisi, akıbeti, rafların ve şerhlerin sözü iki dilde; planlanan boss'un sözü hiçbir yerde yok.
func test_metinler() -> void:
	var text := {}
	var file := FileAccess.open("res://localization/metin.csv", FileAccess.READ)
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() >= 3:
			text[row[0]] = [row[1], row[2]]
			t.check(not row[2].contains("Addressee Unknown"), row[0] + ": tutulmayacak söz")
	var keys: Array = ["LETTERS_CLOSE", "LETTERS_CLOSE_TITLE", "TALE_CORAP", "TALE_DOLAP", "MAP_020_NAME", "MAP_022_NAME", "QST_026_WAIT", "TALE_K_ES_SON"]
	var letters := 0
	for list: Array in JSON.parse_string(FileAccess.get_file_as_string("res://data/mektuplar.json"))["perde"].values():
		letters += list.size()
		for id: String in list:
			keys += [id, id + "_FATE"]
	t.check(letters == 24, "24 mektup")
	for id: String in ORDER:
		keys += [id, id + "_NE"]
	for shelf: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/kayip.json"))["raflar"]:
		keys += ["TALE_K_" + String(shelf["ad"]), "TALE_K_%s_DO" % shelf["ad"]]
	for key: String in keys:
		t.check(text.has(key) and text[key][0] != "" and text[key][1] != "", key + " yazısı eksik")
