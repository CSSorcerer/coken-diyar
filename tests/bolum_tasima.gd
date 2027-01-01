extends RefCounted
## Kaydı dosyaya verme ve dosyadan alma (0.23): elle bozulmuş hiçbir dosya oyunu düşüremez, eski kayıt yedeklenmeden değişmez.

const Transfer := preload("res://game/scripts/core/save_transfer.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const World := preload("res://game/scripts/core/world.gd")
const Quests := preload("res://game/scripts/quests/quests.gd")
const SkillBook := preload("res://game/scripts/skills/skill_book.gd")
const Hero := preload("res://game/scripts/core/hero.gd")
const Health := preload("res://game/scripts/player/health.gd")
const Stats := preload("res://game/scripts/player/stats.gd")
const PATH := "user://sinama_tasima.json"

var t: SceneTree

## Betik hatalarını sayar: GDScript hatası sınamayı kendiliğinden kırmızı yapmaz.
class Ear extends Logger:
	var heard: Array[String] = []
	func _log_error(_f: String, file: String, line: int, code: String, why: String, _n: bool, type: int, _b: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			heard.append("%s:%d %s %s" % [file, line, code, why])

func _wipe() -> void:
	Roster.erase(PATH)
	Roster.fault = ""
	Roster.aside.clear()
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with("sinama_tasima"):
			DirAccess.remove_absolute("user://" + file)

func _old(name: String) -> String:
	return FileAccess.get_file_as_string("res://tests/kayitlar/%s.json" % name)

func _put(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

## Bütün alanları dolu kayıt: iki oynanmış, bir yeni açılmış kahraman.
func _rich() -> Dictionary:
	var item := {"item": "ITM_009", "nadirlik": "nadir", "ekler": [["AFX_001", 0.1], ["AFX_999", 2]], "tanimli": true, "seviye": 6, "yuvalar": ["ITM_082", ""], "ad": [3, 4], "soz": ""}
	var data: Dictionary = JSON.parse_string(_old("v3"))
	var hero: Dictionary = data["kahramanlar"][0]
	hero.merge({"canta": [{"esya": item, "x": 1, "y": 0}, {"esya": {"item": "ITM_999", "nadirlik": "siradan", "ekler": [], "tanimli": true}, "x": 5, "y": 0}],
		"kusanilan": {"silah": item}, "oynama_sn": 512.5, "son": 1.7e9, "kenar": [{"esya": {"item": "ITM_998", "nadirlik": "siradan", "ekler": [], "tanimli": true}, "yer": "canta", "x": 0, "y": 0}], "bilinmeyen": [1, {"a": null}]}, true)
	hero["gorevler"]["kabus"]["QST_018"] = {"durum": "aktif", "sayi": 0, "kalan": 31.5, "yer": ["MAP_017"], "bos": true}
	hero["yolculuk"].merge({"son": "teslim", "deneme": 1, "kat": {"normal": 3}, "emanet": [item], "emanet_altin": 40, "koli": {"altin": 12, "esyalar": [item], "mektup": "LETTER_02"}}, true)
	var other := hero.duplicate(true)
	other.merge({"no": 4, "ad": "Osric", "sinif": "CHR_004", "zorluk": "normal"}, true)
	data["kahramanlar"].append(other)
	data["kahramanlar"].append({"no": 5, "ad": "Thea", "sinif": "CHR_002", "yeni": true})
	data["sonraki"] = 6
	data["sandik"] = [{"esya": item, "x": 0, "y": 7}]
	data["sandik_kenar"] = [{"esya": {"item": "ITM_997", "nadirlik": "siradan", "ekler": [], "tanimli": true}, "yer": "canta", "x": 0, "y": 0}]
	return JSON.parse_string(JSON.stringify(data))

func test_gercek_kayitlar_gecer() -> void:
	for name: String in ["v1", "v2", "v3"]:
		var seen := Transfer.check(_old(name))
		t.check(seen["hata"] == "", "%s geçmeli: %s %s" % [name, seen["hata"], seen.get("yer", "")])
		t.check(seen["hata"] == "" and int(seen["veri"]["save_version"]) == Save.VERSION, name + " bu sürüme çevrilmeli")
	var two := Transfer.check(_old("v2"))
	t.check(two["ozet"].map(func(h: Dictionary) -> Array: return [h["ad"], h["sinif"], h["seviye"]]) == [["Courier", "CHR_001", 3], ["Maren", "CHR_001", 9]], "özet: %s" % str(two["ozet"]))
	t.check(Transfer.check("\ufeff" + _old("v3"))["hata"] == "", "Not Defteri'nin başa koyduğu im kaydı bozuk saydırmamalı")
	t.check(Transfer.check(JSON.stringify(Roster.blank()))["hata"] == "", "kahramansız kayıt geçmeli")

func test_dolu_kayit_aynen_gecer() -> void:
	var data := _rich()
	var seen := Transfer.check(JSON.stringify(data))
	t.check(seen["hata"] == "" and JSON.parse_string(JSON.stringify(seen["veri"])) == data, "dolu kayıt değişmeden geçmeli: %s" % seen.get("yer", ""))

func test_boy_ve_surum() -> void:
	t.check(Transfer.check(" ".repeat(Transfer.CAP + 1))["hata"] == "UI_CARE_ERR_BIG", "boy sınırı")
	t.check(Transfer.check("{\"save_version\": 99, \"kahramanlar\": []}")["hata"] == "UI_CARE_ERR_NEWER", "yeni sürüm")
	for text: String in ["", "x", "[]", "{", "null", "{\"save_version\":1,\"kahraman\":{}}", "{\"save_version\":1,\"kahraman\":{\"sandik\":5}}", "{\"save_version\":2,\"secili\":1,\"sonraki\":2,\"sandik\":[],\"kahramanlar\":[{\"no\":1,\"sinif\":\"CHR_001\",\"yolculuk\":5}]}", _old("v3").left(400)]:
		t.check(Transfer.check(text)["hata"] == "UI_CARE_ERR_BROKEN", "bozuk sayılmalı: " + text.left(60))

func test_elle_bozulan_alanlar() -> void:
	var cases := [["kahramanlar/0/seviye", 0], ["kahramanlar/0/seviye", 4000], ["kahramanlar/0/seviye", "9"], ["kahramanlar/0/altin", -5], ["kahramanlar/0/tecrube", null], ["kahramanlar/0/nitelik/guc", 1e9], ["kahramanlar/0/nitelik", []],
		["kahramanlar/0/sinif", "CHR_999"], ["kahramanlar/0/sinif", "ENM_001"], ["kahramanlar/0/no", 4], ["kahramanlar/0/no", 1.5], ["kahramanlar/0/no", 0], ["kahramanlar/0/kemer", ["can", 5]], ["kahramanlar/0/zorluk", "kolay"],
		["kahramanlar/0/denemeler", []], ["kahramanlar/0/gorevler/kabus/QST_005", 5], ["kahramanlar/0/gorevler/kabus/QST_005/sayi", "x"], ["kahramanlar/0/gecitler/kabus", [5]], ["kahramanlar/0/yolculuk/boss/normal", {}],
		["kahramanlar/0/yolculuk/son", "başka"], ["kahramanlar/0/yolculuk/koli", {"altin": 1}], ["kahramanlar/0/canta/0/x", 40], ["kahramanlar/0/canta/0/esya/ekler", [[5, 1]]], ["kahramanlar/0/canta/0/esya/nadirlik", "altın"],
		["kahramanlar/0/kusanilan/silah", null], ["kahramanlar/0/ad", 5], ["sandik/0", "x"], ["secili", "1"], ["sandik", [{"x": 0, "y": 0}]], ["sandik_kenar", 5], ["kahramanlar/0/kenar", "x"]]
	for row: Array in cases:
		var data := _rich()
		_change(data, row[0], row[1])
		t.check(Transfer.check(JSON.stringify(data))["hata"] == "UI_CARE_ERR_BROKEN", "bozuk sayılmalı: %s = %s" % row)
	t.check(Transfer.check(JSON.stringify(_rich()).replace("\"altin\":640", "\"altin\":1e999"))["hata"] == "UI_CARE_ERR_BROKEN", "sonsuz altın")
	var crowd := _rich()
	for n in Roster.LIMIT:
		crowd["kahramanlar"].append({"no": 20 + n, "ad": "X", "sinif": "CHR_001", "yeni": true})
	t.check(Transfer.check(JSON.stringify(crowd))["hata"] == "UI_CARE_ERR_BROKEN", "sekizden çok kahraman")

## Zararsız tutarsızlık onarılır, dosya geri çevrilmez.
func test_onarilanlar() -> void:
	var data := _rich()
	data["secili"] = 77
	data["sonraki"] = 1
	data["kahramanlar"][1]["ad"] = "<b>Ada\n  uzun uzun uzun bir ad</b>"
	data["kahramanlar"][0]["ad"] = "?!<>"
	data["kahramanlar"][1]["son"] = 1.8e9
	data["kahramanlar"][0]["gecitler"]["kabus"] = []
	data["kahramanlar"][0]["yuvalar"][0] = "SKL_024" # Edilgen yetenek yuvaya konmaz.
	data["kahramanlar"][0]["canta"][0]["esya"]["yuvalar"] = ["ITM_009", "ITM_082"] # Yuvaya asa takılmaz.
	data.erase("game_version")
	var seen := Transfer.check(JSON.stringify(data))
	t.check(seen["hata"] == "", "onarılmalı: %s" % seen.get("yer", ""))
	if seen["hata"] != "":
		return
	var out: Dictionary = seen["veri"]
	t.check(int(out["secili"]) == 4 and int(out["sonraki"]) == 6, "seçili %s sıradaki %s" % [out["secili"], out["sonraki"]])
	var name: String = out["kahramanlar"][1]["ad"]
	t.check(name.length() <= Roster.NAME_LIMIT and name == Roster.clean_name(name) and name != "", "ad: " + name)
	t.check(out["kahramanlar"][0]["ad"] == "Courier", "boş kalan ad")
	t.check(out["kahramanlar"][0]["gecitler"]["kabus"] == ["MAP_009"] and out["kahramanlar"][0]["yuvalar"][0] == "" and out["kahramanlar"][0]["canta"][0]["esya"]["yuvalar"] == ["", "ITM_082"], "geçit, yuva, taş")

func _change(root: Variant, path: String, value: Variant) -> void:
	var parts := path.split("/")
	for k in parts.size() - 1:
		root = root[int(parts[k]) if root is Array else parts[k]]
	root[int(parts[-1]) if root is Array else parts[-1]] = value

func _paths(node: Variant, at: String, out: Array) -> void:
	for key: Variant in (range(node.size()) if node is Array else node.keys()):
		var path := at + ("/" if at != "" else "") + str(key)
		out.append(path)
		if node[key] is Array or node[key] is Dictionary:
			_paths(node[key], path, out)

func _drop(root: Variant, path: String) -> void:
	var parts := path.split("/")
	for k in parts.size() - 1:
		root = root[int(parts[k]) if root is Array else parts[k]]
	if root is Array:
		root.remove_at(int(parts[-1]))
	else:
		root.erase(parts[-1])

## Dosyayı açan her yerin okuduğu: kahraman ekranı, sahne, görevler, çanta.
func _use(data: Dictionary) -> void:
	for hero: Dictionary in data["kahramanlar"]:
		var flat := Save.Attempts.unfold(hero)
		var _place := String((flat["gecitler"] as Array)[-1])
		var _seen := "%s %s %d %d" % [hero["ad"], hero["sinif"], int(hero.get("seviye", 1)), int(float(hero.get("oynama_sn", 0.0)) / 60.0)]
		var _worn := (hero.get("kusanilan", {}) as Dictionary).size() + (hero.get("denemeler", []) as Array).size()
		if hero.has("yeni"):
			continue
		flat["sandik"] = (data["sandik"] as Array).duplicate(true)
		if _lot == null: # Veri bir kez okunur; kahraman her seferinde yenidir.
			_lot = t._loot()
			_skills = t._book().skills
			_sheet = t._hero().base
			_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))
		var b := SkillBook.new()
		b.skills = _skills
		b.hero = Hero.new()
		b.vitals = Health.new()
		b.vitals.setup(100.0)
		b.vitals.setup_mana(50.0, 2.0)
		b.hero.setup(_sheet, _rules, Stats.new(), b.vitals)
		b.stats = b.hero.stats
		var inv: RefCounted = t._inventory(_lot)
		var stash: RefCounted = t._inventory(_lot)
		Save.apply({"kahraman": flat}, b.hero, inv, b, stash)
		World.learn(b.hero.difficulty, flat.get("yolculuk", {}))
		inv.totals()
		inv.effects()
		for entry: Dictionary in inv.bag + stash.bag + inv.equipped.values().map(func(i: Dictionary) -> Dictionary: return {"esya": i}):
			var text: GDScript = load("res://game/scripts/items/item_text.gd")
			text.title(entry["esya"])
			text.lines(entry["esya"], inv)
			text.ink(entry["esya"])
		var quests := Quests.new()
		quests.defs = _defs()
		quests.restore(flat.get("gorevler", {}))
		quests.tick(0.1)
		quests.offer_of("NPC_001")
		Save.Attempts.fold(Save.snapshot(b.hero, inv, b, "t", stash, quests.state)["kahraman"], hero)
	World.learn("normal", {})

var _lot: RefCounted
var _skills := {}
var _sheet := {}
var _rules := {}
var _quests := {}
func _defs() -> Dictionary:
	if _quests.is_empty():
		var db: Node = t._db()
		_quests = db.all("QST_")
		db.free()
	return _quests

## Kaydın her alanı sırayla bozulur: ya geri çevrilir ya da oyun onu hatasız okur.
func test_her_alan_bozulunca_oyun_ayakta() -> void:
	var ear := Ear.new()
	OS.add_logger(ear)
	var paths := []
	_paths(_rich(), "", paths)
	paths = paths.filter(func(p: String) -> bool: return not (p.begins_with("kahramanlar/1/") or p.contains("/emanet/0/") or p.contains("/esyalar/0/") or p.begins_with("sandik/0/esya/"))) # Birincinin eşi olanlar.
	var passed := 0
	for path: String in paths:
		for bad: Variant in ["sil", null, "x", "", -1, 3.7, 1e15, true, [], [5], [null], {}, {"a": 5}, {"normal": 5, "kabus": 5}]:
			var data := _rich()
			if bad is String and bad == "sil":
				_drop(data, path)
			else:
				_change(data, path, bad)
			var seen := Transfer.check(JSON.stringify(data))
			if seen["hata"] == "":
				passed += 1
				_use(seen["veri"])
			if not ear.heard.is_empty():
				t.check(false, "%s = %s: %s" % [path, bad, ear.heard[0]])
				ear.heard.clear()
	OS.remove_logger(ear)
	t.check(paths.size() > 100 and passed > 50, "%d alan, %d geçti" % [paths.size(), passed])

func test_degistirmeden_once_yedek() -> void:
	_wipe()
	Roster.create("Ada", "CHR_001", PATH)
	var before := FileAccess.get_file_as_string(PATH)
	var ready: Dictionary = Transfer.check(_old("v2"))["veri"]
	t.check(Transfer.replace(ready, PATH) == "", "değişmeli")
	t.check(Roster.current(Roster.open(PATH))["ad"] == "Maren" and Roster.current(Roster.read(PATH))["ad"] == "Maren", "yeni kayıt açılmalı")
	var kept := Roster.kept(PATH)
	t.check(kept.size() == 1 and kept[0]["neden"] == "import" and FileAccess.get_file_as_string(kept[0]["dosya"]) == before, "eskisi olduğu gibi saklanmalı")
	t.check(Transfer.check(Transfer.export_text(PATH))["hata"] == "" and JSON.parse_string(Transfer.export_text(PATH)) == JSON.parse_string(FileAccess.get_file_as_string(PATH)), "verilen dosya save.json ile aynı biçimde olmalı")
	_wipe()
	t.check(Transfer.replace(ready, PATH) == "" and Roster.kept(PATH).is_empty(), "eski kayıt yoksa yedeksiz yazılır")
	_wipe()

func test_yedek_alinamazsa_dokunulmaz() -> void:
	_wipe()
	Roster.create("Ada", "CHR_001", PATH)
	var before := FileAccess.get_file_as_string(PATH)
	var spot: String = Roster.kept_name(PATH, "import", before.md5_text())
	DirAccess.make_dir_absolute(spot)
	t.check(Transfer.replace(Transfer.check(_old("v2"))["veri"], PATH) == "UI_CARE_ERR_BACKUP", "yedek alınamadı denmeli")
	t.check(FileAccess.get_file_as_string(PATH) == before and Roster.current(Roster.open(PATH))["ad"] == "Ada", "eski kayıt durmalı")
	DirAccess.remove_absolute(spot)
	_wipe()

## Yazma yarıda kalırsa eski kayıt hem dosyada hem bellekte kalır.
func test_yazilamazsa_eski_kalir() -> void:
	_wipe()
	Roster.create("Ada", "CHR_001", PATH)
	var before := FileAccess.get_file_as_string(PATH)
	DirAccess.make_dir_absolute(PATH + ".tmp")
	t.check(Transfer.replace(Transfer.check(_old("v2"))["veri"], PATH) == "UI_CARE_ERR_WRITE", "yazılamadı denmeli")
	t.check(FileAccess.get_file_as_string(PATH) == before and Roster.current(Roster.open(PATH))["ad"] == "Ada", "eski kayıt durmalı")
	DirAccess.remove_absolute(PATH + ".tmp")
	t.check(Roster.store(Roster.open(PATH), PATH), "sonraki kayıt yazılabilmeli")
	_wipe()

## Asıl dosya bozuk, oyun yedekten açılmış: o yedek saklanır.
func test_yedekten_acilan_da_saklanir() -> void:
	_wipe()
	Roster.create("Ada", "CHR_001", PATH)
	Roster.store(Roster.open(PATH), PATH)
	_put(PATH, "yarım")
	Roster._cache.erase(PATH)
	Roster.open(PATH)
	t.check(Transfer.replace(Transfer.check(_old("v2"))["veri"], PATH) == "", "değişmeli")
	var kinds := Roster.kept(PATH).map(func(k: Dictionary) -> String: return k["neden"])
	t.check(kinds.has("import") and kinds.has("broken"), "ikisi de saklanmalı: %s" % str(kinds))
	_wipe()

func test_dosya_adi() -> void:
	t.check(RegEx.create_from_string("^coken-diyar-save-\\d{4}-\\d\\d-\\d\\d\\.json$").search(Transfer.file_name()) != null, "ad: " + Transfer.file_name())

## Kenarda duran eşyanın (items/parked.gd) biçimi de denetlenir: bozuğu açılışta çantanın kurulmasını yarıda keserdi.
func test_kenardaki_esya_denetlenir() -> void:
	var base := FileAccess.get_file_as_string("res://tests/kayitlar/v3.json")
	var item := {"item": "ITM_999", "nadirlik": "siradan", "ekler": [], "tanimli": true}
	var part := item.duplicate()
	part["kenar"] = {"ekler": [[0, ["AFX_999", 3]]], "yuvalar": [[1, "ITM_998"]]}
	for good: Array in [[], [{"esya": item, "yer": "canta", "x": 0, "y": 1}], [{"esya": part, "yer": "silah"}]]:
		t.check(_with_parked(base, good) == "", "düzgün kenar geri çevrildi: %s" % str(good))
	var torn := item.duplicate()
	torn["kenar"] = {"ekler": [[0]]}
	for bad: Variant in [{}, [3], [item], [{"esya": item}], [{"esya": item, "yer": "canta"}], [{"esya": 5, "yer": "silah"}], [{"esya": torn, "yer": "silah"}]]:
		t.check(_with_parked(base, bad) != "", "bozuk kenar geçti: %s" % str(bad))

func _with_parked(base: String, parked: Variant) -> String:
	var said := []
	for shared in 2: # Kahramanda ve ortak sandıkta aynı karar verilmeli.
		var data: Dictionary = JSON.parse_string(base)
		(data if shared == 1 else data["kahramanlar"][0])["sandik_kenar" if shared == 1 else "kenar"] = parked
		said.append(Transfer.check(JSON.stringify(data))["hata"])
	t.check(said[0] == said[1], "iki yerde ayrı karar: %s" % str(parked))
	return said[0]
