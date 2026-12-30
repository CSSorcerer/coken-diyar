extends RefCounted
## Zorluk (GDD 19): üç deneme, kayıt göçü, direnç cezası, güç eğrisi, açılış. Özellikler ve eşyalar: bolum_zorluk_ozellik.gd, bolum_zorluk_esya.gd.

const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Growth := preload("res://game/scripts/items/growth.gd")
const PATH := "user://sinama_zorluk.json"

var t: SceneTree ## tests/run.gd

func _denge() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))

func test_zorluk_normal_degismez() -> void:
	Difficulty.now = "normal"
	var db: Node = t._db()
	for id: String in ["MAP_009", "MAP_008", "MAP_002", "MAP_018"]:
		var map: Dictionary = db.get_data(id)
		t.check(Difficulty.power(map) == float(map["guc"]) and Difficulty.damage_power(map) == Difficulty.Acts.damage_power(map), id + " Normal'de değişti")
	t.check(Difficulty.item_level(17) == 17 and Difficulty.loot_factor("benzersiz") == 1.0 and Difficulty.value("direnc_cezasi") == 0.0, "Normal'de ceza ya da artı var")
	var bosses := {"BOS_X": {"hamle_ara": [2.0]}}
	t.check(is_same(Difficulty.quicken(bosses), bosses), "Normal'de boss hızlandı")

## Boss: Kâbus'ta canı süreye, Cehennem'de darbesi zırha uydurulur; asıl veri değişmez.
func test_zorluk_boss_ayari() -> void:
	var plain := {"BOS_X": {"can": 1000.0, "hasar": 40.0, "hamle_ara": [2.0]}}
	Difficulty.now = "kabus"
	var night: Dictionary = Difficulty.quicken(plain)["BOS_X"]
	Difficulty.now = "cehennem"
	var hell: Dictionary = Difficulty.quicken(plain)["BOS_X"]
	Difficulty.now = "normal"
	t.check(is_equal_approx(night["can"], 450.0) and is_equal_approx(night["hasar"], 40.0) and is_equal_approx(night["hamle_ara"][0], 1.8), "Kâbus: %s" % night)
	t.check(is_equal_approx(hell["can"], 1000.0) and is_equal_approx(hell["hasar"], 30.0), "Cehennem: %s" % hell)
	t.check(plain["BOS_X"]["can"] == 1000.0 and plain["BOS_X"]["hasar"] == 40.0, "asıl veri bozuldu")

func test_zorluk_egri_yokus() -> void:
	var db: Node = t._db()
	var road := ["MAP_009", "MAP_001", "MAP_007", "MAP_012", "MAP_002", "MAP_013", "MAP_016", "MAP_003", "MAP_017"]
	var last := 0.0
	for id: String in Difficulty.order():
		Difficulty.now = id
		for map: String in road:
			var power: float = Difficulty.power(db.get_data(map))
			t.check(power > last, "%s %s yokuş aşağı: %.1f <= %.1f" % [id, map, power, last])
			last = power
	Difficulty.now = "kabus"
	t.check(absf(Difficulty.power({"guc": 0.7}) - 8.55) < 0.1, "Kâbus ilk bölge %.2f" % Difficulty.power({"guc": 0.7}))
	t.check(Difficulty.item_level(1) == 28 and Difficulty.item_level(28) == 46, "Kâbus eşya seviyesi")
	Difficulty.now = "cehennem"
	t.check(Difficulty.item_level(28) == 62, "Cehennem eşya seviyesi")
	Difficulty.now = "normal"

func test_zorluk_direnc_cezasi() -> void:
	for row: Array in [["normal", 0.0, 0.0], ["kabus", -0.25, 0.1], ["cehennem", -0.5, 0.2]]:
		Difficulty.now = row[0]
		var hero: RefCounted = t._hero()
		hero.refresh()
		t.check(is_equal_approx(hero.health.resist["ates"], row[1]) and hero.health.resist["fiziksel"] == 0.0, "%s direnci %s" % [row[0], hero.health.resist])
		hero.stats.gear = {"direnc_hepsi": 0.9}
		hero.refresh()
		t.check(is_equal_approx(hero.health.resist["buz"], minf(0.9 + row[1], 0.75)), "%s: eşya cezayı kapatmıyor %.2f" % [row[0], hero.health.resist["buz"]])
		var s: RefCounted = t._swarm()
		s.defs["X"] = {"can": 100, "hasar": 5, "hiz": 1, "tecrube": 1, "direnc": {"ates": -0.5, "buz": 0.5}}
		s.spawn("X", Vector3.ZERO, 0.0)
		s.traits[0] = [] # Cehennem'de sıradan canavar da arada ateşli doğar: sınama rastgele düşmesin.
		t.check(is_equal_approx(s.Harm.resist(s, 0, "zehir"), row[2]) and is_equal_approx(s.Harm.resist(s, 0, "ates"), -0.5) and is_equal_approx(s.Harm.resist(s, 0, "buz"), 0.5 + row[2]) and s.Harm.resist(s, 0, "fiziksel") == 0.0, "%s: canavar direnci" % row[0])
	Difficulty.now = "normal"

