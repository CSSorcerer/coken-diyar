extends RefCounted
## Kayıt dosyasının güvenliği (0.23): yazma hatası yakalanır, okunamayan ya da daha yeni sürümlü kayıt kaybolmaz.

const Save := preload("res://game/scripts/core/save.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const PATH := "user://sinama_kayit.json"

var t: SceneTree

func _wipe() -> void:
	Roster._cache.erase(PATH)
	Roster.fault = ""
	Roster.aside.clear()
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with("sinama_kayit"):
			DirAccess.remove_absolute("user://" + file)
	if DirAccess.dir_exists_absolute(PATH + ".bak"):
		DirAccess.remove_absolute(PATH + ".bak/dolu")
		DirAccess.remove_absolute(PATH + ".bak")

func _put(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _kept() -> Array:
	return Roster.kept(PATH).map(func(k: Dictionary) -> String: return FileAccess.get_file_as_string(k["dosya"]))

func test_yazma_hatasi_yakalanir() -> void:
	_wipe()
	var data := Roster.blank()
	t.check(not Roster.store(data, "user://sinama_yok/kayit.json") and Roster.fault == "yazma", "açılamayan dosya hata sayılmalı")
	t.check(Roster.store(data, PATH) and Roster.fault == "", "yazınca hata silinmeli")
	# Yedeğin yerinde dolu bir klasör var: ad değiştirme başarısız olur.
	DirAccess.make_dir_absolute(PATH + ".bak")
	_put(PATH + ".bak/dolu", "x")
	var before := FileAccess.get_file_as_string(PATH)
	data["game_version"] = "yeni"
	t.check(not Roster.store(data, PATH) and Roster.fault == "yazma", "ad değiştirme hatası yakalanmalı")
	t.check(FileAccess.get_file_as_string(PATH) == before, "başarısız yazma eski kaydı bozdu")
	_wipe()

func test_bozuk_kayit_saklanir() -> void:
	_wipe()
	_put(PATH, "{\"save_version\": 3, \"kahra")
	_put(PATH + ".bak", "bozuk yedek")
	var data := Roster.open(PATH)
	t.check((data["kahramanlar"] as Array).is_empty(), "bozuk kayıt boş açılmalı")
	Roster.create("Ada", "CHR_001", PATH)
	Roster.store(Roster.open(PATH), PATH)
	Roster.store(Roster.open(PATH), PATH)
	t.check(_kept().has("{\"save_version\": 3, \"kahra") and _kept().has("bozuk yedek"), "bozuk dosyaların ikisi de saklanmalı")
	t.check(Roster.aside.size() == 2 and Roster.aside[0]["neden"] == "broken", "oyuncuya söylenecek iki dosya olmalı")
	Roster.read(PATH)
	t.check(Roster.kept(PATH).size() == 2, "aynı dosya iki kez saklanmamalı")
	_wipe()

func test_yeni_surumlu_kayit_saklanir() -> void:
	_wipe()
	var newer := Roster.blank()
	newer["save_version"] = Save.VERSION + 1
	newer["kahramanlar"] = [{"no": 1, "ad": "Ada", "sinif": "CHR_001"}]
	_put(PATH, JSON.stringify(newer))
	t.check((Roster.open(PATH)["kahramanlar"] as Array).is_empty(), "yeni sürümlü kayıt bu sürümde açılmamalı")
	t.check(Roster.aside.size() == 1 and Roster.aside[0]["neden"] == "newer", "yeni sürüm söylenmeli")
	Roster.create("Bora", "CHR_002", PATH)
	Roster.create("Can", "CHR_002", PATH)
	t.check(_kept() == [JSON.stringify(newer)], "yeni sürümlü kayıt olduğu gibi saklanmalı")
	_wipe()

func test_bicimi_bozuk_kayit_oyunu_dusurmez() -> void:
	_wipe()
	for text: String in ["[]", "{\"save_version\": 3, \"kahramanlar\": 5}", "{\"save_version\": 3, \"kahramanlar\": [5], \"secili\": 1, \"sonraki\": 2, \"sandik\": []}", "{\"kahraman\": []}", "{\"save_version\": \"x\", \"kahraman\": {}}",
			"{\"kahraman\": {}}", "{\"kahraman\": {\"sinif\": \"CHR_001\", \"sandik\": 3}}", "{\"save_version\": 2, \"kahramanlar\": [{\"no\": 1, \"sinif\": \"CHR_001\", \"yolculuk\": 4}], \"secili\": 1, \"sonraki\": 2, \"sandik\": []}"]:
		t.check(Roster.examine(text)["durum"] == "bozuk", "bozuk sayılmalı: " + text)
	for old: String in ["v1", "v2", "v3"]:
		t.check(Roster.examine(FileAccess.get_file_as_string("res://tests/kayitlar/%s.json" % old))["durum"] == "iyi", old + " okunmalı")

func test_bozuk_dosya_yedekten_acilir() -> void:
	_wipe()
	Roster.create("Ada", "CHR_001", PATH)
	Roster.create("Bora", "CHR_001", PATH)
	_put(PATH, "yarım")
	Roster._cache.erase(PATH)
	t.check((Roster.open(PATH)["kahramanlar"] as Array).size() == 1, "yedek açılmalı")
	t.check(_kept() == ["yarım"], "bozuk dosya yine saklanmalı")
	t.check(Roster.store(Roster.open(PATH), PATH), "yedekten açılan yazılabilmeli")
	_wipe()

## Saklanamayan dosyanın üstüne yazılmaz.
func test_saklanamayan_kayit_ezilmez() -> void:
	_wipe()
	_put(PATH, "bozuk")
	var spot: String = Roster.kept_name(PATH, "broken", "bozuk".md5_text())
	DirAccess.make_dir_absolute(spot)
	t.check(not Roster.store(Roster.blank(), PATH) and Roster.fault == "kenar", "saklanamayınca yazılmamalı")
	t.check(FileAccess.get_file_as_string(PATH) == "bozuk", "bozuk kayıt ezildi")
	DirAccess.remove_absolute(spot)
	t.check(Roster.store(Roster.blank(), PATH) and Roster.fault == "", "yer açılınca yazılmalı")
	_wipe()
