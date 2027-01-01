extends RefCounted
## Baştan sona testte bulunan kayıt ve ayar hataları (0.25.2): yazılamayan kayıt, yarım kayıt, ikinci pencere, bozuk ayar.

const Save := preload("res://game/scripts/core/save.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const Transfer := preload("res://game/scripts/core/save_transfer.gd")
const PATH := "user://sinama_saglam.json"

var t: SceneTree

func _clean() -> void:
	Save.erase(PATH)
	Roster._rival.erase(PATH)
	for one: Dictionary in Roster.kept(PATH):
		DirAccess.remove_absolute(one["dosya"])
	Roster.aside.clear()
	Roster.fault = ""

func _put(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func test_derin_canta_geri_yuklenir() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/kayitlar/v3.json"))
	var item := {"item": "ITM_001", "nadirlik": "nadir", "ekler": [], "tanimli": true, "seviye": 20}
	for y: int in [8, 400, 5000]:
		data["kahramanlar"][0]["canta"] = [{"esya": item, "x": 0, "y": y}]
		data["sandik"] = [{"esya": item, "x": 0, "y": y}]
		data["sandik_kenar"] = [{"esya": item, "yer": "canta", "x": 0, "y": y}]
		t.check(Transfer.check(JSON.stringify(data))["hata"] == "", "%d. satırdaki eşya yedeği geri çevirtti" % y)

func test_yazilamazken_bellek_dogrudur() -> void:
	_clean()
	Roster.create("Ada", "CHR_001", PATH)
	Roster.create("Cem", "CHR_003", PATH)
	Roster.select(1, PATH)
	DirAccess.make_dir_absolute(PATH + ".tmp")
	Roster.select(2, PATH)
	t.check(Roster.fault == "yazma", "sınama kurulamadı")
	t.check(Save.active_class(PATH) == "CHR_003" and int(Roster.read(PATH)["secili"]) == 2, "okuma diskteki eski seçime döndü")
	DirAccess.remove_absolute(PATH + ".tmp")
	t.check(Roster.store(Roster.open(PATH), PATH) and int(JSON.parse_string(FileAccess.get_file_as_string(PATH))["secili"]) == 2, "disk düzelince yazılmalı")
	_clean()

func test_oteki_pencerenin_kaydi_saklanir() -> void:
	_clean()
	Roster.create("Ada", "CHR_001", PATH)
	t.check(Roster.kept(PATH).is_empty() and Roster.aside.is_empty(), "tek pencerede saklanacak şey yok")
	for k in 3:
		var other: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		other["kahramanlar"][0]["altin"] = 9999 + k
		_put(PATH, JSON.stringify(other))
		t.check(Roster.store(Roster.open(PATH), PATH), "yazılmalı")
	t.check(Roster.kept(PATH).size() == 1 and Roster.kept(PATH)[0]["neden"] == "other", "öbürünün kaydı oturumda bir kez saklanmalı: %s" % str(Roster.kept(PATH)))
	t.check(FileAccess.get_file_as_string(Roster.kept(PATH)[0]["dosya"]).contains("9999") and Roster.aside.size() == 1, "saklanan öbürününki olmalı, söylenmeli")
	_clean()

## Alanı eksik kayıt: `apply` yarım kalır, dosya saklanır.
func test_yarim_kayit_saklanir() -> void:
	_clean()
	_put(PATH, FileAccess.get_file_as_string("res://tests/kayitlar/v3.json"))
	var text := FileAccess.get_file_as_string(PATH)
	t.check(Roster.keep_partial(PATH) and FileAccess.get_file_as_string(Roster.kept(PATH)[0]["dosya"]) == text, "dosya olduğu gibi saklanmalı")
	t.check(Roster.aside[0]["neden"] == "partial", "oyuncuya söylenmeli")
	_clean()

func test_bozuk_ayar_dosyasi() -> void:
	var was: Dictionary = Settings.values.duplicate(true)
	var had := FileAccess.get_file_as_string(Settings.PATH) if FileAccess.file_exists(Settings.PATH) else ""
	_put(Settings.PATH, JSON.stringify({"kalite": 77.0, "muzik": -3.0, "yazi": 9.0, "cozunurluk": 0.0, "grafik": {"golge": 2.0, "ao": 99.0, "yok": 1.0, "ot": "x"}, "tuslar": {"attack": "J", "dash": [], "interact": 70.0}}))
	Settings.restore()
	var v: Dictionary = Settings.values
	t.check(v["kalite"] == 3.0 and v["grafik"] == {"golge": 2.0} and v["muzik"] == 0.0 and v["yazi"] == 2.0 and v["cozunurluk"] == 0.5 and v["tuslar"] == {"interact": 70.0}, "aralık dışı ayar: %s" % v)
	Settings.change("muzik", 0.4)
	t.check(JSON.parse_string(FileAccess.get_file_as_string(Settings.PATH))["muzik"] == 0.4 and not FileAccess.file_exists(Settings.PATH + ".tmp"), "ayar yazılmalı")
	Settings.values = was
	if had != "":
		_put(Settings.PATH, had)
	else:
		DirAccess.remove_absolute(Settings.PATH)
	Settings.apply()

func test_yazilamazken_kahraman_degisir() -> void:
	for way: String in ["yeni", "degis", "zorluk"]:
		(load("res://tests/bolum_ekran.gd").new() as RefCounted).walk_for(t, "tests/kayit_yazilamaz_oyun.gd", [way])

func test_derin_kayit_yurur() -> void:
	(load("res://tests/bolum_ekran.gd").new() as RefCounted).walk_for(t, "tests/kayit_derin_oyun.gd", [])

## Yarım kayıtla gerçek açılış: betik hatası beklenir (kayıt bozuk), sonucu yürüyüş kendisi söyler.
func test_yarim_kayitla_acilis() -> void:
	var home := OS.get_environment("XDG_DATA_HOME")
	var temp := OS.get_temp_dir().path_join("yarim_%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(temp)
	OS.set_environment("XDG_DATA_HOME", temp)
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60", "--script", "tests/kayit_yarim_oyun.gd"], out, false)
	OS.set_environment("XDG_DATA_HOME", home)
	OS.execute("rm", ["-rf", temp])
	t.check(code == 0 and String(out[0]).contains("SONUC: 0 hata"), "yarım kayıtla açılış: " + String(out[0]).right(600))

## Oyun başka pencereye geçtiyse (one_window.gd) bu pencere dosyaya dokunmaz.
func test_duran_pencere_yazmaz() -> void:
	_clean()
	Roster.create("Ada", "CHR_001", PATH)
	var before := FileAccess.get_file_as_string(PATH)
	Roster.closed = true
	Roster.create("Cem", "CHR_003", PATH)
	t.check(not Roster.select(1, PATH) and FileAccess.get_file_as_string(PATH) == before, "duran pencere yazdı")
	Roster.closed = false
	Roster._cache.erase(PATH)
	_clean()