func test_zorluk_acilis() -> void:
	var hero: RefCounted = t._hero()
	t.check(hero.attempts == ["normal"], "yeni kahramanda deneme %s" % [hero.attempts])
	t.check(Difficulty.complete(hero) == "kabus" and Difficulty.complete(hero) == "", "Normal bitince bir kez Kâbus")
	hero.difficulty = "kabus"
	t.check(Difficulty.complete(hero) == "cehennem", "Kâbus bitince Cehennem")
	hero.difficulty = "cehennem"
	t.check(Difficulty.complete(hero) == "" and hero.attempts == ["normal", "kabus", "cehennem"], "Cehennem sonuncu")
	for id: String in ["kabus", "cehennem"]:
		t.check(Difficulty.rules()[id]["acilis"]["boss"] == "BOS_004", id + " son boss ile açılmalı")

## Her denemenin görevi, geçidi, bossu, sıfırlama hakkı kendinedir; eşya, seviye, mektup ortaktır.
func test_zorluk_kayit_ayri() -> void:
	Save.erase(PATH)
	var old: bool = Save.hold
	Save.hold = false
	var data: Dictionary = Save.read("res://tests/kayitlar/v3.json")
	var k: Dictionary = data["kahraman"]
	t.check(k["zorluk"] == "kabus" and k["gorevler"].keys() == ["QST_005"] and k["gecitler"] == ["MAP_009", "MAP_001"] and k["sifirlandi"] == false, "v3 düz hâli: %s" % str(k).left(300))
	t.check(k["yolculuk"]["boss"] == [] and k["yolculuk"]["konak"] == "" and k["yolculuk"]["mektup"] == ["LETTER_01"], "v3 yolculuk: %s" % k["yolculuk"])
	Save.Roster.store(JSON.parse_string(FileAccess.get_file_as_string("res://tests/kayitlar/v3.json")), PATH)
	k["gecitler"].append("MAP_007")
	k["yolculuk"]["boss"].append("BOS_001")
	Save.write(data, PATH)
	t.check(Save.active_tier(PATH) == "kabus", "etkin deneme")
	Save.change_tier("normal", PATH)
	Save.Roster._cache.erase(PATH) # Dosyadan okunsun.
	k = Save.read(PATH)["kahraman"]
	t.check(k["gecitler"].size() == 3 and k["yolculuk"]["boss"].size() == 4 and k["sifirlandi"] == true and k["gorevler"].has("QST_004") and k["yolculuk"]["konak"] == "MAP_019", "Normal'in kaydı bozuldu: %s" % k["yolculuk"])
	Save.change_tier("kabus", PATH)
	k = Save.read(PATH)["kahraman"]
	t.check(k["gecitler"][-1] == "MAP_007" and k["yolculuk"]["boss"] == ["BOS_001"] and int(k["altin"]) == 640, "Kâbus'un kaydı bozuldu")
	Save.change_tier("cehennem", PATH)
	k = Save.read(PATH)["kahraman"]
	t.check(k["gecitler"] == ["MAP_009"] and not k.has("gorevler") and int(k["seviye"]) == 27, "yeni deneme yolun başından")
	Save.erase(PATH)
	Save.hold = old

func test_zorluk_eski_kayit() -> void:
	for sample: String in ["v1", "v2"]:
		var file: Dictionary = Save.Roster.read("res://tests/kayitlar/%s.json" % sample)
		t.check(int(file["save_version"]) == 3, sample + " sürümü")
		for hero: Dictionary in file["kahramanlar"]:
			t.check(hero["zorluk"] == "normal" and hero["gecitler"].has("normal") and hero["denemeler"] == ["normal"], "%s: %s" % [sample, str(hero).left(200)])
	var k: Dictionary = Save.read("res://tests/kayitlar/v2.json")["kahraman"]
	t.check(k["gorevler"].has("QST_005") and k["gecitler"] == ["MAP_009", "MAP_001"] and int(k["altin"]) == 640, "v2 içeriği: %s" % str(k).left(300))
	# Yeni açılmış ama hiç oynanmamış kahraman (yalnız ad ve sınıf) da geçer.
	var fresh: Dictionary = Save.Attempts.wrap({"no": 3, "ad": "X", "sinif": "CHR_001", "yeni": true})
	t.check(fresh == {"no": 3, "ad": "X", "sinif": "CHR_001", "yeni": true}, "oynanmamış kahraman: %s" % fresh)

func test_zorluk_esya_buyur() -> void:
	t.check(is_same(Growth.apply({"silah_hasari": 10}, 31).get("silah_hasari"), 10) and Growth.needs(31) == 0, "Normal'in eşyası büyüdü")
	var big: Dictionary = Growth.apply({"silah_hasari": 20, "savunma": 10, "kritik": 0.05}, 60)
	t.check(big["silah_hasari"] > 70 and big["savunma"] > 15 and big["kritik"] == 0.05, "büyüme: %s" % big)
	t.check(Growth.effect({"tur": "durgun", "hasar": 0.35}, 60)["hasar"] == 0.35 and Growth.effect({"tur": "koli_yagmuru", "hasar": 30}, 60)["hasar"] > 100, "özel güç büyümesi")

func test_zorluk_yazilari() -> void:
	for id: String in Difficulty.order():
		for key: String in [Difficulty.rules()[id]["ad"], Difficulty.rules()[id]["ad"] + "_SUB"]:
			t.check(TranslationServer.translate(key) != key, key + " yazısı yok")
	for gift: String in Difficulty.rules()["nitelikler"]:
		var key := "UI_TRAIT_" + gift.to_upper()
		t.check(TranslationServer.translate(key) != key, key + " yazısı yok")
